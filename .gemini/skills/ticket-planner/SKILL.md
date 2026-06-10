---
name: ticket-planner
description: Plan work for a ticket with branch naming, workflow, and implementation steps
argument-hint: [TICKET-DETAIL-FILE]
---

# Ticket Planner Skill

**Input:** Path to a ticket detail file containing sprint, ticket ID, and description  
**Output:** Comprehensive ticket plan with branch strategy, git workflow, and implementation roadmap

## Prerequisites

- Input file must contain: `SPRINT-NAME`, `TICKET-ID`, `TICKET-URL`, `TICKET-TITLE`, `TICKET-DESCRIPTION`
- Reference guide at `.agents/skills/ticket-planner/resources/guide.md` (contains Gitflow standards and branch naming rules)

## Execution Steps

### Phase 1: Extract Ticket Context

1. **Read the ticket detail file** (argument: `$0`)
   - Extract: `SPRINT-NAME`, `TICKET-ID`, `TICKET-URL`, `TICKET-TITLE`, `TICKET-DESCRIPTION`
   - Validate that all fields are present

2. **Read the project guide** (`.agents/skills/ticket-planner/resources/guide.md`)
   - Review the Branch Naming Convention section
   - Review the Commit Message Convention section
   - Review the Standard Development Flow section
   - Note any project-specific rules or scopes

### Phase 2: Design the Git Workflow

3. **Determine the branch type**
   - `feature/` — for new functionality
   - `fix/` — for bug fixes (sprint work)
   - `hotfix/` — for production emergencies only
   - `chore/` — for dependencies, config, CI updates
   - `refactor/` — for code restructure with no behavior change
   
   Choose based on the ticket's nature

4. **Create the branch name**
   - Format: `<type>/<TICKET-ID>-<short-description>`
   - Rules from guide.md:
     - Lowercase only, hyphen-separated
     - Description: max 5 words, meaningful at a glance
     - No spaces or special characters
   
   - Example for ticket "9-create-fe-ui-service-section": `feature/9-create-service-ui`

5. **Outline the development flow**
   - Base branch: `main` (or `develop` depending on project setup)
   - PR target: `main` (per Standard Development Flow section 5)
   - Reviewer assignment strategy: "Lead Dev or senior developer"
   - QA environment: staging (after PM/Lead Dev release promote)

### Phase 3: Design Implementation Roadmap

6. **Break down the ticket into high-level tasks**
   - Analyze the ticket description
   - Identify key deliverables (backend, frontend, database, etc.)
   - List major steps in dependency order
   - **Format:** Bullet list with task titles (no extensive detail — the dev fills this in during work)
   
   Example tasks for a Service CRUD feature:
   ```
   - Create Service model with validations
   - Add database migration for services table
   - Create ServicesController with CRUD actions
   - Build index view with search/sort
   - Add form for create/edit
   - Implement tenant scoping for security
   - Write tests
   ```

7. **Identify scope areas**
   - Which parts of the codebase will be modified?
   - Database changes? (model, migration)
   - Frontend changes? (views, controllers, Stimulus JS)
   - Backend API changes?
   - Configuration changes?

8. **Note key conventions & constraints**
   - Multi-tenant scoping via `current_tenant` (if applicable)
   - Rails naming conventions to follow
   - Security patterns (e.g., authorization checks)
   - Testing requirements
   - Dependency issues to watch for

### Phase 4: Generate the Plan Document

9. **Create the ticket plan file**
   - Output path: `docs/sprints/#{SPRINT_NAME}/#{TICKET_ID}/ticket-plan.md`
   - Create the directory structure if it doesn't exist
   - Use the template structure below

10. **Fill the plan with**
    - Ticket metadata (ID, title, URL, created date)
    - Branch name and type
    - Implementation tasks (ordered by dependency)
    - Scope areas
    - Key considerations
    - Commit message conventions to follow
    - Development flow steps (reference guide.md)

## Ticket Plan Template

Use this structure for `docs/sprints/#{SPRINT_NAME}/#{TICKET_ID}/ticket-plan.md`:

```markdown
# Ticket Plan: #{TICKET_ID}

## Ticket Information

| Field | Value |
|-------|-------|
| **Ticket ID** | #{TICKET-ID} |
| **Sprint** | #{SPRINT-NAME} |
| **Title** | #{TICKET_TITLE} |
| **URL** | #{TICKET-URL} |
| **Date Created** | YYYY-MM-DD |
| **Assigned To** | You |

## Git Strategy

### Branch Information

| Element | Value |
|---------|-------|
| **Branch Type** | `feature` / `fix` / `chore` / `refactor` |
| **Branch Name** | `<type>/<TICKET_ID>-<short-description>` |
| **Based On** | `main` |
| **Target PR Branch** | `main` |

**Example:** `feature/9-create-service-ui`

### Development Flow

1. Create feature branch from `main`
2. Implement work following the tasks below
3. Commit often using Conventional Commits format: `<type>(<scope>): <summary>`
   - Reference: [Commit conventions in guide.md](file:///Users/rizky_budi/Work/own/rails/rocket_station/.agents/skills/ticket-planner/resources/guide.md#commit-message-convention)
4. Open PR to `main` with description and ticket link
5. Assign reviewer (Lead Dev or senior developer)
6. Address feedback and merge
7. PM/Lead Dev opens release PR `main` → `staging`
8. QA validates in staging
9. After sign-off, mark ticket **Done**

## Implementation Tasks

Break down the work into ordered steps:

- [ ] **Task 1:** Brief description (e.g., "Create Service model with validations")
- [ ] **Task 2:** Brief description (e.g., "Add database migration")
- [ ] **Task 3:** Brief description (e.g., "Build controller with CRUD actions")
- [ ] **Task 4:** Brief description (e.g., "Create views (index, new, edit, show)")
- [ ] **Task 5:** Brief description (e.g., "Implement authentication & authorization")
- [ ] **Task 6:** Brief description (e.g., "Add tests")

*Note: Expand each task with specifics as you work through it.*

## Scope & Areas Affected

- **Backend:** Models, controllers, migrations, services
- **Frontend:** Views, Stimulus controllers, CSS
- **Database:** Table(s) to create/modify
- **API:** Any new endpoints or serializers
- **Other:** Config, CI, dependencies

## Key Considerations

### Security
- [ ] Multi-tenant isolation enforced via `current_tenant`
- [ ] Row-level scoping in all queries
- [ ] Authorization checks on actions

### Architecture
- [ ] Follow existing Rails patterns (controller structure, naming)
- [ ] Use established helpers (e.g., `Pagy` for pagination)
- [ ] Maintain consistency with similar features

### Testing
- [ ] Add model validations & specs
- [ ] Test controller actions
- [ ] Include edge cases

### Dependencies
- [ ] No new gems unless critical
- [ ] Check for version conflicts
- [ ] Update Gemfile.lock after bundle install

## Commit Message Convention

When committing work on this ticket, use:

```
<type>(<scope>): <short summary — imperative, under 72 chars>

Explain WHY for non-obvious changes (optional).

Refs: ##{TICKET-ID}
```

**Commit Types:** feat, fix, refactor, chore, test, docs  
**Scopes:** Relevant to this ticket (e.g., `services`, `invoices`, `tenant`)

Example: `feat(services): add Service CRUD with tenant isolation`

## Additional Notes

- Reference the [full Gitflow guide](file:///Users/rizky_budi/Work/own/rails/rocket_station/.agents/skills/ticket-planner/resources/guide.md) for detailed workflows
- Use `/commit` skill to generate commit messages
- Reference ticket plan in commit body for context
- Update this file if requirements change during work

---

*Generated on: YYYY-MM-DD*
```

## Output

1. **Display the plan** to the user in the terminal/IDE
2. **Create the file structure** at `docs/sprints/#{SPRINT_NAME}/#{TICKET_ID}/ticket-plan.md`
3. **Confirm completion** with a summary of:
   - Branch name and type
   - Key tasks (high-level)
   - Location of the plan file
   - Reference to use `/commit` skill for conventional commits

## Tips for a Good Ticket Plan

✅ **DO:**
- Keep task descriptions concise
- Order tasks by dependency (database migrations before models that use them)
- Link to guide.md for reference
- Include security considerations upfront
- Reference the scope table from guide.md

❌ **DON'T:**
- Write overly detailed implementation code in the plan
- Include design decisions that belong in commit messages
- Create tasks that are too small or too large (aim for 1-2 hour chunks)
- Skip security/multi-tenancy considerations

## Related Skills

- `/commit` — Generate conventional commit messages (references this ticket's plan for context)