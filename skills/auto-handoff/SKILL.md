---
name: auto-handoff
description: Use when context window crosses 90% and you receive an URGENT auto-handoff injection. Immediately invoke the handoff skill to write HANDOFF.md before doing anything else.
---

# Auto-Handoff

Automatic context preservation when context window hits 90%+. Triggered by a `UserPromptSubmit` hook — not by the user manually.

## What fires this

A hook monitors context window usage on every user message. At 90%+, it injects an `additionalContext` instruction into the session.

## What to do when triggered

1. **Stop.** Do not answer the user's message first.
2. **Invoke the handoff skill** — write a complete `HANDOFF.md` to the project root.
3. **Tell the user** context was auto-saved to `HANDOFF.md` and they can start a fresh session with: `claude "Read HANDOFF.md and continue from Next Steps step 1."`
4. **Then** briefly address their message if short, or defer to next session.

## Architecture note

`UserPromptSubmit` hook stdin JSON has no `context_window` data. The statusline script writes current context % to `/tmp/claude-context-pct` as a side-channel; the hook reads that file.

## To disable

Remove the `UserPromptSubmit` hook entry and restore the previous `statusLine.command` in `~/.claude/settings.json`, or run `uninstall.sh`.
