---
name: agent-review-pr
description: >
  Platform-agnostic Pull Request and Merge Request code review workflow with
  per-inline comments and safe draft-before-release gates. First-class support
  for GitHub (`gh`) and GitLab (`glab`), with fallback for other Git hosts.
  Trigger when the user asks to review or challenge a PR/MR, post inline review
  comments, create a draft PR/MR review, or release/submit a pending review.
---

# PR / MR Code Review Workflow

Run reviews in three explicit gates: **Analyze (read-only)** -> **Draft on platform (inline)** -> **Release (submit)**. Never jump across gates without explicit user instruction.

## Hard Guardrails

1. **Read-only during analysis**: Never edit source files, run formatters/builds, or mutate git state (`git checkout`, `git fetch`, `git commit`) while reviewing.
2. **Draft before release**: Always create pending/draft inline comments on the platform first so the human reviewer can inspect and edit them in the UI. Only publish/submit after explicit user confirmation (e.g., "rilis", "submit", "approve", "request changes").
3. **Never post against stale state**: Right before creating a draft, re-fetch the live `HEAD` commit SHA, staleness status, and raw diff. Drop resolved findings and recompute line numbers if the author pushed or rebased.
4. **No fallback auto-publish**: If a platform or instance does not support draft reviews, stop and ask the user instead of silently publishing live comments.

## Platform Detection

Detect the host from `git remote get-url origin` (or the PR/MR URL provided by the user), then load the matching platform playbook before calling any remote API:

| Host / Signal | Playbook |
| --- | --- |
| GitHub (`github.com` or GitHub Enterprise, `gh` CLI) | Read [`references/github.md`](references/github.md) |
| GitLab (`gitlab.com` or self-hosted GitLab, `glab` CLI) | Read [`references/gitlab.md`](references/gitlab.md) |
| Other hosts (Bitbucket, Azure DevOps, Forgejo/Gitea, or offline diff) | Run Stage 1 locally, output file and line-anchored comments in chat for manual copy, and ask before calling any custom API |

---

## Stage 1: Analyze (Read-Only)

**Goal**: Produce a sharp, verified review in chat before touching the remote platform.

1. **Fetch PR/MR metadata and raw diff** using the platform playbook (base branch, head SHA, behind/diverged count, conflict status, existing reviews/threads, and PR/MR description).
2. **Check base-branch freshness and conflicts**: Note immediately if the branch is behind target or conflicting.
3. **Scope the investigation**:
   - Focus findings strictly on the PR/MR diff.
   - Read direct callers, callees, schemas, templates, or repo docs (such as `AGENTS.md` or domain docs named by the user) only when needed to verify whether a diff hunk introduces a real bug, contract mismatch, or compliance violation.
4. **Audit along these axes**:
   - **Correctness and edge cases**: nulls, empty collections, timezone/casing mismatches, concurrency/unique-index races, silent fallbacks, missing guards.
   - **Compliance and safety**: project invariants (auth/RBAC, privacy/encryption rules, transaction/audit rules, migrations).
   - **Performance and blast radius**: N+1 queries, repeated heavy API calls, shared component regressions.
   - **Dead code and scope (YAGNI)**: unused imports/helpers introduced by the diff, duplicate constants, unrelated refactors bundled into the PR.
5. **Present findings in chat and stop**:
   - Start with a 1-line verdict: `LGTM`, `Minor Issues`, or `Needs Changes`.
   - Group concise bullets by category with exact file and line references.
   - Wait for the user to confirm before moving to Stage 2.

**Completion criterion**: Every finding is verified against the current diff and direct code, and zero remote mutations have occurred.

---

## Stage 2: Draft Inline Review on Platform

Run only when the user asks to start the review or create a draft.

1. **Re-verify live state**:
   - Fetch current `HEAD` SHA, mergeable/conflict status, existing pending drafts (avoid duplicates), and fresh unified diff.
   - If `HEAD` changed since Stage 1, drop any findings already fixed by the author.
2. **Map exact hunk line numbers programmatically**:
   - Inline review APIs reject comments whose `line` or `start_line` falls outside a diff hunk (HTTP 422).
   - Parse the fresh diff into exact `RIGHT` (added/context) and `LEFT` (deleted) line numbers per hunk before building the payload:

   ```bash
   python3 -c '
   import re, sys
   diff = open(sys.argv[1]).read()
   cur, lnum, rnum, hunk = None, 0, 0, 0
   for raw in diff.splitlines():
       if raw.startswith("diff --git "):
           m = re.match(r"diff --git a/(.+?) b/(.+)", raw)
           cur, hunk = (m.group(2) if m else None), 0
       elif raw.startswith("@@ "):
           hunk += 1
           m = re.search(r"-(\d+)(?:,\d+)? \+(\d+)(?:,\d+)?", raw)
           lnum, rnum = int(m.group(1)), int(m.group(2))
           print(f"{cur} | H{hunk} | {raw}")
       elif cur and raw.startswith("+") and not raw.startswith("+++"):
           print(f"  H{hunk} R{rnum} + {raw[1:]}")
           rnum += 1
       elif cur and raw.startswith("-") and not raw.startswith("---"):
           print(f"  H{hunk} L{lnum} - {raw[1:]}")
           lnum += 1
       elif cur and raw.startswith(" "):
           print(f"  H{hunk} L{lnum}/R{rnum}   {raw[1:]}")
           lnum += 1
           rnum += 1
   ' /path/to/pr.diff
   ```

   - For multi-line comments, confirm `start_line` and `line` share the same hunk ID (`H<k>`).
   - Prefer `RIGHT` side (`new_line`) for added/modified lines, and `LEFT` side (`old_line`) only for removed lines.
3. **Write concise, human comments (no yapping)**:
   - Match the language of the PR/MR (default to concise English if the PR body and code comments are English, or match the user's requested language).
   - **Per-inline comment**: 1 to 3 short sentences. State the concrete bug or risk, its impact, and the fix. Skip restating code, filler intros, and style nitpicks.
   - **Top-level review summary**: Short overview with the reviewed short SHA and cross-cutting points (e.g., scope bloat, architecture notes) once, without repeating every inline comment.
4. **Create the draft review** following the loaded platform playbook (`references/github.md` or `references/gitlab.md`).
5. **Verify and report**:
   - Confirm the platform reports draft/pending status and matches the expected inline comment count.
   - Return the draft URL, review/draft IDs, reviewed SHA, and a compact list of anchored locations. Stop and wait for release approval.

**Completion criterion**: Draft exists on the platform in unpublished/pending state with every inline comment attached to a verified diff hunk line.

---

## Stage 3: Release / Submit Review

Run only when the user explicitly instructs to release/submit and specifies (or confirms) the verdict.

1. **Preserve manual UI edits**: Before submitting, inspect the live draft on the platform so any wording edits or deleted comments made by the user in the browser stay intact.
2. **Submit via the platform playbook**:
   - Map user intent to platform verdict (`REQUEST_CHANGES`, `COMMENT`, `APPROVE`).
   - On platforms that reject self-approval or self-request-changes, fall back to `COMMENT` and tell the user.
3. **Confirm submission**: Report the final state, timestamp, and permalink URL.

**Completion criterion**: Platform confirms the review or draft notes are published with the requested verdict.
