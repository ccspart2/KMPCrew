#!/usr/bin/env bash
# KMPCrew re-anchor (SessionStart, matcher "compact").
# After a compaction, prints the rule card into the conversation so a long-lived Orchestrator
# session re-reads its instructions instead of continuing from a summary that dropped them.
# Only active in a project with docs/kmpcrew/.stage.

set -u
cat >/dev/null 2>&1 || true   # consume the hook payload
project="${CLAUDE_PROJECT_DIR:-$PWD}"
stage_file="$project/docs/kmpcrew/.stage"
[ -f "$stage_file" ] || exit 0

stage="$(tr -d '[:space:]' < "$stage_file")"
root="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
card="$root/reference/rule-card.md"

printf 'KMPCrew re-anchor: this conversation was just compacted. The stage is `%s`. KMPCrew plugin root: %s\n\n' "$stage" "$root"
if [ -f "$card" ]; then
  sed "s|{{ROOT}}|$root|g" "$card"
else
  printf 'If you were acting as a KMPCrew agent, re-read its file in %s/agents/ before your next action.\n' "$root"
fi
exit 0
