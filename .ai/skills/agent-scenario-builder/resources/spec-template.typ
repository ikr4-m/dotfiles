// Reusable Typst template for QA test specifications.
// Use this template to write structured, token-efficient test specs.
// Do not render or compile to PDF. Keep as text to save tokens.

#let test-spec-header(
  title: "",
  module: "",
  ticket: "",
  platform: "",
  rev: "1",
  date: "",
  audience: "Agent automation and QA testers",
) = [
  #block(stroke: 1pt + rgb("#e2e8f0"), inset: 12pt, radius: 4pt, fill: rgb("#f8fafc"))[
    #text(16pt, weight: "bold")[#title] \
    #v(4pt)
    *Module:* #module | *Ticket:* #ticket | *Platform:* #platform \
    *Revision:* #rev | *Date:* #date | *Audience:* #audience
  ]
]

#let alert-box(title: "Notice", content, kind: "info") = {
  let bg = rgb("#eff6ff")
  let stroke-color = rgb("#3b82f6")
  if kind == "warning" {
    bg = rgb("#fffbeb")
    stroke-color = rgb("#f59e0b")
  } else if kind == "danger" {
    bg = rgb("#fef2f2")
    stroke-color = rgb("#ef4444")
  } else if kind == "success" {
    bg = rgb("#f0fdf4")
    stroke-color = rgb("#22c55e")
  }

  block(
    fill: bg,
    stroke: 1pt + stroke-color,
    inset: 10pt,
    radius: 4pt,
    width: 100%,
    [
      #text(weight: "bold", fill: stroke-color)[#title] \
      #v(2pt)
      #content
    ]
  )
}

#let execution-routing() = [
  #alert-box(title: "Execution Routing", kind: "info")[
    Agent runners follow the host profile Model Cost Split. Do not name a model. A human tester ignores this split.
    - A click loop of more than one step uses the light slot when the host already has a cheaper worker. The worker returns what the screen showed. No status labels.
    - No cheaper worker means the parent runs the clicks. Do not spawn a same-model clone. A single click stays on the parent.
    - Status, expected vs actual, and defect prose stay on the strong slot. The strong slot does not click.
    - One shared browser: one test case at a time.
  ]
]

#let screenshot-rule() = [
  #alert-box(title: "Mandatory Screenshot Rules for Automation Agents and Testers", kind: "warning")[
    Take screenshots at every step with the camera marker.
    - Timing: Take the screenshot right after the expected result appears on screen (never before).
    - Area: Capture the full surface proving the result (role chip, dropdown options, audit row, error message).
    - File naming format: `TC<n>-step<n.n>-<short-description>.png` (example: `TC1-step1.2-role-added.png`).
    - Negative and validation steps: Always take screenshots for empty states, missing tabs, disabled buttons, and blocked actions. These prove negative requirements.
    - Credentials: Never include passwords or tokens in screenshots, filenames, or logs.
  ]
]

#let account-table(rows) = [
  #text(12pt, weight: "bold")[1. Accounts Used in Test]
  #v(4pt)
  #table(
    columns: (1.5fr, 1.8fr, 2.5fr, 2.2fr),
    fill: (x, y) => if y == 0 { rgb("#f1f5f9") } else { none },
    stroke: 0.5pt + rgb("#cbd5e1"),
    [*Role in Test*], [*Name*], [*Login / Credentials*], [*Test Purpose*],
    ..rows
  )
]

#let precondition-table(rows) = [
  #text(12pt, weight: "bold")[2. Preconditions and Fresh Data Setup]
  #v(4pt)
  #table(
    columns: (0.8fr, 3.5fr, 3.5fr),
    fill: (x, y) => if y == 0 { rgb("#f1f5f9") } else { none },
    stroke: 0.5pt + rgb("#cbd5e1"),
    [*Step*], [*Action / Setup*], [*Expected Readiness State*],
    ..rows
  )
]

#let test-case(
  id: "",
  title: "",
  target-ac: "",
  accounts: "",
  dependencies: "None",
  steps: (),
  pass-rule: "",
  fail-rule: "",
) = [
  #block(stroke: 0.5pt + rgb("#94a3b8"), inset: 10pt, radius: 4pt)[
    #text(13pt, weight: "bold")[#id: #title] \
    *Target AC:* #target-ac | *Account:* #accounts | *Dependency:* #dependencies \
    #v(6pt)
    #table(
      columns: (0.8fr, 3.2fr, 4fr),
      fill: (x, y) => if y == 0 { rgb("#f8fafc") } else { none },
      stroke: 0.5pt + rgb("#e2e8f0"),
      [*Step*], [*User Action*], [*Expected Result and Screenshot*],
      ..steps
    )
    #v(4pt)
    #block(fill: rgb("#f8fafc"), inset: 6pt, radius: 3pt)[
      *PASS criteria:* #pass-rule \
      *FAIL criteria:* #fail-rule
    ]
  ]
]

#let checklist-table(rows) = [
  #text(12pt, weight: "bold")[3. Execution Checklist]
  #v(4pt)
  #table(
    columns: (1fr, 1.2fr, 2.8fr, 1.5fr, 1.5fr),
    fill: (x, y) => if y == 0 { rgb("#f1f5f9") } else { none },
    stroke: 0.5pt + rgb("#cbd5e1"),
    [*TC ID*], [*AC Ref*], [*Title*], [*Status (PASS/FAIL/BLOCKED)*], [*Notes*],
    ..rows
  )
]
