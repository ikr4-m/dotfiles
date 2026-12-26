# GitLab MR Review Playbook (`glab`)

Prerequisites: `glab auth status` must succeed. In `glab api`, `:fullpath` automatically expands to the URL-encoded current project path (or pass URL-encoded `group%2Fsubgroup%2Fproject` explicitly).

## 1. Inspect MR, Freshness, Diff Refs, and Existing Drafts

```bash
glab api projects/:fullpath/merge_requests/<iid> \
  --jq '{iid, title, state, draft, target_branch, source_branch, has_conflicts, diverged_commits_count, diff_refs, web_url}'
glab api projects/:fullpath/merge_requests/<iid>/draft_notes \
  --jq 'map({id, note, position})'
glab mr diff <iid> > /tmp/mr_<iid>.diff
```

Record `diff_refs.base_sha`, `diff_refs.start_sha`, and `diff_refs.head_sha` from the live MR metadata. Every inline draft note requires these exact SHAs.

If `GET .../draft_notes` returns HTTP 404 (older self-hosted GitLab without Draft Notes API), stop and inform the user instead of posting live `/discussions`.

## 2. Create Draft Summary and Per-Inline Draft Notes

GitLab stores draft reviews as individual draft notes via `POST projects/:fullpath/merge_requests/<iid>/draft_notes`. Each call adds one unpublished draft visible only to the reviewer in the MR UI.

### Top-level summary draft note (no `position`)

```json
{
  "note": "Review on `<short-head-sha>`. Concise top-level summary."
}
```

### Single-line inline draft note

```json
{
  "note": "Concrete finding and fix.",
  "position": {
    "position_type": "text",
    "base_sha": "<diff_refs.base_sha>",
    "start_sha": "<diff_refs.start_sha>",
    "head_sha": "<diff_refs.head_sha>",
    "old_path": "path/to/File.ts",
    "new_path": "path/to/File.ts",
    "new_line": 42
  }
}
```

Line fields inside `position`:
- Added line: set `"new_line": <R>` only.
- Removed line: set `"old_line": <L>` only.
- Unchanged context line inside a hunk: set both `"old_line": <L>` and `"new_line": <R>`.
- Renamed file: set `old_path` to the previous path and `new_path` to the current path.

### Multi-line inline draft note (`line_range`)

Add `line_range` inside `position` when highlighting multiple lines in the same hunk. Compute `line_code` as `<sha1_hex(new_path)>_<old_line_or_0>_<new_line_or_0>` (for an added line at new line 42, use `<sha1>_0_42` with `"type": "new"`):

```json
{
  "note": "Multi-line finding spanning lines 38 to 42.",
  "position": {
    "position_type": "text",
    "base_sha": "<diff_refs.base_sha>",
    "start_sha": "<diff_refs.start_sha>",
    "head_sha": "<diff_refs.head_sha>",
    "old_path": "path/to/File.ts",
    "new_path": "path/to/File.ts",
    "new_line": 42,
    "line_range": {
      "start": {
        "line_code": "<sha1_hex_of_new_path>_0_38",
        "type": "new",
        "new_line": 38
      },
      "end": {
        "line_code": "<sha1_hex_of_new_path>_0_42",
        "type": "new",
        "new_line": 42
      }
    }
  }
}
```

If a self-hosted GitLab version rejects `line_range` with HTTP 400/422, retry that note anchored to its primary single line (`new_line` or `old_line`) and mention the range in the comment text.

Post each draft note and verify count:

```bash
glab api projects/:fullpath/merge_requests/<iid>/draft_notes \
  --method POST \
  -H "Content-Type: application/json" \
  --input /path/to/draft_note_1.json \
  --jq '{id, position}'

glab api projects/:fullpath/merge_requests/<iid>/draft_notes --jq 'length'
```

## 3. Release (Publish) All Draft Notes

Publishing via `bulk_publish` releases every pending draft note belonging to the current user while preserving all edits and deletions made in the GitLab UI:

```bash
glab api projects/:fullpath/merge_requests/<iid>/draft_notes/bulk_publish --method POST
```

Optional verdict actions after `bulk_publish`:
- **Approve**:
  ```bash
  glab api projects/:fullpath/merge_requests/<iid>/approve \
    --method POST \
    -f sha="<diff_refs.head_sha>" \
    --jq '{approved, approved_by: [.approved_by[].user.username]}'
  ```
- **Request changes**: GitLab supports reviewer `REQUESTED_CHANGES` state on GitLab 17+ via GraphQL (`mergeRequestReviewerRereview` / `mergeRequestSetReviewers` or REST review state where enabled). If the instance does not expose formal request-changes over API, publish the draft notes via `bulk_publish` with a clear top-level request-changes summary and inform the user so they can click Request Changes in the UI if needed.
