#!/usr/bin/env bash
# validate.sh: structural checks for every skill in skills/. No dependencies beyond bash, grep,
# sed, awk (python3 is used for the JSON check when present).
#
# Checks, for every skill:
#   1. SKILL.md frontmatter: present, `name` matches the folder and the Agent Skills name rules,
#      `description` present and within 1024 characters.
#   2. SKILL.md is within its line budget.
#   3. Every relative Markdown link in the skill folder points at a file that exists, and every
#      file in references/ is linked from somewhere.
# For smak only:
#   4. Rule IDs are unique across gates, slop, anti-patterns and taste, use the right prefix
#      for their file, and every ID mentioned anywhere in the skill is defined.
#   5. taste.md still has its Learned log.
#   6. Plugin manifests are valid JSON, and skillshare-hub.json matches the skills.
#
# Exit 0 when everything passes, 1 otherwise.

set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"

MAX_SKILL_LINES=250
MAX_DESC=1024

FAILS=0
fail() { printf 'FAIL  %s\n' "$*"; FAILS=$((FAILS + 1)); }
pass() { printf 'ok    %s\n' "$*"; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

check_skill() {
SKILL_DIR="$1"
SKILL="$SKILL_DIR/SKILL.md"
REFS="$SKILL_DIR/references"
echo "== skills/$(basename "$SKILL_DIR")"

# 1. Frontmatter -------------------------------------------------------------
if [ ! -f "$SKILL" ]; then
  fail "SKILL.md missing at $SKILL"
  return
fi

if [ "$(head -n 1 "$SKILL")" != "---" ]; then
  fail "SKILL.md must start with a '---' frontmatter line"
else
  # Lines between the first and second '---'.
  awk 'NR==1{next} /^---$/{exit} {print}' "$SKILL" > "$TMP/fm"
  if ! awk 'NR>1 && /^---$/{found=1} END{exit !found}' "$SKILL"; then
    fail "SKILL.md frontmatter is not closed with '---'"
  fi

  name="$(sed -n 's/^name:[[:space:]]*//p' "$TMP/fm" | head -n 1 | tr -d '"'"'")"
  dir_name="$(basename "$SKILL_DIR")"
  if [ -z "$name" ]; then
    fail "frontmatter has no name"
  elif [ "$name" != "$dir_name" ]; then
    fail "frontmatter name '$name' does not match folder '$dir_name'"
  elif ! printf '%s' "$name" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$' || [ ${#name} -gt 64 ]; then
    fail "name '$name' breaks the Agent Skills rules (lowercase a-z, 0-9, single hyphens, max 64)"
  else
    pass "name: $name"
  fi

  desc="$(sed -n 's/^description:[[:space:]]*//p' "$TMP/fm" | head -n 1)"
  # Strip one pair of surrounding quotes.
  case "$desc" in
    \"*\") desc="${desc#\"}"; desc="${desc%\"}" ;;
    \'*\') desc="${desc#\'}"; desc="${desc%\'}" ;;
  esac
  if [ -z "$desc" ]; then
    fail "frontmatter has no single-line description"
  else
    # Count characters, not bytes (descriptions may hold non-ASCII).
    desc_len="$(printf '%s' "$desc" | LC_ALL=en_US.UTF-8 wc -m | tr -d ' ')"
    if [ "$desc_len" -gt "$MAX_DESC" ]; then
      fail "description is $desc_len characters (max $MAX_DESC)"
    else
      pass "description: $desc_len/$MAX_DESC characters"
    fi
  fi
fi

# 2. Line budget -------------------------------------------------------------
lines="$(wc -l < "$SKILL" | tr -d ' ')"
if [ "$lines" -gt "$MAX_SKILL_LINES" ]; then
  fail "SKILL.md is $lines lines (budget $MAX_SKILL_LINES); move detail into references/"
else
  pass "SKILL.md: $lines/$MAX_SKILL_LINES lines"
fi

# 3. Links -------------------------------------------------------------------
# Every relative ](target) in every Markdown file of the skill must exist.
find "$SKILL_DIR" -name '*.md' | sort > "$TMP/mdfiles"
: > "$TMP/links"
while IFS= read -r md; do
  dir="$(dirname "$md")"
  grep -o '](\([^)]*\))' "$md" | sed 's/^](//; s/)$//' | while IFS= read -r target; do
    case "$target" in http*|mailto:*|\#*) continue ;; esac
    path="${target%%#*}"
    [ -n "$path" ] || continue
    if [ -e "$dir/$path" ]; then echo "ok|$md|$path"; else echo "missing|$md|$path"; fi
  done >> "$TMP/links"
done < "$TMP/mdfiles"
grep '^missing|' "$TMP/links" > "$TMP/missing" || true
while IFS='|' read -r _ md path; do
  fail "broken link in ${md#$ROOT/}: $path"
done < "$TMP/missing"
if [ ! -s "$TMP/missing" ]; then
  pass "links: $(wc -l < "$TMP/links" | tr -d ' ') relative links resolve"
fi

# Every reference file is linked from SKILL.md or from another reference (no orphans).
orphans=0
[ -d "$REFS" ] && while IFS= read -r f; do
  base="$(basename "$f")"
  linkers="$(grep -lF "$base" $(cat "$TMP/mdfiles") | grep -vF "$f" || true)"
  if [ -z "$linkers" ]; then
    fail "${f#$ROOT/} is not linked from SKILL.md or any other reference"
    orphans=$((orphans + 1))
  fi
done <<EOF
$(find "$REFS" -name '*.md' 2>/dev/null | sort)
EOF
[ "$orphans" -eq 0 ] && [ -d "$REFS" ] && pass "references: no orphan files"
}

found=0
for d in "$ROOT"/skills/*/; do
  d="${d%/}"
  found=$((found + 1))
  check_skill "$d"
  echo
done
[ "$found" -gt 0 ] || fail "no skill folders in skills/"

# smak only: rule IDs and the taste log --------------------------------------
echo "== smak rules"
SKILL_DIR="$ROOT/skills/smak"
REFS="$SKILL_DIR/references"

# 4. Rule IDs ----------------------------------------------------------------
# Definitions:
#   gates.md         table rows   | F-01 |  | R-01 |  | X-01 |
#   anti-patterns.md table rows   | D-01 |  | A-01 |
#   slop.md          headings     ### S-01 …  ### SW-01 …
#   taste.md         list items   - **T-01** …
: > "$TMP/defs"
extract_table() { # file allowed-prefix-regex
  sed -n 's/^|[[:space:]]*~*\([A-Z][A-Z]*-[0-9][0-9]*\)~*[[:space:]]*|.*/\1/p' "$1" | while IFS= read -r id; do
    echo "$id ${1#$ROOT/} $2"
  done
}
extract_table "$REFS/gates.md" '^(F|R|X)-' >> "$TMP/defs"
extract_table "$REFS/anti-patterns.md" '^(D|A)-' >> "$TMP/defs"
sed -n 's/^###[[:space:]]*~*\([A-Z][A-Z]*-[0-9][0-9]*\).*/\1/p' "$REFS/slop.md" | while IFS= read -r id; do
  echo "$id ${REFS#$ROOT/}/slop.md ^(S|SW)-"
done >> "$TMP/defs"
sed -n 's/^-[[:space:]]*~*\*\*\(T-[0-9][0-9]*\)\*\*.*/\1/p' "$REFS/taste.md" | while IFS= read -r id; do
  echo "$id ${REFS#$ROOT/}/taste.md ^T-"
done >> "$TMP/defs"

def_count="$(wc -l < "$TMP/defs" | tr -d ' ')"
if [ "$def_count" -eq 0 ]; then
  fail "no rule IDs found; did the table or heading format change?"
fi

id_fails=0
# Duplicates.
dups="$(awk '{print $1}' "$TMP/defs" | sort | uniq -d)"
for id in $dups; do
  where="$(awk -v id="$id" '$1==id{print $2}' "$TMP/defs" | sort -u | tr '\n' ' ')"
  fail "duplicate rule ID $id in: $where"
  id_fails=$((id_fails + 1))
done
# Prefix per file.
while read -r id file allowed; do
  if ! printf '%s' "$id" | grep -Eq "$allowed"; then
    fail "$id in $file uses the wrong prefix (allowed: $allowed)"
    id_fails=$((id_fails + 1))
  fi
done < "$TMP/defs"
# Every mentioned ID is defined.
awk '{print $1}' "$TMP/defs" | sort -u > "$TMP/defined"
grep -rhoE '\b(F|R|X|D|A|S|SW|T)-[0-9]{2,}\b' "$SKILL_DIR" | sort -u > "$TMP/mentioned"
for id in $(comm -23 "$TMP/mentioned" "$TMP/defined"); do
  fail "rule ID $id is mentioned but never defined"
  id_fails=$((id_fails + 1))
done
if [ "$id_fails" -eq 0 ]; then
  pass "rule IDs: $def_count defined, all unique, all mentions resolve"
fi

# 5. Taste log ---------------------------------------------------------------
if grep -q '^## Learned' "$REFS/taste.md"; then
  pass "taste.md has its Learned log"
else
  fail "taste.md is missing the '## Learned' section that /smak note appends to"
fi

# 6. JSON --------------------------------------------------------------------
echo
echo "== repo"
for j in "$ROOT/.claude-plugin/plugin.json" "$ROOT/.claude-plugin/marketplace.json"; do
  if [ ! -f "$j" ]; then
    fail "missing ${j#$ROOT/}"
  elif command -v python3 >/dev/null 2>&1; then
    if python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$j" 2>/dev/null; then
      pass "${j#$ROOT/} is valid JSON"
    else
      fail "${j#$ROOT/} is not valid JSON"
    fi
  fi
done
if command -v python3 >/dev/null 2>&1; then
  if hub_err="$(python3 "$ROOT/scripts/hub.py" --check 2>&1)"; then
    pass "skillshare-hub.json matches the skills"
  else
    fail "$hub_err"
  fi
fi

echo
if [ "$FAILS" -gt 0 ]; then
  echo "validate: $FAILS problem(s)"
  exit 1
fi
echo "validate: all checks passed"
