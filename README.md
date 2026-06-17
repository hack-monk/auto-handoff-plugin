# auto-handoff

Claude Code plugin that automatically writes `HANDOFF.md` when your context window hits 90%, preserving session context for the next conversation.

## What it does

- Monitors context window usage on every message
- At 90%+, injects an urgent instruction for Claude to invoke the handoff skill
- Claude writes a structured `HANDOFF.md` (Goal, Frozen Decisions, Progress, What Worked/Didn't, Next Steps)
- You start the next session with: `claude "Read HANDOFF.md and continue from Next Steps step 1."`

## How it works

Claude Code's `UserPromptSubmit` hook JSON doesn't include context window data. This plugin works around that by:

1. **Statusline script** — runs on every response, writes current context % to `/tmp/claude-context-pct`
2. **Hook** — on every user message, reads that file and fires the handoff injection at 90%+

## Install

```bash
git clone https://github.com/YOUR_USERNAME/auto-handoff-plugin
cd auto-handoff-plugin
bash install.sh
```

Then reload Claude Code (open `/hooks` menu or restart).

### Existing statusline

If you already have a custom statusline, `install.sh` detects it and saves it as `CLAUDE_STATUSLINE_DELEGATE`. The plugin's statusline will delegate display to your existing script while still writing the context % side-channel file. No features lost.

### Existing `UserPromptSubmit` hooks

`install.sh` prepends the hook entry — existing hooks are preserved.

## Uninstall

```bash
bash uninstall.sh
```

Restores your previous statusline and removes the hook entry.

## Plugin install (via Claude Code marketplace)

Add to `~/.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "auto-handoff": {
      "source": {
        "source": "github",
        "repo": "YOUR_USERNAME/auto-handoff-plugin"
      }
    }
  },
  "enabledPlugins": {
    "auto-handoff@auto-handoff": true
  }
}
```

## Threshold

Default: 90%. To change, edit the threshold in `hooks/auto-handoff.sh`:

```bash
if [ "$used_int" -ge 90 ]; then   # change 90 to your preferred %
```

## Files

```
auto-handoff-plugin/
  .claude-plugin/
    marketplace.json      # plugin metadata
  statusline.sh           # statusline: display + writes /tmp/claude-context-pct
  hooks/
    auto-handoff.sh       # UserPromptSubmit hook
  skills/
    auto-handoff/
      SKILL.md            # tells Claude what to do when triggered
  install.sh
  uninstall.sh
```
