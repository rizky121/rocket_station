# Gitflow and Pull Requests

## Purpose

This SOP defines the Git branching strategy, branch naming conventions, commit message standards, and hotfix procedures for all Billable repositories. Its goal is to ensure that every code change is traceable, reviewable, and predictable across the Rails backend, iOS/Android native apps, and Hotwire Admin dashboard.

## Scope

This document applies to:
- All developers
- QA testers
- Project Manager

It covers all active Billable repositories on GitHub.

## Core Principles

- All work must be tied to a Github Sprints ticket before a branch is created.
- No developer pushes directly to main or staging — all changes go through Pull Requests.
- QA sign-off is a mandatory gate before any promote to main.
- Hotfixes are the only exception to the normal flow and must be merged back to staging and develop immediately after deploying.
- Branch names must include the Github Sprints ticket ID for full traceability.

## Branch Structure

Billable maintains four branch tiers:

| Branch             | Environment   | Purpose                        | Who can push                    |
|--------------------|---------------|--------------------------------|---------------------------------|
| main               | Production    | Reflects live production code  | PM + Lead Dev (via PR only)     |
| staging            | Staging / QA  | Release candidate, QA sign-off | PM + Lead Dev (via PR only)     |
| develo             | Integration   | Sprint integration branch      | All devs (via PR, 1 approval)   |
| feature/* fix/* hotfix/* | Local / Dev | Active work per ticket      | Ticket owner                    |

## Branch Naming Convention

All working branches must follow this format:

```
<type>/<TICKET-ID>-<short-description>
```

Where:
- `<type>` is one of: `feature`, `fix`, `hotfix`, `chore`, `refactor`
- `<TICKET-ID>` is the Github Sprints ticket ID
- `<short-description>` is lowercase, hyphen-separated, max 5 words

### Branch Type Reference

| Type     | Use For                           | Example                                  |
|----------|-----------------------------------|------------------------------------------|
| feature  | New functionality                 | `feature/Ea6-I14-digital-pass-scheduling` |
| fix      | Bug fix (sprint work)             | `fix/Ea6-I10-relay-timeout-error`         |
| hotfix   | Production emergency              | `hotfix/Ea6-I12-qr-scan-crash`            |
| chore    | Deps, config, CI changes          | `chore/Ea6-I15-upgrade-ruby-version`      |
| refactor | Code restructure, no behavior change | `refactor/Ea6-I09-extract-pass-service` |

### Rules

- Never use uppercase letters or spaces in branch names.
- Keep descriptions short and meaningful — readable at a glance in GitHub.
- One branch per ticket. Do not reuse branches across different tickets.
- Delete the branch after the PR is merged.

## Standard Development Flow

> **Information:** This is the default path for all sprint work (features, bugs, chores). Every step must be completed in order.

1. Confirm the Github Sprints ticket is in **Ready**.
2. Create the branch from `main` using the naming convention.
3. Move the ticket to **In progress** in Github Sprints.
4. Implement the work. Commit often using the commit convention.
5. Open a Pull Request from your branch into `main`. Add a title, description, and link the ticket.
6. Move the ticket to **Review**. Assign the Lead Dev or another senior dev as reviewer.
7. Address review feedback. Once approved, merge the PR into `main`.
8. PM or Lead Dev opens a PR from `main` into `staging`. This is the release promote.
9. Move the ticket to **QA**. QA validates the change in the staging environment.
10. After QA sign-off, PM or Lead Dev opens a PR from `staging` into `main` and merges.
11. Mark the ticket as **Done** in Github Sprints.

## Commit Message Convention

Billable uses [Conventional Commits](https://www.conventionalcommits.org/) as the standard for all commit messages. Consistent commit messages make the changelog, code reviews, and release notes significantly easier to manage.

### Format

```
<type>(<scope>): <short summary>

[optional body - explain WHY, not what]

[optional footer - refs ticket, breaking changes]
```

### Commit Type Reference

| Type     | When to Use                          | Example                                      |
|----------|--------------------------------------|----------------------------------------------|
| feat     | New feature or capability            | `feat(passes): add schedule recurrence`       |
| fix      | Bug fix                              | `fix(relay): resolve timeout on unlock`       |
| hotfix   | Emergency production fix             | `hotfix(qr): fix scan crash on iOS 17`        |
| chore    | Build, deps, config, CI changes      | `chore(ci): add PR lint check`                |
| refactor | Code restructure, no behavior change | `refactor(auth): extract token service`       |
| test     | Adding or updating tests             | `test(units): add unit model specs`           |
| docs     | Documentation changes only           | `docs(api): update auth endpoint desc`        |
| style    | Formatting, linting (no logic change)| `style(admin): fix rubocop warning`           |
| revert   | Reverting a previous commit          | `revert: feat(passes) add schedule recurrence`|

### Scope Reference

The scope is the area of the codebase affected. Use one of the following:

| Scope         | Applies To                              |
|---------------|-----------------------------------------|
| auth          | Authentication, tokens, WorkOS          |
| passes        | Digital passes, pass schedules          |
| relay         | Relay and zone hardware logic           |
| qr            | QR                                      |
| calls         | Call events and recordings              |
| residents     | Resident profiles and onboarding        |
| units         | Unit and cluster management             |
| communities   | Community and property management       |
| admin         | Hotwire Admin dashboard                 |
| api           | Public API endpoints                    |
| notifications | Push/SMS notifications (Noticed, Twilio)|
| ci            | CI/CD pipeline, GitHub Actions          |
| ios           | iOS native app specific changes         |
| android       | Android native app specific changes     |

### Rules

- The summary line must be under 72 characters.
- Write the summary in the imperative mood: "add feature" not "adds feature".
- Do not end the summary with a period.
- The body is optional but strongly recommended when the change is non-obvious. Explain the **WHY**, not the what — the what is visible in the diff.
- Reference the Github Sprints ticket in the footer using `Refs: #TICKET-ID`.
- For breaking changes, add `BREAKING CHANGE` in the footer with a description.

### Commit Message Template

```
<type>(<scope>): <short summary — imperative, under 72 chars>

# WHY was this change made? What problem does it solve?
# (Leave blank for trivial commits)

<optional body>

# Footer — always include the ticket reference
Refs: #<TICKET-ID>

# For breaking changes only:
# BREAKING CHANGE: <describe what breaks and migration path>
```

### Good vs Bad Commit Messages

| Good                                                     | Bad                        |
|----------------------------------------------------------|----------------------------|
| `feat(passes): add expiry validation to digital passes`  | `fix stuff`                |
| `fix(relay): handle null zone_id on unlock request`      | `WIP`                      |
| `chore(ci): add rubocop lint step to PR workflow`        | `updated files`            |
| `refactor(auth): extract JWT decode into TokenService`   | `changes`                  |
| `test(residents): add spec for phone OTP verification`   | `added test for the thing` |

## Hotfix Flow

> **Information:** A hotfix is only for true production emergencies. It is **NOT** a shortcut for urgent sprint work.

### Hotfix Scenarios

- Production outage — app fully down or unreachable.
- Authentication completely broken — users cannot log in.
- Door or gate access failure affecting all residents of a community.
- QR scan crash preventing visitor entry.
- Critical data corruption risk.
- Security vulnerability requiring immediate mitigation.

### Hotfix Procedure

1. Create a Github Sprints ticket (even if done after the immediate response starts). Use ticket prefix `PROD-`.
2. Create a hotfix branch from main: `hotfix/PROD-XXXX-short-description`.
3. Implement the smallest safe fix possible. Keep scope minimal.
4. Open a PR into `main`. Get Lead Dev approval. If system is actively down and time does not allow, a direct push is permitted — document it in the ticket immediately.
5. Deploy main to production.
6. QA validates the hotfix in production (or fastest available environment).
7. **Mandatory merge back:** merge the same fix into `staging`, then into `main`. Do not skip this step.
8. Create a follow-up ticket for any cleanup, tests, or related work that could not be done in the emergency.
9. Mark the ticket as **Done**.

### Hotfix Commit Convention

Use the `hotfix` type in the commit message to make the emergency change clearly visible in history.

```
hotfix(qr): fix scan crash on iOS 17 with dark mode enabled

QR scanner was calling deprecated AVCaptureVideoPreviewLayer API
that crashes on iOS 17 when system dark mode is active.
Replaced with the AVFoundation 2023 equivalent.

Refs: #PROD-001
```

### Direct Push Exception

A direct push to main is only acceptable when **ALL** of the following are true:

- The issue is actively impacting production right now.
- Waiting for a full PR review would create unacceptable downtime or risk.
- The fix is very small and well-understood by the developer.
- The change is documented in the Github Sprints ticket immediately after deployment.
- The fix is merged back into staging and development right away.

> **Information:** The direct push exception is for emergencies, not convenience. Misuse undermines the release process and removes visibility for the PM and QA.

## GitHub Branch Protection Rules

The following rules must be configured in GitHub repository settings before the team begins working with this strategy.

| Branch       | Direct push | PR required  | Approvals       | Force push |
|--------------|-------------|--------------|-----------------|------------|
| main         | Blocked     | Required     | PM or Lead Dev  | Blocked    |
| feature/* fix/* | Owner only | Not required |               | Allowed    |
| hotfix/      | Owner only  | Recommended  | Lead Dev        | Allowed    |

## Team Rules Summary

- No branch without a Github Sprint ticket.
- No direct push to main, staging, or develop.
- Branch naming must include the ticket ID.
- All commit messages follow the Conventional Commits format.
- QA sign-off is required before any staging → main promote.
- Hotfixes from main must be immediately merged back to staging and develop.
- Delete merged feature/fix branches after the PR is closed.
- If in doubt, open a PR — never push directly to a protected branch.
