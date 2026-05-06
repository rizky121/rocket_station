# Resource Module Plan — Rocket Station

## Overview

A personal document resource management module scoped per user. It stores and organises
**media files** (photo, video, audio) and **documents** (PDF, Word, CSV, Excel, etc.)
with a user-managed category / sub-category hierarchy. Resources support three visibility
levels (private, public, shared) and can be tagged to `Circle::Contact`, `Circle::Event`,
or any `Resource::Category`.

All models live in `app/models/resource/`, tables are prefixed `resource_`,
following the same namespace pattern used by `kanban`, `finance`, `asset`, and `circle`.

---

## Domain Model Map

```
User
 ├── Resource::Category         (user-managed hierarchy via closure_tree)
 │    └── Resource::Category    (sub-categories — unlimited depth, documented max: 2)
 └── Resource::Item             (the uploaded file / document)
      ├── Resource::Permission  (specific-user access grants for shared items)
      ├── Resource::Tagging     (polymorphic links → Circle::Contact, Circle::Event,
      │                          Resource::Category)
      └── Resource::ShareLink   (public shareable URL tokens)
```

---

## Models & Tables

### 1. `resource_categories` → `Resource::Category`

User-managed category tree. Uses `closure_tree` (already in Gemfile) for
efficient ancestor/descendant queries. Documented maximum depth: **2 levels**
(Category → Sub-category) but not enforced at the DB level.

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `user_id` | bigint FK | `belongs_to :user` |
| `parent_id` | bigint FK | `closure_tree` parent reference; null = root category |
| `name` | string | category display name |
| `slug` | string | `friendly_id` generated slug, unique per user |
| `description` | text | optional |
| `color` | string | hex color for UI badge |
| `icon` | string | icon identifier |
| `position` | integer | `acts_as_list` sibling ordering |
| `deleted_at` | datetime | paranoia soft-delete |
| `created_at` / `updated_at` | datetime | |

**closure_tree generates an additional table:** `resource_category_hierarchies`
(managed automatically — no manual migration needed beyond calling `has_closure_tree`).

**Associations:**
```ruby
has_closure_tree order: :position, dependent: :destroy
belongs_to :user
has_many :items, class_name: 'Resource::Item', foreign_key: :category_id, dependent: :nullify
has_many :taggings, class_name: 'Resource::Tagging', as: :taggable, dependent: :destroy
```

**Concerns / Gems:** `closure_tree`, `acts_as_list`, `paranoia`, `friendly_id`, `ransack`

---

### 2. `resource_items` → `Resource::Item`

The core resource record — a single uploaded file with metadata, access control,
and tagging capabilities.

**Resource type enum:**
`photo`, `video`, `audio`, `document`, `spreadsheet`, `other`

**Visibility enum:**
| Value | Meaning |
|---|---|
| `private` | Only the owner can access |
| `public` | Anyone with the URL / share link can access |
| `shared` | Specific users granted via `Resource::Permission` |

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `user_id` | bigint FK | owner |
| `category_id` | bigint FK | nullable; primary `Resource::Category` |
| `resource_type` | integer enum | `photo`, `video`, `audio`, `document`, `spreadsheet`, `other` |
| `name` | string | display name (defaults to filename) |
| `description` | text | optional user-written description |
| `notes` | text | freeform notes |
| `external_url` | string | optional reference link (source, original URL) |
| `file_data` | text | Shrine JSON (stores file, derivatives, metadata) |
| `file_name` | string | original filename, denormalized for fast display |
| `file_size` | bigint | bytes, denormalized from Shrine metadata |
| `mime_type` | string | e.g. `image/jpeg`, `application/pdf` |
| `visibility` | integer enum | `private`, `public`, `shared`; default `private` |
| `downloads_count` | integer | download counter, default 0 |
| `views_count` | integer | view counter, default 0 |
| `metadata` | jsonb | extensible: image dimensions, video duration, page count, etc. |
| `deleted_at` | datetime | paranoia soft-delete |
| `created_at` / `updated_at` | datetime | |

**Associations:**
```ruby
belongs_to :user
belongs_to :category, class_name: 'Resource::Category', optional: true
has_many :permissions, class_name: 'Resource::Permission',  dependent: :destroy
has_many :taggings,    class_name: 'Resource::Tagging',    dependent: :destroy
has_many :share_links, class_name: 'Resource::ShareLink',  dependent: :destroy

# Cross-module convenience
has_many :tagged_contacts, through: :taggings,
         source: :taggable, source_type: 'Circle::Contact'
has_many :tagged_events,   through: :taggings,
         source: :taggable, source_type: 'Circle::Event'
has_many :tagged_categories, through: :taggings,
         source: :taggable, source_type: 'Resource::Category'
```

**Shrine uploader (`ResourceUploader`):**
- Stores original file
- Derivatives: `thumbnail` (for images/video poster), `preview` (medium size for images)
- Metadata extraction: file size, MIME type, image dimensions, video duration (via `mini_magick` / `image_processing`)
- Storage: `:store` for production (S3 / disk), `:cache` for uploads in progress

