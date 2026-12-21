---
name: takeover-my-tern
description: Reads or runs commands in a sibling terminal pane of the same Tern tab as this chat. Never searches other sessions, windows, or tabs. Trigger on "takeover my tern", "takeover-my-tern", or a request to see or run something in the terminal beside this Tern chat.
---

# Takeover My Tern

Use this when the user wants you to read or type into a terminal pane that sits in the **same Tern tab** as this chat. The anchor is always `$TERN_PANE` (the pane this agent is running in).

Do not search other sessions, other windows, or other tabs for "the" terminal. A matching cwd, title, or program somewhere else is not the target.

## Scope

* This skill only works inside a Tern pane. If `$TERN_PANE` is unset, stop and say so. Do not fall back to tmux, other windows, or `tern ls --window`.
* `tern ls --json` lists every session in the **current window**. That is an index, not a search. Find the single tab whose `blocks` contain `$TERN_PANE`, then discard every other session and tab. Never open them, capture them, or send keys to them.
* Do not pass `--window`. The default window is the one holding `$TERN_PANE`.
* Remember the chosen block id for the rest of the task. Later reads and runs use that id, not a fresh search.

## 1. Find the sibling in this tab

```bash
tern ls --json
```

From that JSON:

1. Locate the tab that contains `$TERN_PANE`.
2. Sibling terminals are the other blocks in **that tab** whose `program` is a shell (`zsh`, `bash`, `fish`, `sh`, or a path ending in one). Skip file blocks, boards, and this chat pane.
3. If the user named a side, resolve it only from that tab's `splits` tree. `axis: "Row"` is left/right (`a` left, `b` right). `axis: "Column"` is above/below (`a` above, `b` below). Walk from the leaf that is `$TERN_PANE` toward the root and take the sibling on the named side.
4. One sibling, or one sibling on the named side: use it.
5. Several and the user did not say which: stop and ask, listing only those siblings (id, title, cwd). Do not guess.
6. None: say this tab has no other terminal. Do not go looking in another tab.

## 2. Read the pane

Visible screen, including a line that has not been submitted:

```bash
tern capture <block_id>
```

Recent history: add `--scrollback`. Do not poll `capture` in a loop to wait for a command.

## 3. Before typing

```bash
tern process <block_id> --json
```

Safe to type only when `foreground.name` is `zsh`, `bash`, `fish`, or `sh`. If it is `nvim`, `vim`, `less`, `fzf`, `sudo`, or anything else, stop and ask. Do not send keys into it.

Also capture the pane. If the prompt line already has text, do not clobber it. Ask, unless the user told you to replace that line.

## 4. Run a command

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

## 5. Do not

* Do not scan other sessions or tabs to find a pane that "looks like" the one the user meant.
* Do not use `@focused` unless you just confirmed that id is the sibling in this tab. Focus moves.
* Do not inject keys with `tern send` except to clear a line the user asked you to replace (`tern send <block_id> keys C-u`), and only after the foreground check.
* Do not start a background poll of `tern capture`.
* Do not split a new pane or switch tabs unless the user asked. A new split, if they ask, stays in this same tab (`tern split`).
