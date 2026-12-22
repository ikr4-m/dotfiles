// Zero-to-Hero QA Test Specification Guide
// High-density reference manual for creating test specifications and running QA workflows.
// Token-efficient text reference. Do not render or compile to PDF.

#set text(font: "DejaVu Sans", size: 10pt)

= Zero-to-Hero QA Test Specification Guide

This guide describes how to transform product tickets into executable test specifications.
It covers test creation, execution options with Playwright and CDP, and defect reporting.

== 1. Core Principles

A test specification is an executable contract.
Both human testers and automation agents must be able to run it without guessing.

Follow these 4 rules when writing a spec:
1. *Zero Hallucination:* Take requirements directly from workspace tickets. Never invent criteria.
2. *One TC per AC:* Map each acceptance criterion to exactly 1 test case. Add negative cases from business rules.
3. *Fresh Data Guarantee:* Provide a data recipe for each test case. Tests must never fail because prerequisite data is missing.
4. *Token-Efficient Text:* Keep all documentation and test cases in clean text (Typst or Markdown). Do not render PDFs.

== 2. Input Requirements

Before writing a test specification, collect 3 inputs:
1. *Ticket Identifier:* Ticket name and issue key (example: US-633, Payment Status).
2. *Test Accounts:* Specific accounts covering Admin, Subject, and Control roles. Include distinct permissions (such as different outlets or brands) to prove authorization limits.
3. *Special Directives:* Explicit constraints from the team (such as scope locks, fresh data rules, or screenshot mandates).

== 3. Requirements Guard System (Quality Gate)

Do not generate test scenarios if requirements fail any of these 4 gates:
1. *Acceptance Criteria Gate:* Criteria must be concrete and testable. If requirements are vague, stop and ask for clarification.
2. *Account Persona Gate:* At least 2 or 3 distinct accounts must be provided (Admin, Subject, and Control). Testing authorization restrictions is impossible with only one account.
3. *Environment and Route Gate:* Target URL or route must be known. Never draft speculative selectors for unknown environments.
4. *Scope Lock Gate:* Dependent or unreleased features must be identified upfront and marked out of scope or blocked.

When a gate fails, pause generation immediately and present a clear notice of what is missing.

== 4. Pre-Check Test for Chat History and Implementation Plans

When users ask to create test scenarios based on prior chat history or an implementation plan:
1. *Extract Elements:* Scan the conversation for user stories, touched routes, database changes, and test accounts.
2. *Validate Completeness:* Apply the 4 checks from the Requirements Guard System to the extracted context.
3. *Present Pre-Check Summary:* Show the extracted scope, detected roles, routes, and potential blocked dependencies to the user.
4. *Confirm Before Authoring:* Ask the user to confirm the extracted baseline before generating the full test specification.

== 5. The 7-Step Spec Creation Pipeline

Follow these 7 steps in order:

=== Step 1: Fetch Real AC from Workspace
Read the exact ticket description and functional requirements from the workspace or task API.
Do not rely on memory or verbal summaries. Copy the acceptance criteria word for word.

=== Step 2: Read Project Knowledge
Check project documentation for 3 items:
1. Feature flags and toggle states.
2. System rules and constraints.
3. Cross-ticket dependencies (example: Screen B depends on Ticket X releasing first).

=== Step 3: Check Live UI Surfaces
Open the application in an inspection browser. Check the real page before writing steps:
- Confirm exact page URLs and route paths.
- Read exact button labels, tab titles, and dropdown option names.
- Identify the verification area where outcomes appear.

=== Step 4: Map AC to Test Cases
Create a 1-to-1 mapping from each acceptance criterion to a test case.
Then derive negative test cases from business rules:
- What happens if an unauthorized role opens the page?
- What happens if inputs are empty or invalid?
- What happens when a user attempts actions outside their assigned outlet or brand?
Lock the test scope strictly to the ticket AC. Put everything else in an out-of-scope list.

=== Step 5: Build Preconditions and Data Recipes
Write clear setup steps (P-1, P-2, etc.) for each test case.
Always use fresh records (new course, new claim, new transaction) for each test run.
This guarantees that runs do not fail simply because a previous run consumed the data.

=== Step 6: Write Actionable Steps and Expected Results
Write ordered, concrete actions for each step:
- State the exact element to click, type into, or select.
- State the exact expected feedback (banner text, badge color, table row, URL shift).
- Add screenshot markers at every validation point.
- Write explicit PASS and FAIL criteria at the end of each test case.

=== Step 7: Generate High-Density Text Spec
Save the completed specification in Typst (`.typ`) or Markdown (`.md`) format.
Do not compile or render PDF files. Keeping the file as text saves tokens and avoids build friction.

== 6. Mandatory Screenshot Rules

