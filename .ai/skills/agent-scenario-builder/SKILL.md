---
name: agent-scenario-builder
description: Generates manual QA test cases and regression suites for human testers and automation agents from tickets, PR diffs, or visual snapshots. Implements the Zero-to-Hero testing pipeline with Playwright worker, CDP protocol, and manual QA runner options. When an agent runs a spec, a multi-step click loop uses the host light slot when one exists, and only the written analysis stays on the strong slot.
---

# Agent Scenario Builder

Use this skill to convert tickets, pull requests, and visual snapshots into structured QA test specifications.
This skill applies the Zero-to-Hero testing pipeline proven on production applications.

## Reference Knowledge and Templates

Read the following reference files for deep explanations and schemas:
- Extended methodology guide: [references/zero-to-hero-spec-guide.typ](file:///home/ikr4m/dotfiles/.ai/skills/agent-scenario-builder/references/zero-to-hero-spec-guide.typ)
- Structured Typst spec template: [resources/spec-template.typ](file:///home/ikr4m/dotfiles/.ai/skills/agent-scenario-builder/resources/spec-template.typ)
- Prompt examples: [examples/](file:///home/ikr4m/dotfiles/.ai/skills/agent-scenario-builder/examples/)
- Original reference documents: [src/](file:///home/ikr4m/dotfiles/.ai/skills/agent-scenario-builder/src/)

> [!IMPORTANT]
> Keep all generated specifications in text format (Markdown or Typst format).
> Do not compile or render PDF files. Keeping specs as text saves tokens and avoids build friction.

---

## 1. Initial Scoping and Inputs

Always collect 4 key inputs from the user or workspace before drafting:

1. **Ticket Identifier and Details**:
   - Ticket name and ID (example: US-633, Payment Status).
   - Acceptance criteria and functional requirements.
2. **Test Accounts**:
   - Dedicated accounts covering Admin, Subject under test, and Control roles.
   - Distinct permissions (such as different outlets, brands, or roles) to verify access boundaries.
3. **Execution Runner Choice (Free User Choice)**:
   - **Isolated Playwright Worker**: Dedicated Chromium browser instance running in an isolated process.
   - **CDP Protocol with Playwright**: Attaches Playwright to an already running browser on port 9222. Reuses active session cookies and allows accessibility tree inspection.
   - **Manual Human QA**: Human tester following step-by-step instructions with verification checklists.
   - When the runner is an agent, follow [Execution Model Split](#9-execution-model-split). That section applies the host profile Model Cost Split. It does not name a model.
4. **Special Directives**:
   - Scope locks, fresh data recipes, and screenshot requirements.

---

## 2. Requirements Guard System (Quality Gate)

Do not generate test scenarios if input requirements are incomplete, ambiguous, or unverifiable. Run these 4 checks first:

1. **Acceptance Criteria Gate**:
   - Are the acceptance criteria testable and explicit?
   - If the request only gives vague goals (such as "make UI better" or "test the feature"), halt and ask for explicit criteria.
2. **Account Persona Gate**:
   - Are there distinct accounts for Admin, Subject, and Control roles?
   - If only a single account is provided, halt and ask for a Control account. Negative authorization tests cannot run without a baseline account.
3. **Environment and Route Gate**:
   - Is there a clear target URL, route, or local port?
   - If unknown, prompt the user for the platform address before drafting URL-dependent steps.
4. **Scope Lock Gate**:
   - Are out-of-scope items identified?
   - Explicitly list dependent or unreleased features as out of scope to avoid testing unbuilt code.

If any gate fails, stop immediately. Output an alert explaining what is missing:
> [!WARNING]
> Requirements incomplete: [list missing items]. Please provide these details before generating the spec.

---

## 3. Pre-Check Test for Chat History and Implementation Plans

When a user asks to generate test scenarios from conversation history, git diffs, or an implementation plan (without providing a raw ticket):

1. **Extract Context Elements**:
   - Locate the most recent `implementation_plan.md`, PR diff, or design discussion in the conversation.
   - Extract the core user stories, touched endpoints, user roles, and database or state changes.
2. **Run Pre-Check Validation**:
   - Check if the extracted data meets the Requirements Guard System.
   - Map extracted features into tentative Acceptance Criteria.
   - Identify which user roles or accounts are needed for positive and negative tests.
3. **Present the Pre-Check Baseline**:
   - Before writing the test spec, print a brief summary of what was extracted from the conversation:
     - Extracted Scope and ACs
     - Detected Roles and Personas
     - Detected Routes and Endpoints
     - Potential Blocked Dependencies
   - Ask the user to confirm:
     "I extracted the following test baseline from the implementation plan. Should I proceed with this scope, or do you want to adjust any acceptance criteria or test accounts?"
4. **Proceed or Refine**:
   - Once confirmed, continue to the 7-Step Spec Creation Pipeline.
   - If the user modifies anything, update the baseline first.

---

## 4. The 7-Step Spec Creation Pipeline

Follow these 7 steps in sequence to build the test spec:

### Step 1: Fetch Real Acceptance Criteria from Workspace
Read the exact ticket description and functional requirements directly from the workspace or task API.
Do not guess or assume. Copy the acceptance criteria word for word.

### Step 2: Read Project Knowledge
Check project documentation for 3 items:
1. Feature flags and configuration settings.
2. Business rules and validation logic.
3. Cross-ticket dependencies (example: dependent on another ticket release).

### Step 3: Check Live UI Surfaces
Inspect the live application in a browser window before writing steps:
- Confirm route URLs.
- Read exact button labels, tab titles, and field names.
- Verify the exact screen area where results appear.

### Step 4: Map AC to Test Cases (1:1 + Negative Cases)
Map each acceptance criterion to exactly 1 test case.
Add negative test cases based on business boundaries:
- Unauthorized user access.
- Missing or invalid field inputs.
- Actions attempted outside a user's assigned outlet or brand.
Lock the scope strictly to the ticket requirements. List unrelated items as out of scope.

### Step 5: Build Preconditions and Fresh Data Recipes
Write clear setup steps (P-1, P-2, etc.) for each test case.
Always require fresh records (new course, new claim, new batch) for each test run.
Fresh data prevents false failures caused by dirty or missing data.

### Step 6: Write Actionable Steps and Expected Results
Write concrete physical actions:
- State the exact element to click, field to fill, or dropdown to pick.
- State the exact expected outcome (banner alert, table row change, modal dialog).
- Add screenshot markers at every critical verification point.
- Define clear PASS and FAIL criteria at the end of each test case.

### Step 7: Output High-Density Text Spec
Save the test specification in Markdown (`.md`) or Typst (`.typ`) format.
Do not render or compile PDF files.

---

## 5. Mandatory Screenshot Protocol

Capture screenshot evidence at every marked step. Follow these 5 rules:

1. **Timing**: Take the screenshot immediately after the expected outcome appears on screen, never before.
2. **Area**: Capture the full area that proves the result (role panel, dropdown items, audit row, or error alert).
3. **File Naming Format**: Use `TC<n>-step<n.n>-<short-description>.png` (example: `TC1-step1.2-role-granted.png`).
4. **Negative and Validation Proof**: Always take screenshots for empty states, missing tabs, disabled buttons, and blocked actions. These prove that restrictions work.
5. **Security and Redaction**: Never write passwords, private keys, or session tokens in screenshots, filenames, or logs.

---

## 6. Status Evaluation Meanings

Evaluate functionality and behavior rather than cosmetic wording.
Use these 5 standard status labels:

- **PASS**: The system behavior satisfies all acceptance criteria and evidence is captured.
- **FAIL**: The system behavior breaks acceptance criteria or displays an unexpected bug.
- **BLOCKED**: The step cannot run because a dependency, endpoint, or screen is not yet built. Mark as BLOCKED, not FAIL.
- **PARTIAL**: Primary criteria passed, but minor secondary items were incomplete.
- **SKIPPED**: Intentionally bypassed per special instructions.

---

## 7. Feedback and Defect Triage Loop

After a test run completes, evaluate the outcome:

1. **All Steps Pass**:
   - Mark the spec as passed.
   - Advance to the next ticket.
2. **Spec or Data Gap**:
   - Example: Test failed because passwords expired or test records were missing.
   - Return to Steps 4 through 6. Update preconditions or steps, then run again.
3. **Product Defect**:
   - Re-verify the defect on the live UI to confirm it reproduces.
   - Post reproduction steps, expected vs actual outcome, and screenshot evidence to the ticket.
   - Update ticket status and tag the reviewer.

---

## 8. Standard Spec Document Schema

Format every generated test specification with the following sections:

### Header Metadata
- Module name, ticket number, platform URL, revision number, date, and target audience.

### Goals and Dependencies
- Ticket objectives.
- Dependency notice (note any screens that may trigger a BLOCKED status).

### Mandatory Screenshot Rules
- Reminder of timing, visible area, and file naming conventions.

### Accounts Table

| Role in Test | Name | Login / Account | Function and Permissions |
|---|---|---|---|
| Admin | User A | admin@test.com | Manage roles, inspect audit logs |
| Subject | User B | subject@test.com | User receiving permissions |
| Control | User C | control@test.com | Baseline user with no extra roles |

### Preconditions Table

| Step | Setup Action | Expected Readiness State |
|---|---|---|
| P-1 | Log in to Admin account | User management screen loads |
| P-2 | Verify fresh test records exist | Prerequisite records ready for test |

### Test Case Block

#### Test Case 1: [Feature or AC Title]
- **Target AC**: AC-1
- **Accounts**: Admin, Subject
- **Dependencies**: None

| Step | User Action | Expected Result and Screenshot |
|---|---|---|
| 1.1 | Open User Management and select Subject user | User details drawer opens |
| 1.2 | Assign role and click Save | Success banner appears, role badge shows. `TC1-step1.2-role-assigned.png` |

- **PASS criteria**: Role badge appears and persists after page refresh.
- **FAIL criteria**: Role assignment errors out, or badge fails to display.

### Execution Checklist

| TC ID | AC Ref | Title | Status (PASS/FAIL/BLOCKED) | Notes |
|---|---|---|---|---|
| TC-1 | AC-1 | Role assignment | Pending | Fresh account used |

### Execution Routing
Include this block in every generated spec so a later runner follows the split without re-deriving it:

- Follow the host profile Model Cost Split (`.ai/AGENT.md`). Do not name a model, role, or vendor.
- A click loop of more than one step uses the light slot when the host already has a cheaper worker. The worker returns what the screen showed. It does not assign a status or write defect prose.
- No cheaper worker means the parent runs the clicks. Do not spawn a same-model clone.
- A single click stays on the parent.
- Status, expected vs actual, and defect prose stay on the strong slot. The strong slot does not click.
- One shared browser: one test case at a time.

A manual QA spec still includes the block, and notes that a human ignores the model split.

### Teardown
- Instructions to reset roles, clean up test records, and log out sessions.

---

## 9. Execution Model Split

When an agent runs a spec, apply the host profile Model Cost Split in `.ai/AGENT.md`.
Do not invent a model id, role alias, or vendor name.
Do not edit host config to create a cheaper slot.
Manual human QA ignores this split.
Spec drafting stays on the session model. This split starts only when steps are executed.

Two slots, and only if the host already has them:
- The light slot is a cheaper or faster worker the host already exposes.
- The strong slot is the session model, unless the host documents a separate stronger writer.

### Click lane (light slot)

A click loop is more than one step of snapshot, click, type, fill, navigate, then observe.
Send that loop to the light slot when one exists.
One worker per test case.
The parent spawns it. The worker does not spawn another worker.

The worker only performs physical steps:
- Snapshot, click, type, select, navigate, screenshot, console, and network.
- CDP: run `cdp_agent.py` from the `agent-browser-cdp` skill. Put the script path and the exact steps in the task. The child has no chat history.
- Isolated Playwright: the worker's own browser. Do not attach to port 9222.

Return an observation log only.
Forbidden in this lane: status labels, defect prose, spec edits, and ticket comments.

```text
TC-1 step 1.2
action: clicked Save
saw: success banner "Role saved", badge "Learning Agent"
screenshot: TC1-step1.2-role-assigned.png
console: none
blocker: none
```

If the host has no cheaper worker, the parent runs the clicks.
Do not spawn another agent on the same model.
A single click stays on the parent. That is not a delegation.

One shared browser (CDP, or any runner on one tab) runs click workers one test case at a time.
Parallel clicks on the same tab race.
Isolated Playwright workers may run in parallel only when each has its own browser.

### Analysis lane (strong slot)

Write the analysis only after the observation log and screenshots exist:
- Status labels from section 6.
- Expected vs actual.
- Defect reproduction notes.
- Checklist updates.

The strong slot writes that text.
The light worker may gather the evidence. It does not produce the written result.
The strong slot does not click, type, navigate, or take screenshots.
It reads the log and the screenshot files.
