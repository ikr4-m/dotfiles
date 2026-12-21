---
name: takeover-my-tern
description: Reads or runs commands in a sibling terminal of the same Tern tab, and reads or drives a browser block the user opened in that session for testing. Never searches other sessions or windows, and never touches shells in other tabs. Trigger on "takeover my tern", "takeover-my-tern", a request to see or run something in the terminal beside this Tern chat, or to look at or test in the browser the user opened in this Tern session.
---

# Takeover My Tern

Use this when the user wants you to read or type into a terminal beside this chat, or to look at or test in a browser block they opened in this Tern session. The anchor is always `$TERN_PANE`.

Do not search other sessions or windows. A matching cwd, title, or URL somewhere else is not the target. This skill does not open a browser. A page opened for documentation is a different path, and that block is not the testing target unless the user points at it.

## Scope

* This skill only works inside a Tern pane. If `$TERN_PANE` is unset, stop and say so. Do not fall back to tmux, other windows, or `tern ls --window`.
* `tern ls --json` lists every session in the **current window**. That is an index, not a search. Find the session whose tabs contain `$TERN_PANE`. That session is the only one in scope. Discard every other session.
* Other tabs in that session are in scope only for blocks whose `browser` field is set. Do not capture, type into, or run commands in shells, file blocks, or boards in those tabs.
* Do not pass `--window`. The default window is the one holding `$TERN_PANE`.
* Remember the chosen block id for the rest of the task. Later reads and runs use that id, not a fresh search.
* Do not pick a browser from `tern browser '{"op":"blocks"}'`. That list is the whole window and includes browsers in other sessions, including ones that are not on screen.

## 1. Find the sibling in this tab

```bash
tern ls --json
```

From that JSON, for a terminal request or a side the user named ("beside", "to the right", "di sebelah"):

1. Locate the tab that contains `$TERN_PANE`.
2. Walk that tab's `splits` tree only. `axis: "Row"` is left/right (`a` left, `b` right). `axis: "Column"` is above/below (`a` above, `b` below). Walk from the leaf that is `$TERN_PANE` toward the root and take the sibling on the named side.
3. A sibling whose `program` is a shell (`zsh`, `bash`, `fish`, `sh`, or a path ending in one) is a terminal. A sibling with a `browser` field is a browser block. Skip file blocks, boards, and this chat pane.
4. One sibling, or one sibling on the named side: use it. Do not switch to a browser in another tab.
5. Several and the user did not say which: stop and ask, listing only those siblings (id, title, cwd, or browser URL). Do not guess.
6. None: say this tab has no sibling on that side. Do not go looking in another tab.

A shell in another tab is never the target.

## 2. Read a terminal

Visible screen, including a line that has not been submitted:

```bash
tern capture <block_id>
```

Recent history: add `--scrollback`. Do not poll `capture` in a loop to wait for a command.

`tern capture` does not work on a browser block. Do not retry it there.

## 3. Before typing in a terminal

```bash
tern process <block_id> --json
```

Safe to type only when `foreground.name` is `zsh`, `bash`, `fish`, or `sh`. If it is `nvim`, `vim`, `less`, `fzf`, `sudo`, or anything else, stop and ask. Do not send keys into it.

Also capture the pane. If the prompt line already has text, do not clobber it. Ask, unless the user told you to replace that line.

## 4. Run a command in a terminal

`tern run` types the command and submits it. Use it only on an empty shell prompt:

```bash
tern run <block_id> <command>
```

The command is literal text, not a shell invocation from this chat. Do not wrap it in `bash -lc` here.

To wait until that pane is back at a prompt, without polling:

```bash
tern wait <block_id> --until prompt --timeout 120
```

Exit 124 means it timed out. Then one `tern capture <block_id>` to read the result.

For a program that exits and leaves the pane closed, use `--until exit` instead.

## 5. Browser the user opened

A browser block has a `browser` field (the URL) and an empty `program`. The user opens it. You do not.

Which block:

* They named a side, or said it is beside this pane: section 1, this tab only.
* They said "the browser", "the one I opened", or asked to test, and did not name a side: every block in **this session** (any tab) whose `browser` field is set.
  * One: use it, whichever tab it is in. `shown: false` is fine when it is the only one; the tab may simply not be focused.
  * Several: stop and ask. List tab number, URL, title, and whether it is shown. Do not pick by URL or title similarity.
* They named a tab (number, name, or "the other tab in this session"): the browser blocks in that tab only. One: use it. Several: ask, same list. No browser there: say so. Do not scan other sessions.

Read it as an accessibility tree, not as JSON. `tern browser` still takes a JSON op; that is the command, not the page. `mode: "outline"` returns a JSON tree. Do not use it. `mode: "text"` is the tree:

```bash
tern browser '{"op":"snapshot","block":BLOCK,"mode":"text","format":"text"}' | jq -r '.ok | "\(.url)\n\(.title)\n\(.text)"'
```

Reason from that tree. When you tell the user what is on the page, show the tree (or the part that matters), not the JSON envelope. Refs like `[e1]` stay valid until navigation. Do not `eval` the DOM into JSON.

`tern capture`, `tern run`, and `tern send` do not apply to a browser block.

Testing:

* Automated (`goto`, `act`, `fill`, `click`, and the other `act` actions) only on the remembered block id, and only when the user asked you to drive the page. After navigation, refs are stale. Snapshot again before the next action.
* Manual: report the tree. If the user will click, `{"op":"pick","block":BLOCK}` and wait. Do not click while they are testing it themselves.
* Do not open, move, or close a browser block from this skill.

## 6. Do not

* Do not scan other sessions or windows to find a pane or a browser that "looks like" the one the user meant.
* Do not use `@focused` unless you just confirmed that id is the sibling in this tab, or the browser block you already chose. Focus moves.
* Do not inject keys with `tern send` except to clear a line the user asked you to replace (`tern send <block_id> keys C-u`), and only after the foreground check, and only in a shell.
* Do not start a background poll of `tern capture` or `tern browser`.
* Do not split a new pane, open a browser, or switch tabs unless the user asked. A new split, if they ask, stays in this same tab (`tern split`).