Automation agents and human testers must capture screenshots at every marked point.
Follow these rules:
- *Timing:* Take the screenshot immediately after the expected outcome renders on screen, never before the action finishes.
- *Visible Area:* Capture the complete verification area (such as the user panel, dropdown list, audit table, or validation alert).
- *File Naming:* Use the format `TC<n>-step<n.n>-<short-description>.png`. Example: `TC1-step1.2-role-granted.png`.
- *Negative Validation:* Always screenshot empty states, disabled buttons, hidden tabs, and error alerts. These provide proof that restrictions work.
- *Redaction:* Never include passwords or private tokens in screenshots, filenames, or logs.

== 7. Execution Runner Choices

Teams can choose any of 3 execution runners based on environment and preference:

=== Choice 1: Isolated Playwright Worker
- Runs a standalone Chromium browser instance.
- Operates in a separate process from user workspace browsers.
- Ideal for continuous integration and clean regression test runs.

=== Choice 2: Chrome DevTools Protocol (CDP) with Playwright
- Connects Playwright to an already open browser session via CDP (example: `http://localhost:9222`).
- Reuses active authentication cookies and saved session state without re-logging in each run.
- Allows direct inspection of accessibility trees, console logs, and network traffic.
- Ideal for local test runs and interactive debugging.

=== Choice 3: Manual Human QA Tester
- A human tester follows the numbered steps directly.
- The tester records results in the checklist table and saves screenshot evidence manually.
- A human ignores the model split below. Agent runners do not.

=== Model split for agent runners
Follow the host profile Model Cost Split in `.ai/AGENT.md`.
Do not name a model, role, or vendor. Do not edit host config to create a cheaper slot.
Spec drafting stays on the session model. The split starts only when steps are executed.

- *Light slot:* A cheaper or faster worker the host already exposes. If none exists, there is no light slot.
- *Strong slot:* The session model, unless the host documents a separate stronger writer.
- *Click lane:* A loop of more than one step (snapshot, click, type, fill, navigate, then observe) goes to the light slot when one exists. One worker per test case. Return an observation log only. No status labels, defect prose, spec edits, or ticket comments. The parent spawns the worker. The worker spawns nothing. No cheaper worker means the parent runs the clicks. Do not spawn a same-model clone. A single click stays on the parent.
- *Shared browser:* CDP, or any runner on one tab, runs one test case at a time. Parallel clicks on the same tab race. Isolated Playwright workers may run in parallel only when each has its own browser.
- *Analysis lane:* After the log and screenshots exist, the strong slot writes status, expected vs actual, and defect notes. The light worker may gather evidence. It does not write the result. The writer does not click.

Put the same rules in every generated spec under *Execution routing*, so a later runner follows them without re-deriving the split.

== 8. Evaluation Discipline and Status Meanings

Evaluate functionality and behavior rather than cosmetic label wording.
A button label showing a translated word is not a failure if the action works correctly.

Use 5 clear status labels:
- *PASS:* The behavior matches all expected criteria and evidence is captured.
- *FAIL:* The behavior violates acceptance criteria, shows unexpected errors, or breaks data.
- *BLOCKED:* The step cannot run because a prerequisite dependency or unreleased screen is absent. Mark as BLOCKED, not FAIL.
- *PARTIAL:* Some non-critical criteria passed, but minor secondary behaviors were incomplete.
- *SKIPPED:* Intentionally bypassed per special instructions or user directive.

== 9. Feedback and Defect Escalation Loop

When a test run finishes, evaluate the output:
1. *Did the run pass completely?*
   - Mark the specification as passed.
   - Proceed to the next ticket.
2. *Is there a test data or spec gap?*
   - Example: Test failed because the account password changed or test data expired.
   - Return to Steps 4 through 6. Fix the precondition or steps. Run again.
3. *Is there an actual product defect?*
   - Verify the issue on the live UI manually to confirm reproducibility.
   - Post reproduction steps, expected vs actual outcome, and screenshot evidence to the ticket.
   - Update ticket status and tag the assigned developer or reviewer.

== 10. Case Study: Learning Role Permissions (US-633)

This real case study illustrates how to apply the pipeline:
- *Goal:* Test Field Trainer (FT) and Learning Agent (LA) roles in the learning module.
- *Additive Roles (AC-1):* Verified that assigning LA to a user who already has FT preserves both roles without overwriting.
- *Scope Isolation (AC-2 vs AC-3):* FT can pick courses across all active catalogs and select participants across all outlets. LA can only pick unlocked courses and select participants from their own outlet.
- *Dependency Management:* The batch creation screen (LRN-E10) was not yet deployed. Test steps requiring this screen were marked BLOCKED rather than FAIL. Role assignment and audit logs were still tested and passed.
- *Audit Log Verification (AC-4):* Verified that single grant, single revoke, and bulk grant actions all produce timestamped audit log entries with the actor name.
