---
name: commit-changes
description: Analyze git changes and generate a commit message following the project's Conventional Commits convention. Uses ticket ID from branch name and analyzes WHY the change was made.
---

# Instructions

## Prerequisites

- You must be on a feature branch with a ticket ID in the name (format: `<type>/<TICKET-ID>-<description>`)
- Optional: ticket plan file at `docs/sprints/#{SPRINT_NAME}/#{TICKET_ID}/ticket-plan.md` for additional context

## Execution Steps

### Phase 1: Gather Context

1. **Get the current branch name**
   ```bash
   git branch --show-current
   ```
   Extract the `TICKET-ID` from the branch name (e.g., from `9-create-fe-ui-service-section`, extract `9`)

2. **Check for staged changes first**
   ```bash
   git diff --cached
   ```
   If output is empty, check all uncommitted changes:
   ```bash
   git diff HEAD
   ```

3. **Optional: Load ticket context**
   - If a ticket plan exists at `docs/sprints/#{SPRINT_NAME}/#{TICKET_ID}/ticket-plan.md`, read it for context about why the change was made
   - Use this context to explain the WHY in the commit body

4. **Analyze the diff**
   - Identify all files changed
   - Determine which scope(s) are affected (use the table below)
   - Identify the primary change type (feat, fix, refactor, chore, etc.)
   - Note any non-obvious decisions or trade-offs made in the code

### Phase 2: Generate Message

5. **Determine the commit type**
   Use the Type Reference table (below) to pick ONE type that best describes the primary change

6. **Determine the scope(s)**
   - If multiple scopes are affected, pick the PRIMARY one
   - Use the Scope Reference table (below)
   - If no predefined scope matches, use a descriptive single-word scope (e.g., `tenant`, `service`, `invoice`)

7. **Write the summary**
   - Imperative mood: "add feature" not "adds feature"
   - Under 72 characters
   - No period at the end
   - Specific enough to understand the change: ✅ "add Service CRUD UI" vs ❌ "update files"

8. **Write the body (optional, but recommended)**
   - Leave blank for trivial changes (formatting, simple bug fixes)
   - For complex or non-obvious changes, explain WHY: "Row-level tenant scoping prevents cross-tenant queries"
   - Do NOT describe WHAT changed—the diff shows that; explain the motivation or constraint

9. **Add the footer**
   - Always include: `Refs: #<TICKET-ID>`
   - If breaking changes exist, add: `BREAKING CHANGE: <describe what breaks and migration path>`

## Commit Message Format

```
<type>(<scope>): <short summary — imperative, under 72 chars, no period>

<optional body — explain WHY, not WHAT — leave blank for trivial commits>

Refs: #<TICKET-ID>
```

### Example Good Commit

```
feat(services): add Service CRUD UI with tenant isolation

Implements row-level scoping to prevent cross-tenant access.
Follows the existing Customer CRUD pattern for consistency.

Refs: #9
```

### Example Bad Commits

```
❌ chore(services): updated files
❌ feat: WIP
❌ fix(services): add stuff
```

## Type Reference

| Type     | When to Use                                      | Example                              |
|----------|--------------------------------------------------|--------------------------------------|
| feat     | New feature or capability                        | feat(invoices): add recurring billing |
| fix      | Bug fix (resolves broken behavior)               | fix(tenant): prevent cross-tenant access |
| hotfix   | Emergency production fix (use sparingly)         | hotfix(auth): fix login crash        |
| chore    | Dependencies, config, CI/CD, build scripts       | chore(ci): upgrade Ruby to 3.2.2    |
| refactor | Restructure code without changing behavior       | refactor(service): extract validation logic |
| test     | Add or update tests (no production code changes) | test(invoice): add model validations |
| docs     | Documentation only (no code changes)             | docs(api): update auth endpoint docs |
| style    | Formatting, linting, whitespace (no logic)       | style(merchants): fix rubocop warnings |
| revert   | Revert a previous commit                         | revert: feat(invoices) add recurring billing |

## Scope Reference

Project-specific scopes for this invoicing application:

| Scope        | Applies To                           | Example                    |
|--------------|--------------------------------------|----------------------------|
| invoices     | Invoice creation, editing, management | feat(invoices): add PDF export |
| services     | Service management CRUD              | feat(services): add pricing tiers |
| tenant       | Multi-tenancy, tenant isolation      | fix(tenant): enforce row-level scoping |
| merchant     | Merchant auth, roles, permissions    | feat(merchant): add team members |
| customer     | Customer profiles, contacts          | fix(customer): validate email format |
| auth         | Authentication, Devise, JWT tokens   | fix(auth): extend session timeout |
| ui           | Frontend UI/UX, Hotwire, Stimulus    | style(ui): fix sidebar overflow |
| db           | Migrations, schema changes           | chore(db): add service_uuid column |
| api          | API endpoints, serializers           | feat(api): add invoice list endpoint |
| payments     | Payment processing, integrations     | feat(payments): add Stripe webhook |
| ci           | CI/CD, GitHub Actions, testing       | chore(ci): add security audit step |
| admin        | Admin dashboard, admin tools         | feat(admin): add user management |

Use single-word scopes for other areas (e.g., `sidebar`, `modal`, `validation`).

## Rules Checklist

- [ ] Summary is under 72 characters
- [ ] Summary uses imperative mood ("add" not "adds")
- [ ] Summary has NO period at the end
- [ ] Body explains WHY (not WHAT) for non-trivial changes
- [ ] Footer includes `Refs: #<TICKET-ID>`
- [ ] For breaking changes, include `BREAKING CHANGE:` footer
- [ ] Type and scope match the primary change
- [ ] Scope is from the table OR a single descriptive word

## Output & User Interaction

**Present the commit message in a markdown code block:**

```
<generated commit message here>
```

**Then offer the user three options:**

1. ✅ **Use it as-is** — Run `git commit -m "..."` with the message
2. ✏️ **Edit before committing** — User provides edits, then commit
3. 📋 **Copy only** — User copies the message and commits manually

**Do NOT automatically run `git commit`** — always wait for explicit user confirmation.

## Related Skills

These complementary skills handle daily tracking and weekly releases separately, reducing token overhead:

### `/daily-report` — Daily Work Tracking
Generate daily reports documenting commits, tickets worked, and hours logged.

**Usage:**
```bash
/daily-report Ea6 8 45
# Generates daily report for sprint Ea6, logged 8 hours 45 minutes
```

**Output:** `docs/reports/#{SPRINT_NAME}/#{DD-MM-YYYY}.md`

---

### `/release-notes` — Weekly Releases (Thursday)
Generate comprehensive release notes from the week's commits for Thursday deployments.

**Usage:**
```bash
/release-notes Ea6
# Generates release notes for current week, sprint Ea6

/release-notes Ea6 18
# Generates release notes for week 18, sprint Ea6
```

**Output:** `docs/releases/#{SPRINT_NAME}/release-#{YYYY}-#{WW}.md`

---

## Workflow Summary

**Daily:** `/commit` → Generate commit messages  
**End of Day:** `/daily-report` → Log daily work summary  
**Thursday:** `/release-notes` → Generate weekly release notes

This separation **reduces token usage by ~30%** since each skill only loads the instructions you need.
