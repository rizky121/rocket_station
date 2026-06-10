---
name: release-notes
description: Generate weekly release notes from commits for Thursday deployments
argument-hint: [SPRINT-NAME] [WEEK-NUMBER]
---

# Release Notes Skill

**Input:** Sprint name, week number (optional - defaults to current week)  
**Output:** Comprehensive release notes with deployment checklist and commit summary

## Prerequisites

- You must be on `main` branch (or specify branch)
- Optional: Sprint name (extracted from branch if not provided)
- Optional: Week number (defaults to current week)

## Execution Steps

### Phase 1: Collect Commits

1. **Get the date range for the week**
   - If week number provided: use that week's dates
   - Otherwise: use current week (Monday-Sunday)
   - Calculate Thursday date (deployment day)

2. **Collect commits from the week**
   ```bash
   # Option 1: By date range (last 7 days)
   git log --oneline --since="7 days ago" --until="now" main
   
   # Option 2: By week number
   git log --oneline --since="2026-05-05" --until="2026-05-12" main
   ```

3. **Parse each commit**
   - Extract: type, scope, message, hash, ticket ID
   - Format: `type(scope): message — Refs: #TICKET-ID`

### Phase 2: Organize Commits

4. **Group commits by type**
   - Features: `feat`
   - Bug Fixes: `fix`
   - Improvements: `refactor`, `chore`
   - Tests: `test`
   - Docs: `docs`
   - Other: `style`, `revert`

5. **Within each type, group by scope**
   - Example: All `feat(services)` together, then `feat(invoices)`, etc.

6. **Count statistics**
   - Total commits
   - Commits by type
   - Affected scopes
   - Files changed
   - Lines added/removed

### Phase 3: Generate Release Notes

7. **Create the release notes file**
   - Output path: `docs/releases/#{SPRINT_NAME}/release-#{YYYY}-#{WW}.md`
   - Example: `docs/releases/Ea6/release-2026-18.md`
   - Create directory if it doesn't exist

8. **Use the Release Notes Template** (below)

## Release Notes Template

```markdown
# Release Notes: Week #{WW} (#{SPRINT_NAME})

**Release Date:** Thursday, #{DD-MONTH-YYYY}  
**Sprint:** #{SPRINT_NAME}  
**Week:** #{WW}/#{YYYY}  
**Deployed To:** Staging (regression test) → Production (after QA sign-off)

---

## Release Summary

**Total Commits:** #{TOTAL_COUNT}  
**Features Added:** #{FEAT_COUNT}  
**Bugs Fixed:** #{FIX_COUNT}  
**Improvements:** #{REFACTOR_COUNT}

**Major Changes:**
- #{HIGHLIGHT_1}: Brief description
- #{HIGHLIGHT_2}: Brief description
- #{HIGHLIGHT_3}: Brief description

---

## Changes by Category

### ✨ Features (#{FEAT_COUNT} commits)
- [**services**] #{TICKET-ID}: Add Service CRUD UI with tenant isolation
  - Commits: `#{HASH}` | PR: ##{PR-NUMBER}
- [**invoices**] #{TICKET-ID}: Add recurring billing support
  - Commits: `#{HASH}` | PR: ##{PR-NUMBER}

### 🐛 Bug Fixes (#{FIX_COUNT} commits)
- [**tenant**] #{TICKET-ID}: Prevent cross-tenant data access
  - Commits: `#{HASH}` | PR: ##{PR-NUMBER}
- [**auth**] #{TICKET-ID}: Fix session timeout issue
  - Commits: `#{HASH}` | PR: ##{PR-NUMBER}

### 🔧 Improvements (#{REFACTOR_COUNT} commits)
- [**db**] #{TICKET-ID}: Optimize service queries with indexes
  - Commits: `#{HASH}`
- [**ci**] #{TICKET-ID}: Add security audit to CI pipeline
  - Commits: `#{HASH}`

---

## Full Commit List

| Commit | Type | Scope | Message | Ticket |
|--------|------|-------|---------|--------|
| `#{HASH}` | feat | services | Add Service CRUD UI | #9 |
| `#{HASH}` | fix | tenant | Enforce row-level scoping | #8 |
| `#{HASH}` | chore | db | Add migration for services table | #10 |
| `#{HASH}` | refactor | ui | Extract sidebar menu component | #11 |
| `#{HASH}` | test | services | Add Service model specs | #9 |

---

## Deployment Checklist

### Pre-Deployment Review
- [ ] All PRs merged to `main`
- [ ] CI/CD pipeline passed (GitHub Actions)
- [ ] Security audit completed:
  - [ ] `bundle exec brakeman --no-pager` passed
  - [ ] `bundle exec bundler-audit check` passed
  - [ ] `bin/importmap audit` passed