**Concerns / Gems:** `paranoia`, `paper_trail`, `shrine`, `ransack`

---

### 3. `resource_permissions` → `Resource::Permission`

Grants specific users access to a `shared` visibility item.

**Access level enum:** `viewer`, `editor`

| Level | Capabilities |
|---|---|
| `viewer` | Can view and download the file |
| `editor` | Can view, download, and update name/description/notes |

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `item_id` | bigint FK | `belongs_to :item, class_name: 'Resource::Item'` |
| `grantee_id` | bigint FK | `belongs_to :grantee, class_name: 'User'` |
| `access_level` | integer enum | `viewer`, `editor`; default `viewer` |
| `granted_at` | datetime | when access was granted |
| `expires_at` | datetime | nullable; permission expiry |
| `created_at` / `updated_at` | datetime | |

> Unique index on `[item_id, grantee_id]`.
> Pundit checks permissions here when `item.visibility == :shared`.

**Concerns / Gems:** `ransack`

---

### 4. `resource_taggings` → `Resource::Tagging`

Polymorphic link between a `Resource::Item` and any taggable entity.
Taggable types: `Circle::Contact`, `Circle::Event`, `Resource::Category`.

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `item_id` | bigint FK | `belongs_to :item, class_name: 'Resource::Item'` |
| `taggable_id` | bigint | polymorphic FK |
| `taggable_type` | string | `'Circle::Contact'`, `'Circle::Event'`, `'Resource::Category'` |
| `created_at` / `updated_at` | datetime | |

> Unique index on `[item_id, taggable_type, taggable_id]`.

**Taggable types and their meaning:**

| Taggable | Semantics |
|---|---|
| `Circle::Contact` | "This resource features / is about this person" |
| `Circle::Event` | "This resource was created at / belongs to this event" |
| `Resource::Category` | "This resource also belongs to this category (secondary)" |

**Concerns / Gems:** `ransack`

---

### 5. `resource_share_links` → `Resource::ShareLink`

Generates a unique, optionally expiring, optionally password-protected shareable URL
for any `Resource::Item` (regardless of visibility setting).

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `item_id` | bigint FK | `belongs_to :item, class_name: 'Resource::Item'` |
| `token` | string | secure random URL token, unique |
| `label` | string | optional human label (e.g. "Shared with client") |
| `expires_at` | datetime | nullable; link auto-expires |
| `password_digest` | string | nullable; bcrypt digest for password-protected links |
| `access_count` | integer | number of times accessed, default 0 |
| `max_access_count` | integer | nullable; auto-revoke after N accesses |
| `revoked_at` | datetime | nullable; manual revocation |
| `created_at` / `updated_at` | datetime | |

> `token` has a unique index.
> A link is considered **valid** if: `revoked_at IS NULL` AND (`expires_at IS NULL` OR `expires_at > NOW()`) AND (`max_access_count IS NULL` OR `access_count < max_access_count`).

**Concerns / Gems:** `ransack`

---

## File Structure

```
app/
├── models/
│   ├── resource.rb                           ← namespace module
│   └── resource/
│       ├── category.rb
│       ├── item.rb
│       ├── permission.rb
│       ├── tagging.rb
│       └── share_link.rb
├── uploaders/
│   └── resource_uploader.rb                  ← Shrine uploader (derivatives, metadata)
├── grape/
│   └── api/
│       ├── representers/
│       │   └── resource/
│       │       ├── category_representer.rb
│       │       ├── item_representer.rb
│       │       ├── permission_representer.rb
│       │       ├── tagging_representer.rb
│       │       └── share_link_representer.rb
│       └── searches/
│           └── resource/
│               ├── item_search.rb
│               └── category_search.rb
└── services/
    └── resource/
        ├── access_checker.rb                 ← centralised visibility/permission logic
        ├── share_link_validator.rb           ← checks token validity (expiry, revoke, password)
        └── tagging_bulk_sync.rb              ← sync a resource's taggings in one call
```

---

## Migrations (Order)

1. `create_resource_categories`
2. `create_resource_category_hierarchies` ← auto-generated by `closure_tree` migration helper
3. `create_resource_items`
4. `create_resource_permissions`
5. `create_resource_taggings`
6. `create_resource_share_links`

---

## Key Gem Usages Per Model

| Model | `closure_tree` | `acts_as_list` | `paranoia` | `paper_trail` | `shrine` | `friendly_id` | `ransack` |
|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Category | ✓ | ✓ | ✓ | – | – | ✓ | ✓ |
| Item | – | – | ✓ | ✓ | ✓ | – | ✓ |
| Permission | – | – | – | – | – | – | ✓ |
| Tagging | – | – | – | – | – | – | ✓ |
| ShareLink | – | – | – | – | – | – | ✓ |

---

## Access Control Logic

