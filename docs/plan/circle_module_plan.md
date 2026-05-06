# Circle Module Plan — Rocket Station

## Overview

A personal circle / network management module scoped per user. It manages contacts
organised into flexible groups (Family, Friend, Colleague, Community, and custom),
tracks events with participant assignments, logs interaction history, and records
relationships between contacts.

All models live in `app/models/circle/`, tables are prefixed `circle_`,
following the same namespace pattern used by `kanban`, `finance`, and `asset`.

---

## Domain Model Map

```
User
 ├── Circle::Group             (contact groupings: Family, Friend, Colleague, etc.)
 ├── Circle::Contact           (individual contact profiles)
 │    ├── Circle::ContactGroup (join: Contact ↔ Group, many-to-many)
 │    ├── Circle::Relationship (contact ↔ contact links, e.g. spouse, sibling)
 │    └── Circle::Interaction  (interaction log: calls, meetings, messages, etc.)
 └── Circle::Event             (events / gatherings)
      └── Circle::Participant  (event ↔ contact assignments with RSVP)
```

---

## Models & Tables

### 1. `circle_groups` → `Circle::Group`

User-defined groupings that organise contacts. Seeded with system defaults
(Family, Friend, Colleague, Community) but users may create any number of custom groups.

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `user_id` | bigint FK | `belongs_to :user` |
| `name` | string | e.g. "Family", "Work Team Alpha" |
| `category` | integer enum | `family`, `friend`, `colleague`, `community`, `custom` |
| `color` | string | hex color for UI badge |
| `icon` | string | icon identifier |
| `description` | text | optional |
| `position` | integer | `acts_as_list` ordering |
| `deleted_at` | datetime | paranoia soft-delete |
| `created_at` / `updated_at` | datetime | |

**Concerns / Gems:** `paranoia`, `acts_as_list`, `ransack`

---

### 2. `circle_contacts` → `Circle::Contact`

The core contact record — a person in the user's network.

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `user_id` | bigint FK | `belongs_to :user` |
| `first_name` | string | |
| `last_name` | string | |
| `nickname` | string | optional alias |
| `gender` | integer enum | `male`, `female`, `other`, `prefer_not_to_say` |
| `date_of_birth` | date | nullable |
| `email` | string | nullable |
| `phone` | string | primary phone |
| `secondary_phone` | string | nullable |
| `address` | text | nullable |
| `city` | string | nullable |
| `country` | string | nullable |
| `company` | string | employer / organisation |
| `job_title` | string | |
| `website` | string | personal or company site |
| `social_links` | jsonb | `{ instagram, linkedin, twitter, facebook, whatsapp, telegram }` |
| `notes` | text | freeform notes about this person |
| `avatar_data` | text | Shrine JSON |
| `status` | integer enum | `active`, `inactive`, `blocked` |
| `metadata` | jsonb | extensible extra fields |
| `deleted_at` | datetime | |
| `created_at` / `updated_at` | datetime | |

**Computed:** `full_name` → `"#{first_name} #{last_name}"` (instance method)

**Associations:**
```ruby
belongs_to :user
has_many :contact_groups,   class_name: 'Circle::ContactGroup',  dependent: :destroy
has_many :groups,           class_name: 'Circle::Group',          through: :contact_groups
has_many :relationships,    class_name: 'Circle::Relationship',   foreign_key: :contact_id, dependent: :destroy
has_many :interactions,     class_name: 'Circle::Interaction',    dependent: :destroy
has_many :participations,   class_name: 'Circle::Participant',    dependent: :destroy
has_many :events,           class_name: 'Circle::Event',          through: :participations
```

**Concerns / Gems:** `paranoia`, `paper_trail`, `shrine` (avatar), `ransack`

---

### 3. `circle_contact_groups` → `Circle::ContactGroup`

Join table — a contact may belong to many groups.

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `contact_id` | bigint FK | `belongs_to :contact, class_name: 'Circle::Contact'` |
| `group_id` | bigint FK | `belongs_to :group, class_name: 'Circle::Group'` |
| `created_at` / `updated_at` | datetime | |

> Unique index on `[contact_id, group_id]` prevents duplicates.

---

### 4. `circle_relationships` → `Circle::Relationship`

Directed link between two contacts (e.g. "Alice **is parent of** Bob").

**Relation type enum:**
`spouse`, `partner`, `parent`, `child`, `sibling`, `grandparent`, `grandchild`,
`cousin`, `aunt_uncle`, `niece_nephew`, `friend`, `colleague`,
`manager`, `direct_report`, `mentor`, `mentee`, `other`

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `contact_id` | bigint FK | the "source" contact |
| `related_contact_id` | bigint FK | the "target" contact |
| `relation_type` | integer enum | see list above |
| `notes` | text | optional context |
| `created_at` / `updated_at` | datetime | |

