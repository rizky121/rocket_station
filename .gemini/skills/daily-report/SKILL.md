---
name: daily-report
description: Generate daily work report tracking commits, tickets, and hours worked
argument-hint: [SPRINT-NAME] [HOURS] [MINUTES]
---

# Daily Report Skill

**Input:** Sprint name, hours worked, minutes worked  
**Output:** Daily report documenting work completed and time spent

## Prerequisites

- You must have at least one commit on the current day
- Optional: Sprint name (if not provided, extracted from git branch)
- Optional: Hours and minutes worked (for time tracking)

## Execution Steps

### Phase 1: Gather Daily Context

1. **Get today's date and sprint name**
   ```bash
   date +%Y-%m-%d  # Today's date
   git branch --show-current  # Extract sprint from branch if needed
   ```

2. **Collect today's commits**
   ```bash
   git log --oneline --since="today" --until="tomorrow" --author="$(git config user.name)"
   ```
   Extract:
   - Commit hashes
   - Commit messages (with ticket IDs)
   - Changed file count

3. **Extract ticket information**
   - Parse `Refs: #TICKET-ID` from each commit message
   - Build list of worked tickets

### Phase 2: Generate Report

4. **Create the daily report document**
   - Output path: `docs/reports/#{SPRINT_NAME}/#{DD-MM-YYYY}.md`
   - Create directory if it doesn't exist

5. **Fill report with**
   - Date (DD-MONTH-YYYY format with ordinals: "8th May 2026")
   - Sprint name
   - List of commits with:
     - Commit hash (abbreviated)
     - Ticket ID
     - Commit message
     - Type (feat/fix/chore/etc from conventional commit)
   - Unique tickets worked on
   - Time tracked (hours + minutes)
   - Total files changed

## Daily Report Template

```markdown
# 📝 Daily Report [Billable Invoice App]: #{DD}-#{MONTH_NAME}-#{YYYY}
**Sprint:** #{SPRINT_NAME}

### 📊 Work Summary
```yaml
Commits: #{COMMIT_COUNT}
Tickets: #{UNIQUE_TICKETS}
Files:   #{FILE_COUNT}
Time:    #{HOURS}h #{MINUTES}m
```

### 💻 Commits Today
`#{HASH}` **feat:** | services | Add Service CRUD UI | (#9)
`#{HASH}` **fix:** | tenant | Fix row-level scoping | (#8)
`#{HASH}` **chore:** | db | Add migration | (#10)

### 🎫 Tickets Worked On
**#{TICKET-ID} — #{TICKET_TITLE}**
* **Status:** In Progress / Completed (#{COMMIT_COUNT})
* **Details:** Ticket context (max 8 words)

### 📝 Notes
*Add any blockers, decisions, or notes here*
```

## Output & User Interaction

1. **Display the report** to the user in the terminal
2. **Create/update** the report file at `docs/reports/#{SPRINT_NAME}/#{DD-MM-YYYY}.md`
3. **Show summary** with:
   - Number of commits today
   - Tickets worked on
   - Time logged
   - Link to report file

4. **Offer user options:**
   - ✅ **Save as-is** — Save the report
   - ✏️ **Edit before saving** — User provides edits
   - 📋 **Just show** — Display only, don't save

## Time Tracking Format

If time tracking arguments provided:
```bash
/daily-report Ea6 8 45
# Generates report for sprint Ea6, logged 8 hours 45 minutes
```

If not provided, prompt user:
```
How many hours did you work today?
How many minutes?
```

## Related Skills

- `/commit` — Generate individual commit messages (creates commits that feed into this report)
- `/release-notes` — Weekly summary of all daily reports

## FAQ

**Q: Can I backdate a report?**  
A: Yes, manually edit the file path and date field. Example:
```bash
# Report for May 5th
docs/reports/Ea6/2026-05-05.md
```

**Q: What if I forgot to log a commit?**  
A: Re-run the skill on the same day, or manually add commits to the Commits table.

**Q: How are total files counted?**  
A: Sum of unique files touched across all commits that day.

**Q: Can I append to an existing report?**  
A: Yes, the skill checks if the file exists and appends new commits.

---

**Note:** This skill is optional. Use it for daily time tracking and work documentation.