Handled by `Resource::AccessChecker` service and enforced in Pundit policies.

```
Can current_user view Resource::Item?
  ├── item.visibility == :private  → only if item.user_id == current_user.id
  ├── item.visibility == :public   → yes (anyone, even unauthenticated via ShareLink)
  └── item.visibility == :shared   → item.user_id == current_user.id
                                     OR item.permissions.exists?(grantee_id: current_user.id,
                                                                  active: true)
```

ShareLink access (unauthenticated path):
```
1. Validate token (not expired, not revoked, not over max_access_count)
2. If password_digest present → verify submitted password
3. Increment access_count
4. Return item file
```

---

## Cross-Module Tagging

The `Resource::Tagging` table creates loose cross-module references.
**No FK constraints** are added to `circle_contacts` or `circle_events` tables —
references use `taggable_type` / `taggable_id` (polymorphic), consistent with how
`public_activity` and other polymorphic gems work in this project.

**Reverse lookups** (from Circle module perspective, add to models):
```ruby
# In Circle::Contact
has_many :resource_taggings, class_name: 'Resource::Tagging',
         as: :taggable, dependent: :destroy
has_many :resources, class_name: 'Resource::Item', through: :resource_taggings, source: :item

# In Circle::Event
has_many :resource_taggings, class_name: 'Resource::Tagging',
         as: :taggable, dependent: :destroy
has_many :resources, class_name: 'Resource::Item', through: :resource_taggings, source: :item
```

---

## User Model Integration

Add to `app/models/user.rb`:

```ruby
# Resources
has_many :resource_categories, class_name: 'Resource::Category', dependent: :destroy
has_many :resource_items,      class_name: 'Resource::Item',     dependent: :destroy
# Items shared with this user by others
has_many :resource_permissions, class_name: 'Resource::Permission',
                                 foreign_key: :grantee_id, dependent: :destroy
has_many :shared_resource_items, class_name: 'Resource::Item',
                                  through: :resource_permissions, source: :item
```

---

## Grape API Namespaces

| Resource | Endpoints |
|---|---|
| Categories | `GET/POST /api/resources/categories`, `GET/PATCH/DELETE /api/resources/categories/:id` |
| Items | `GET/POST /api/resources/items`, `GET/PATCH/DELETE /api/resources/items/:id` |
| Items by category | `GET /api/resources/categories/:id/items` |
| Permissions | `GET/POST /api/resources/items/:id/permissions`, `PATCH/DELETE /api/resources/permissions/:id` |
| Taggings | `GET/POST /api/resources/items/:id/taggings`, `DELETE /api/resources/taggings/:id` |
| Share Links | `GET/POST /api/resources/items/:id/share_links`, `DELETE /api/resources/share_links/:id` |
| Public access | `GET /api/resources/share/:token` — unauthenticated endpoint |

---

## Pundit Policy Summary

| Model | Owner | Shared grantee | Public |
|---|---|---|---|
| Category | Full CRUD (`user_id`) | — | — |
| Item (`private`) | Full CRUD | — | — |
| Item (`shared`) | Full CRUD | Read + optional edit per `access_level` | — |
| Item (`public`) | Full CRUD | — | Read via ShareLink |
| Permission | Owner only | — | — |
| Tagging | Owner only | — | — |
| ShareLink | Owner only | — | Read via token |

---

## Implementation Phases

### Phase 1 — Foundation
- All 6 migrations (including `closure_tree` hierarchy table)
- `resource.rb` namespace module
- All 5 model files with validations, enums, associations, and gem concerns
- `ResourceUploader` (Shrine) with derivatives and metadata extraction
- User model `has_many` wiring

### Phase 2 — Category Tree
- `Resource::Category` with `closure_tree` hierarchy
- `acts_as_list` sibling ordering
- `friendly_id` slug generation
- CRUD + tree traversal (ancestors, descendants, siblings)

### Phase 3 — Access Control
- `Resource::Permission` CRUD
- `Resource::AccessChecker` service
- Pundit policies for all models

### Phase 4 — Tagging System
- `Resource::Tagging` CRUD
- `Resource::TaggingBulkSync` service
- Reverse `has_many :resources` on `Circle::Contact` and `Circle::Event`

### Phase 5 — Share Links
- `Resource::ShareLink` CRUD
- `Resource::ShareLinkValidator` service
- Public `GET /api/resources/share/:token` endpoint (no auth)
- Password-protected link support (`bcrypt`)

### Phase 6 — API Layer
- Grape endpoints + Grape::Entity representers for all resources
- Ransack filters (`item_search.rb`, `category_search.rb`)
- Kaminari pagination
- Grape-swagger documentation

### Phase 7 — Frontend (Hotwire)
- Resource library grid/list view (filtered by type, category, visibility)
- Category tree sidebar (Turbo Frames)
- File upload with progress (Stimulus + Shrine direct upload)
- Item detail page (preview, taggings, permissions, share links)
- Share link management panel
