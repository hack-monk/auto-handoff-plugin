#!/usr/bin/env bash
# auto-handoff hook — fires on UserPromptSubmit
# Reads context % from /tmp/claude-context-pct (written by statusline.sh).
# At >= 90%, injects additionalContext instructing Claude to run the handoff skill.

cat > /dev/null  # drain stdin (UserPromptSubmit JSON has no context_window data)

[ ! -f /tmp/claude-context-pct ] && exit 0
used_int=$(cat /tmp/claude-context-pct)
[ -z "$used_int" ] && exit 0

if [ "$used_int" -ge 90 ]; then
  cat <<'EOF'
{
  "hookSpecificOutput": {
    "hookEventName": "UserPromptSubmit",
    "additionalContext": "URGENT: Context window is at 90%+ capacity. Before responding to the user's message, you MUST invoke the handoff skill NOW to write HANDOFF.md. Do not skip this. Write a complete HANDOFF.md capturing: Goal, Frozen Decisions, Current Progress, What Worked, What Didn't Work, Open Questions, and Next Steps. After the handoff file is written, briefly address the user's request and inform them that context was auto-saved to HANDOFF.md."
  }
}
EOF
fi
