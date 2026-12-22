# Playwright CDP Runner Prompt Example

Use this prompt pattern when you want test scenarios formatted for Chrome DevTools Protocol execution connected to your active browser.

```markdown
/agent-scenario-builder

Ticket: PRD-PAY-88 Payment Status Verification
Platform URL: http://localhost:3000/payments
Runner: Playwright CDP (port 9222)

Acceptance Criteria:
1. Pending payment banner updates to Paid within 5 seconds of webhook trigger.
2. User cannot re-submit payment once status changes to Paid.
3. Transaction reference ID matches the receipt modal.

Accounts:
- Subject: active-shopper@example.com (Logged in on port 9222)
- Control: guest-shopper@example.com (Unauthenticated session)

Special Instructions:
- Reuse the existing authenticated session on port 9222 to avoid re-logging in.
- Take screenshots at each state transition with the format TC<n>-step<n.n>-<short-description>.png.
- Do not render PDF. Keep spec in text format.
- When running the spec, follow the host profile Model Cost Split. A multi-step click loop uses the light slot when one exists. Write the analysis on the strong slot. One test case at a time on this browser.
```