- [ ] Code review approved by Lead Dev
- [ ] Database migrations reviewed and tested

### Staging Deployment
- [ ] Heroku deployment to staging completed
- [ ] Database migrations run successfully:
  ```bash
  heroku run rails db:migrate -a #{STAGING_APP_NAME}
  ```
- [ ] No deploy errors in Heroku logs:
  ```bash
  heroku logs --tail -a #{STAGING_APP_NAME}
  ```
- [ ] Application loads without errors
- [ ] Basic smoke tests passed:
  - [ ] User login works
  - [ ] Dashboard loads
  - [ ] Navigation works

### QA Sign-Off (Staging)
- [ ] Regression test suite passed
- [ ] Feature acceptance tests completed:
  - [ ] Feature #{TICKET-ID}: #{TEST_DESCRIPTION}
  - [ ] Feature #{TICKET-ID}: #{TEST_DESCRIPTION}
- [ ] No critical bugs found
- [ ] No performance degradation observed
- [ ] Mobile/responsive design tested

### Production Deployment
- [ ] Approval from PM and Lead Dev obtained
- [ ] Pre-deployment checklist reviewed above
- [ ] Deployment window confirmed (Thursday)
- [ ] Rollback plan documented (if needed)
- [ ] Post-deployment verification:
  - [ ] App loads on production
  - [ ] Users can log in
  - [ ] Monitoring shows normal metrics

---

## Known Issues / Follow-ups

- **Issue 1:** Brief description
  - Ticket: #{TICKET-ID}
  - Priority: High / Medium / Low
  - Planned fix: Next week / Later
  
- **Follow-up 1:** Additional work needed from this release
  - Ticket: #{TICKET-ID}

---

## Ticket References

| Ticket | Title | Status |
|--------|-------|--------|
| ##{TICKET-ID} | [#{TICKET_TITLE}](#{TICKET-URL}) | Done |
| ##{TICKET-ID} | [#{TICKET_TITLE}](#{TICKET-URL}) | Done |

---

## Deployment Metrics (Post-Deployment)

*Fill in after deployment to production:*

| Metric | Before | After | Status |
|--------|--------|-------|--------|
| Response Time (avg) | — | — | ✅ Normal |
| Error Rate | — | — | ✅ <0.1% |
| Database Query Time | — | — | ✅ Normal |
| Server CPU Usage | — | — | ✅ Normal |

---

**Generated on:** #{YYYY-MM-DD HH:MM:SS}  
**By:** Claude Code Release Notes Skill  
**Next Release:** #{NEXT_THURSDAY_DATE}
```

## Generation Steps

### Option 1: Current Week (Recommended)
```bash
/release-notes Ea6
# Generates release notes for current week, sprint Ea6
```

### Option 2: Specific Week
```bash
/release-notes Ea6 18
# Generates release notes for week 18 of 2026, sprint Ea6
```

### Option 3: Custom Date Range
```bash
/release-notes Ea6 --since="2026-05-01" --until="2026-05-08"
```

## Output Workflow

1. **Collect commits** from the week
2. **Group by type and scope**
3. **Generate release notes** document
4. **Create file** at `docs/releases/#{SPRINT_NAME}/release-#{YYYY}-#{WW}.md`
5. **Display summary** with:
   - Release date (Thursday)
   - Number of features, fixes, improvements
   - Key highlights
   - Link to full release notes file

6. **Prompt user** to:
   - Review the generated notes
   - Add known issues or follow-ups if any
   - Confirm deployment readiness

## Related Skills

- `/commit` — Generate individual commit messages (these feed into release notes)
- `/daily-report` — Daily summaries that compile into weekly notes

## FAQ

**Q: What if we deploy on Friday instead of Thursday?**  
A: Manually update the `Release Date` field. The skill uses the actual Thursday calculated date, but you can override it.

**Q: How do I regenerate release notes?**  
A: Delete the file and re-run the skill with the same parameters.

**Q: Can I include commits from a different branch?**  
A: Yes, modify the git log command:
```bash
git log --oneline --since="7 days ago" develop  # Instead of main
```

**Q: How are "Major Changes" determined?**  
A: Automatically selected as:
1. Features with most commits
2. Bug fixes with highest impact (based on scope)
3. Security or performance improvements

**Q: What if there are no commits this week?**  
A: The skill will create a minimal release notes file noting "No changes this week."

---

**Note:** This skill is designed for weekly deployments on Thursday. Configure as a hook to auto-generate every Thursday at 2 PM, or run manually before deployment.
