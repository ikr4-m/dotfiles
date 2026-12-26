# GitHub PR Review Playbook (`gh`)

Prerequisites: `gh auth status` must succeed. Resolve `<owner>/<repo>` from `gh repo view --json nameWithOwner --jq .nameWithOwner`.

## 1. Inspect PR, Freshness, and Existing Drafts

```bash
gh pr view <n> --json number,title,state,isDraft,mergeable,baseRefName,headRefName,headRefOid,body,commits,reviews,url
gh api repos/<owner>/<repo>/compare/<base>...<head> --jq '{status, ahead_by, behind_by}'
gh api repos/<owner>/<repo>/pulls/<n>/reviews --jq 'map({id, state, user: .user.login, commit_id})'
gh pr diff <n> > /tmp/pr_<n>.diff
```

Check if the current user (`gh api user --jq .login`) already has a `PENDING` review on PR `<n>`. GitHub allows only one `PENDING` review per user per PR. If one exists, either delete it (`DELETE .../pulls/<n>/reviews/<id>`) only with user approval, or add comments to it rather than creating a second one.

## 2. Create a PENDING (Draft) Inline Review

Write a JSON payload and **omit the `event` field**. Omitting `event` creates a `PENDING` draft review visible only to the reviewer in the GitHub UI.

```json
{
  "commit_id": "<full-headRefOid>",
  "body": "Review on `<short-sha>`. Concise top-level summary.",
  "comments": [
    {
      "path": "path/to/File.cs",
      "line": 42,
      "side": "RIGHT",
      "body": "Single-line inline comment."
    },
    {
      "path": "path/to/Other.tsx",
      "start_line": 100,
      "start_side": "RIGHT",
      "line": 113,
      "side": "RIGHT",
      "body": "Multi-line inline comment spanning lines 100 to 113."
    }
  ]
}
```

Field rules:
- `side` / `start_side`: `"RIGHT"` for added or context lines in the new file, `"LEFT"` for removed lines in the old file.
- Multi-line ranges require `start_line < line` and both lines inside the same diff hunk. Otherwise GitHub returns HTTP 422.
- Never include `event` during Stage 2.

Submit the draft creation request and verify:

```bash
gh api repos/<owner>/<repo>/pulls/<n>/reviews \
  --method POST \
  --input /path/to/draft_review.json \
  --jq '{id, state, commit_id, html_url}'

gh api repos/<owner>/<repo>/pulls/<n>/reviews/<review_id>/comments --jq 'length'
```

Verify `state` is `"PENDING"` and comment count matches the payload.

## 3. Release (Submit) the Pending Draft

Always read back the live `body` first so any edits the user made in the GitHub UI are preserved:

```bash
BODY=$(gh api repos/<owner>/<repo>/pulls/<n>/reviews/<review_id> --jq '.body')
gh api repos/<owner>/<repo>/pulls/<n>/reviews/<review_id>/events \
  --method POST \
  -f event=<REQUEST_CHANGES|COMMENT|APPROVE> \
  -f body="$BODY" \
  --jq '{id, state, submitted_at, html_url}'
```

Notes:
- GitHub rejects `REQUEST_CHANGES` and `APPROVE` on your own PR. Use `COMMENT` there.
- For follow-up rounds on existing threads, reply in-thread with `POST repos/<owner>/<repo>/pulls/<n>/comments/<comment_id>/replies`.
