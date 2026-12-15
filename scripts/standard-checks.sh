#!/usr/bin/env bash
# KMPCrew standard checks: discovery greps for a Kotlin Multiplatform repo, with positive controls.
#
# Usage: standard-checks.sh [--base <ref> | --all] [--theme <path fragment>]... [--root <dir>]
#
#   --base <ref>   check files changed since the merge-base with <ref>, plus untracked files (default: main)
#   --all          check every tracked and untracked file instead
#   --theme <frag> path fragment that marks a theme/token file, exempt from the raw-value checks
#                  (repeatable; default: /theme/)
#   --root <dir>   repository root (default: current directory)
#
# Prints a markdown table and every hit as file:line, marked "new" when the line was added by the
# change, "old" when it was already there, "-" with --all. It never prints an expected value and
# never fails the build: the counts are for the reader to judge.
#
# Each check runs a positive control first: a canary pattern that must match in the files in scope.
# A failed control means the check itself is broken (wrong scope, a grep that cannot match), so its
# zero is not a pass. A check with no files in scope reports "n/a", never 0.
#
# Portable to macOS bash 3.2 and BSD grep.

set -u
mode=changed
base=main
root=.
themes=""

usage() { sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'; }

while [ $# -gt 0 ]; do
  case "$1" in
    --all) mode=all ;;
    --base) base="${2:?--base needs a ref}"; shift ;;
    --theme) themes="$themes${2:?--theme needs a path fragment}
"; shift ;;
    --root) root="${2:?--root needs a directory}"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "standard-checks: unknown argument: $1" >&2; usage >&2; exit 64 ;;
  esac
  shift
done
[ -n "$themes" ] || themes="/theme/
"

cd "$root" || exit 66
git rev-parse --git-dir >/dev/null 2>&1 || { echo "standard-checks: $root is not a git repository" >&2; exit 66; }

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# --- the files in scope ------------------------------------------------------------
if [ "$mode" = all ]; then
  git ls-files -co --exclude-standard > "$tmp/all"
  scope_desc="all files"
else
  mb="$(git merge-base "$base" HEAD 2>/dev/null)" || { echo "standard-checks: no merge-base with '$base'" >&2; exit 65; }
  { git diff --name-only --diff-filter=ACMR "$mb"; git ls-files --others --exclude-standard; } | sort -u > "$tmp/all"
  git ls-files --others --exclude-standard > "$tmp/untracked"
  scope_desc="changed since merge-base with $base ($(printf '%s' "$mb" | cut -c1-8)) plus untracked"
fi

# keep files that exist and are not build output
: > "$tmp/files"
while IFS= read -r f; do
  [ -f "$f" ] || continue
  case "$f" in */build/*|build/*|*/.gradle/*|*/DerivedData/*) continue ;; esac
  printf '%s\n' "$f" >> "$tmp/files"
done < "$tmp/all"

is_theme() { # $1 = path
  local frag
  while IFS= read -r frag; do
    [ -n "$frag" ] || continue
    case "/$1" in *"$frag"*) return 0 ;; esac
  done <<EOF
$themes
EOF
  return 1
}

: > "$tmp/kt_main"; : > "$tmp/kt_common"; : > "$tmp/kt_main_nontheme"; : > "$tmp/swift_main"
while IFS= read -r f; do
  case "$f" in
    *.kt)
      if printf '%s\n' "$f" | grep -Eq '(^|/)src/([A-Za-z0-9]*Main|main)/'; then
        printf '%s\n' "$f" >> "$tmp/kt_main"
        is_theme "$f" || printf '%s\n' "$f" >> "$tmp/kt_main_nontheme"
        case "$f" in */src/commonMain/*|src/commonMain/*) printf '%s\n' "$f" >> "$tmp/kt_common" ;; esac
      fi ;;
    *.swift)
      if ! printf '%s\n' "$f" | grep -Eq '(^|/)[^/]*(Tests?|UITests)(/|$)'; then
        printf '%s\n' "$f" >> "$tmp/swift_main"
      fi ;;
  esac
done < "$tmp/files"
cat "$tmp/kt_main" "$tmp/swift_main" > "$tmp/code_main"

# --- added-line ranges, to mark hits new or old --------------------------------------
: > "$tmp/added"
if [ "$mode" = changed ]; then
  while IFS= read -r f; do
    if grep -qxF "$f" "$tmp/untracked" 2>/dev/null; then
      printf '%s 1 999999999\n' "$f" >> "$tmp/added"
    else
      git diff -U0 "$mb" -- "$f" | awk -v f="$f" '
        /^@@/ {
          split($3, a, ",")            # +start,count
          start = substr(a[1], 2) + 0
          count = (a[2] == "" ? 1 : a[2] + 0)
          if (count > 0) print f, start, start + count - 1
        }' >> "$tmp/added"
    fi
  done < "$tmp/code_main"
fi

origin_of() { # $1 = file, $2 = line → new | old | -
  [ "$mode" = changed ] || { echo "-"; return; }
  awk -v f="$1" -v l="$2" '$1 == f && l >= $2 && l <= $3 { found = 1 } END { print (found ? "new" : "old") }' "$tmp/added"
}

grep_scope() { # $1 = scope file, $2 = ERE → file:line:text lines
  [ -s "$1" ] || return 0
  tr '\n' '\0' < "$1" | xargs -0 grep -HnE -- "$2" 2>/dev/null || true
}

# --- checks ---------------------------------------------------------------------------
rows=""
details=""
n=0
check() { # $1 = name, $2 = rule, $3 = scope file, $4 = canary ERE, $5 = ERE
  local name="$1" rule="$2" scope="$3" canary="$4" pat="$5"
  local files count control hits line file lno new_count
  n=$((n + 1))
  files=$(grep -c . "$scope" 2>/dev/null || true); files=${files:-0}
  if [ "$files" -eq 0 ]; then
    rows="$rows| $n | $name | $rule | 0 | n/a | n/a: no files in scope |
"
    return
  fi
  if [ "$(grep_scope "$scope" "$canary" | grep -c .)" -gt 0 ]; then control=pass; else control="**FAIL**"; fi
  hits="$(grep_scope "$scope" "$pat")"
  count=$(printf '%s' "$hits" | grep -c . || true); count=${count:-0}
  new_count=0
  if [ "$count" -gt 0 ]; then
    details="$details
### $n. $name ($count)
"
    while IFS= read -r line; do
      [ -n "$line" ] || continue
      file="${line%%:*}"; lno="${line#*:}"; lno="${lno%%:*}"
      origin="$(origin_of "$file" "$lno")"
      [ "$origin" = new ] && new_count=$((new_count + 1))
      details="$details- \`$file:$lno\` ($origin) $(printf '%s' "${line#*:*:}" | sed 's/^[[:space:]]*//' | cut -c1-120)