> Both FKs reference `circle_contacts`.
> Inverse relationships are managed at the application level —
> e.g. creating "Alice is parent of Bob" auto-creates "Bob is child of Alice"
> via an `after_create` callback.

**Concerns / Gems:** `ransack`

---

### 5. `circle_interactions` → `Circle::Interaction`

A timestamped log of interactions with a contact (calls, meetings, messages, visits, etc.).
May optionally be linked to a `Circle::Event`.

**Interaction type enum:**
`call`, `video_call`, `message`, `email`, `meeting`, `visit`,
`social_media`, `letter`, `gift_sent`, `gift_received`, `other`

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `contact_id` | bigint FK | `belongs_to :contact, class_name: 'Circle::Contact'` |
| `user_id` | bigint FK | who logged it |
| `event_id` | bigint FK | nullable; links to `Circle::Event` if part of one |
| `interaction_type` | integer enum | see list above |
| `interacted_at` | datetime | when the interaction happened |
| `duration_minutes` | integer | nullable; for calls / meetings |
| `summary` | string | short one-liner (e.g. "Caught up over coffee") |
| `notes` | text | detailed notes |
| `metadata` | jsonb | |
| `created_at` / `updated_at` | datetime | |

**Concerns / Gems:** `paper_trail`, `ransack`

---

### 6. `circle_events` → `Circle::Event`

An event or gathering — birthday, team meeting, community event, anniversary, etc.

**Event type enum:**
`gathering`, `meeting`, `celebration`, `birthday`, `anniversary`,
`conference`, `workshop`, `meal`, `trip`, `casual`, `other`

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `user_id` | bigint FK | owner / organiser |
| `name` | string | event title |
| `event_type` | integer enum | see list above |
| `description` | text | |
| `location` | string | venue or address |
| `external_url` | string | video call link, maps link, RSVP page, etc. |
| `starts_at` | datetime | |
| `ends_at` | datetime | nullable for open-ended events |
| `all_day` | boolean | default `false` |
| `notes` | text | organiser notes |
| `cover_image_data` | text | Shrine JSON |
| `status` | integer enum | `draft`, `upcoming`, `ongoing`, `completed`, `cancelled` |
| `metadata` | jsonb | |
| `deleted_at` | datetime | |
| `created_at` / `updated_at` | datetime | |

**Associations:**
```ruby
belongs_to :user
has_many :participants, class_name: 'Circle::Participant', dependent: :destroy
has_many :contacts,     class_name: 'Circle::Contact',     through: :participants
has_many :interactions, class_name: 'Circle::Interaction', dependent: :nullify
```

**Concerns / Gems:** `aasm` (status machine), `paranoia`, `shrine`, `paper_trail`, `ransack`

---

### 7. `circle_participants` → `Circle::Participant`

Assigns a contact to an event with an RSVP status and role.

**Role enum:** `organizer`, `host`, `speaker`, `attendee`, `guest`

**RSVP status enum:** `pending`, `accepted`, `declined`, `maybe`

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `event_id` | bigint FK | `belongs_to :event, class_name: 'Circle::Event'` |
| `contact_id` | bigint FK | nullable; `belongs_to :contact, class_name: 'Circle::Contact'` |
| `name` | string | fallback display name for external (non-contact) participants |
| `email` | string | nullable; for external participants |
| `role` | integer enum | default `attendee` |
| `rsvp_status` | integer enum | default `pending` |
| `notes` | text | per-participant note |
| `created_at` / `updated_at` | datetime | |

> `contact_id` is nullable to allow inviting external people not yet in the contact list.
> Unique index on `[event_id, contact_id]` (where `contact_id IS NOT NULL`) prevents duplicates.

**Concerns / Gems:** `aasm` (RSVP transitions), `ransack`

---

## File Structure

```
app/
├── models/
│   ├── circle.rb                          ← namespace module
│   └── circle/
│       ├── group.rb
│       ├── contact.rb
│       ├── contact_group.rb
│       ├── relationship.rb
│       ├── interaction.rb
│       ├── event.rb
│       └── participant.rb
├── grape/
│   └── api/
│       ├── representers/
│       │   └── circle/
│       │       ├── group_representer.rb
│       │       ├── contact_representer.rb
│       │       ├── relationship_representer.rb
│       │       ├── interaction_representer.rb
│       │       ├── event_representer.rb
│       │       └── participant_representer.rb
│       └── searches/
│           └── circle/
│               ├── contact_search.rb
│               ├── event_search.rb
│               └── interaction_search.rb
└── services/
    └── circle/
        ├── relationship_mirror.rb         ← auto-creates inverse relationship
        └── participant_bulk_invite.rb     ← add multiple contacts to an event at once
```

---

## Migrations (Order)

