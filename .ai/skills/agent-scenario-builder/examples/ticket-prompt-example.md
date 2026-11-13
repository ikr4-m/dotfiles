# Ticket to Spec Prompt Example

Use this prompt pattern when you have a specific ticket and acceptance criteria.

```markdown
/agent-scenario-builder

Ticket: US-633 Field Trainer and Learning Agent Roles
Platform URL: https://racer.ismaya.id
Runner: Playwright CDP (port 9222)

Acceptance Criteria:
1. One user can hold Field Trainer and Learning Agent roles at the same time.
2. Field Trainer can create batches for all classroom courses across all outlets.
3. Learning Agent can only create batches for unlocked courses in their own outlet.
4. Role changes must appear in the audit log with actor name and timestamp.

Accounts:
- Admin: chrisna@example.com (Full access to User Management)
- Subject 1: reza@example.com (Granted Field Trainer and Learning Agent, Gandaria outlet)
- Subject 2: slamet@example.com (Granted Learning Agent only, Pacific Place outlet)
- Control: andi@example.com (Standard employee, Foogu outlet, no special roles)

Special Instructions:
- Batch creation screens (LRN-E10) are not released yet. Mark those steps BLOCKED instead of FAIL.
- Create fresh test records for course access permissions.
- Keep test spec in text format. Do not render PDF.
```
