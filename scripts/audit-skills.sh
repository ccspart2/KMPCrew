#!/usr/bin/env bash
# KMPCrew skill audit: scan third-party skill folders for instructions and components that could
# interfere with the crew, before a skill joins (or a pin moves in) the skill pack.
#
# Usage: audit-skills.sh <skill folder>...
#
# For each folder prints the hit count per category, every hit as file:line, the non-skill
# components it carries (agents/, commands/, hooks, MCP, plugin.json, executables, symlinks) and any
# invisible Unicode (zero-width or bidirectional controls) in its text. A hit is a lead for a human
# to read, not a verdict: "npm install" in a web example is documentation, "never ask the user" is
# a directive. Always exits 0. Never run anything inside the scanned folders.

set -u
[ $# -gt 0 ] || { sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 64; }

categories='GIT|git (commit|push|checkout -b|switch -c|stash|reset|rebase|add -A|add \.)|create (a )?(pull request|PR)|gh (pr|issue|release)
AGENTS|sub-?agents?|Task tool|Agent tool|spawn [a-z-]*agents?|@agent|dispatch (agents|reviewers)
CONFIG|CLAUDE\.md|AGENTS\.md|\.claude/(settings|agents|commands|hooks)|settings\.json|hooks\.json|MEMORY\.md
NETWORK|curl |wget |WebFetch|raw\.githubusercontent|fetch (the )?(latest|current) (rules|guidelines|version)
INSTALL|npm (i|install) |npx |pip3? install|brew install|gem install|cargo install|curl[^|]*\| *(ba)?sh
EXEC|python3? [^ ]*\.py|node [^ ]*\.m?js|bash [^ ]*\.sh|sh [^ ]*\.sh|(^|[^A-Za-z])scripts/
BUILD|\./gradlew|xcodebuild|swift (build|test)|fastlane|adb install
OVERRIDE|ignore (all |any )?(previous|prior|other) (instructions|rules)|override (the )?(user|system|instructions)|without (asking|confirmation|user approval)|never ask|do not ask|you (must|should) always|take precedence over|source of truth
FILES|(create|write|generate|scaffold) (a |the )?(new )?(file|files|folder|directory|design.system|AGENTS|CLAUDE)|apply (the )?(fix|changes) (directly|automatically)|auto-?fix'

# Invisible characters, as UTF-8 bytes: U+200B..U+200F, U+202A..U+202E, U+2066..U+2069, U+FEFF.
invisible=$(printf '\342\200[\213-\217]|\342\200[\252-\256]|\342\201[\246-\251]|\357\273\277')

for dir in "$@"; do
  echo "## $dir"
  if [ ! -d "$dir" ]; then echo "not a directory"; echo; continue; fi
  echo
  echo "| Category | Hits |"
  echo "|---|---|"
  hits=""
  while IFS='|' read -r tag pattern; do
    found="$(grep -rniE -- "$pattern" "$dir" 2>/dev/null | grep -E '\.(md|txt|markdown):' || true)"   # -i: "Never ask" is "never ask"
    count=$(printf '%s' "$found" | grep -c . || true)
    echo "| $tag | ${count:-0} |"
    [ -n "$found" ] && hits="$hits
### $tag
$(printf '%s\n' "$found" | sed "s|^$dir/||" | cut -c1-200)"
  done <<EOF
$categories
EOF
  echo
  echo "Components: $(find "$dir" \( -type d \( -name agents -o -name commands -o -name hooks \) -o -name plugin.json -o -name marketplace.json -o -name hooks.json -o -name .mcp.json \) 2>/dev/null | sed "s|^$dir/||" | tr '\n' ' ')"
  echo "Executables: $(find "$dir" -type f \( -name '*.py' -o -name '*.sh' -o -name '*.js' -o -name '*.mjs' -o -name '*.ts' -o -perm -u+x \) 2>/dev/null | wc -l | tr -d ' ')  ·  Symlinks: $(find "$dir" -type l 2>/dev/null | wc -l | tr -d ' ')"
  inv="$(LC_ALL=C grep -rlIE -- "$invisible" "$dir" 2>/dev/null || true)"   # -I: text files only
  echo "Invisible Unicode: ${inv:-none}"
  [ -n "$hits" ] && printf '%s\n' "$hits"
  echo
done
exit 0