1. `create_circle_groups`
2. `create_circle_contacts`
3. `create_circle_contact_groups`
4. `create_circle_relationships`
5. `create_circle_events`
6. `create_circle_participants`
7. `create_circle_interactions`

---

## Key Gem Usages Per Model

| Model | `aasm` | `paranoia` | `paper_trail` | `shrine` | `acts_as_list` | `ransack` |
|---|:---:|:---:|:---:|:---:|:---:|:---:|
| Group | – | ✓ | – | – | ✓ | ✓ |
| Contact | – | ✓ | ✓ | ✓ | – | ✓ |
| ContactGroup | – | – | – | – | – | – |
| Relationship | – | – | – | – | – | ✓ |
| Interaction | – | – | ✓ | – | – | ✓ |
| Event | ✓ | ✓ | ✓ | ✓ | – | ✓ |
| Participant | ✓ | – | – | – | – | ✓ |

---

## Service Details

### `Circle::RelationshipMirror`
Called from `Circle::Relationship` `after_create` and `after_destroy` callbacks.
Maintains the inverse link automatically.

**Inverse map:**
| Relation | Inverse |
|---|---|
| `parent` | `child` |
| `child` | `parent` |
| `spouse` / `partner` | `spouse` / `partner` |
| `sibling` | `sibling` |
| `grandparent` | `grandchild` |
| `grandchild` | `grandparent` |
| `aunt_uncle` | `niece_nephew` |
| `niece_nephew` | `aunt_uncle` |
| `manager` | `direct_report` |
| `direct_report` | `manager` |
| `mentor` | `mentee` |
| `mentee` | `mentor` |
| `cousin` / `friend` / `colleague` / `other` | same |

### `Circle::ParticipantBulkInvite`
Accepts an `event` and an array of `contact_ids`.
Creates `Circle::Participant` records in bulk (skipping duplicates),
returning a summary of created / skipped counts.

---

## User Model Integration

Add to `app/models/user.rb`:

```ruby
# Circle
has_many :circle_groups,       class_name: 'Circle::Group',       dependent: :destroy
has_many :circle_contacts,     class_name: 'Circle::Contact',     dependent: :destroy
has_many :circle_events,       class_name: 'Circle::Event',       dependent: :destroy
has_many :circle_interactions, class_name: 'Circle::Interaction', dependent: :destroy
```

---

## Grape API Namespaces

| Resource | Endpoints |
|---|---|
| Groups | `GET/POST /api/circle/groups`, `GET/PATCH/DELETE /api/circle/groups/:id` |
| Contacts | `GET/POST /api/circle/contacts`, `GET/PATCH/DELETE /api/circle/contacts/:id` |
| Contact Groups | `POST /api/circle/contacts/:id/groups`, `DELETE /api/circle/contacts/:id/groups/:group_id` |
| Relationships | `GET/POST /api/circle/contacts/:id/relationships`, `DELETE /api/circle/relationships/:id` |
| Interactions | `GET/POST /api/circle/contacts/:id/interactions`, `GET/PATCH/DELETE /api/circle/interactions/:id` |
| Events | `GET/POST /api/circle/events`, `GET/PATCH/DELETE /api/circle/events/:id` |
| Participants | `GET/POST /api/circle/events/:id/participants`, `PATCH/DELETE /api/circle/participants/:id` |
| Bulk Invite | `POST /api/circle/events/:id/participants/bulk_invite` |

---

## Pundit Policy

All circle data is strictly personal: `user_id == current_user.id` on every policy.

**Special case — `Circle::Participant`:**
The participant is nested under `Circle::Event`, so the policy checks
`record.event.user_id == current_user.id`.

**Special case — `Circle::Relationship`:**
Checks `record.contact.user_id == current_user.id`.

---

## Implementation Phases

### Phase 1 — Foundation
- All 7 migrations
- `circle.rb` namespace module
- All 7 model files with validations, enums, associations, and gem concerns
- User model `has_many` wiring
- `Circle::RelationshipMirror` service (inverse relationship auto-creation)

### Phase 2 — Events & Participants
- `Circle::Event` with `aasm` status machine
- `Circle::Participant` with RSVP `aasm` transitions
- `Circle::ParticipantBulkInvite` service

### Phase 3 — Interaction Log
- `Circle::Interaction` CRUD
- Optional event linkage

### Phase 4 — API Layer
- Grape endpoints + Grape::Entity representers for all resources
- Ransack search integration (`contact_search.rb`, `event_search.rb`, `interaction_search.rb`)
- Kaminari pagination
- Grape-swagger documentation

### Phase 5 — Authorization
- Pundit policies for all Circle models

### Phase 6 — Frontend (Hotwire)
- Contact list with group filter sidebar (Turbo Frames)
- Contact detail page (profile, groups, relationships, interaction timeline)
- Event calendar / list view
- Event detail page with participant RSVP management (Turbo Streams)
- Interaction log feed per contact