"
    done <<EOF
$hits
EOF
  fi
  if [ "$mode" = changed ]; then
    rows="$rows| $n | $name | $rule | $files | $count ($new_count new) | $control |
"
  else
    rows="$rows| $n | $name | $rule | $files | $count | $control |
"
  fi
}

KT_CANARY='^[[:space:]]*(package|import)[[:space:]]'
SWIFT_CANARY='^[[:space:]]*import[[:space:]]'

check "platform-import-in-common" "no java/javax/android/platform imports in commonMain" "$tmp/kt_common" "$KT_CANARY" \
  '^[[:space:]]*import[[:space:]]+(java|javax|android|platform)\.'
check "raw-color" "no Color(0x…) outside theme files" "$tmp/kt_main_nontheme" "$KT_CANARY" \
  'Color\(0x'
check "raw-dimension" "no literal .dp/.sp outside theme files" "$tmp/kt_main_nontheme" "$KT_CANARY" \
  '[0-9]\.(dp|sp)([^A-Za-z0-9_]|$)'
check "not-null-assertion" "no !! in production Kotlin" "$tmp/kt_main" "$KT_CANARY" \
  '!!'
check "collect-without-lifecycle" "collectAsStateWithLifecycle, not collectAsState" "$tmp/kt_main" "$KT_CANARY" \
  '\.collectAsState\('
check "literal-ui-text" "no hardcoded UI strings in Compose" "$tmp/kt_main_nontheme" "$KT_CANARY" \
  '(^|[^A-Za-z0-9_])Text\([[:space:]]*"|(^|[^A-Za-z0-9_.])text[[:space:]]*=[[:space:]]*"'
check "global-scope" "no GlobalScope" "$tmp/kt_main" "$KT_CANARY" \
  'GlobalScope'
check "run-blocking" "no runBlocking in production Kotlin" "$tmp/kt_main" "$KT_CANARY" \
  'runBlocking'
check "swift-force" "no try!/as! in app Swift" "$tmp/swift_main" "$SWIFT_CANARY" \
  '(try|as)!'
check "todo" "no TODO/FIXME left in production code" "$tmp/code_main" '.' \
  '(TODO|FIXME)'

echo "## Standard checks"
echo
echo "Scope: $scope_desc. Theme exemptions: $(printf '%s' "$themes" | tr '\n' ' ')"
echo
echo "| # | Check | Rule | Files in scope | Hits | Control |"
echo "|---|---|---|---|---|---|"
printf '%s' "$rows"
if [ -n "$details" ]; then
  printf '\n## Hits\n%s' "$details"
fi
exit 0
