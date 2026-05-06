# Project System Profile

## 1. Core Project Architecture and Framework Conventions
- **Framework:** Ruby on Rails (v7.1.x)
- **API Architecture:** API-centric architecture using [Grape](https://github.com/ruby-grape/grape) alongside standard Rails controllers. API endpoints and entities are structured inside the `app/grape/api/` directory.
- **Database:** PostgreSQL (`pg`).
- **Engine-Based Modularity:** Acts as a host application for various Rails engines to compartmentalize domains (e.g., `ewallet`, `plugins`, `RBOX-API`, `RBOX-TRX`).
- **Background Processing:** Sidekiq for asynchronous jobs and scheduled tasks (`sidekiq-scheduler`, `whenever`).
- **Frontend Assets:** Utilizes Hotwire stack (`turbo-rails`, `stimulus-rails`) and `importmap-rails` for JavaScript management. SCSS via `sassc-rails`.

## 2. Coding Preferences
- **Linter & Formatting:** Managed strictly by **RuboCop** (targeting Ruby 3.0+). The configuration disables `Style/Documentation` but enables new cops by default.
- **File Structure & Conventions:**
  - Standard Rails conventions for naming (snake_case for files, CamelCase for classes).
  - `# frozen_string_literal: true` is enforced at the top of all Ruby files.
  - Model schemas and table annotations are automatically generated at the bottom of model files using the `annotate` gem.
  - Development tools like `pry-byebug` and `better_errors` are used for debugging.

## 3. Primary Libraries and Dependencies
Prioritize using the following established libraries when building new features:

- **Authentication & Authorization:** `devise` for user authentication, `pundit` for authorization logic.
- **API Development:** `grape`, `grape-entity`, `grape-swagger` (for API documentation), and `active_model_serializers`.
- **State Management:** `aasm` for model state machines.
- **Data Integrity & Auditing:** 
  - `paper_trail` for versioning and auditing changes.
  - `paranoia` for soft deleting records.
  - `public_activity` for tracking user activity.
- **Hierarchy & Ordering:** `closure_tree` for hierarchical data structures, `acts_as_list` for ordered items.
- **File Uploads:** `shrine` for file attachments, supported by `image_processing` and `mini_magick`.
- **Filtering & Pagination:** `ransack` for advanced search filters, `kaminari` for pagination (including Grape API pagination via `grape-kaminari`).
- **Data Export & PDF:** `caxlsx` and `roo` for Excel manipulation; `wicked_pdf` for PDF generation.
- **Tagging & Localization:** `acts-as-taggable-on` for tags, `city-state` and `countries` for geospatial data.
- **Finance:** `money-rails` for handling currency and money values.
