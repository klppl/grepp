#!/usr/bin/env bash
# install.sh: symlink every skill in skills/ into each coding agent's skills folder.
#
# Symlinks, not copies: a `git pull` in this repo updates every agent at once.
# Works with macOS's default bash 3.2 and with Linux bash.
#
# Skill locations (checked 2026-12-13; these move, so re-check when an agent stops seeing the skill):
#   Claude Code   user:    ~/.claude/skills/<name>/SKILL.md     project: .claude/skills/<name>/
#                 symlinked skill folders are supported.
#                 https://code.claude.com/docs/en/skills
#   Codex CLI     user:    ~/.agents/skills/<name>/              project: .agents/skills/<name>/
#                 Codex follows symlinks; invoke with $name.
#                 https://developers.openai.com/codex/skills (redirects to learn.chatgpt.com/docs/build-skills)
#   Antigravity   global:  ~/.gemini/config/skills/<name>/      workspace: .agents/skills/<name>/ (.agent/skills legacy)
#                 the IDE also reads the legacy ~/.gemini/antigravity/skills/.
#                 https://antigravity.google/docs/skills
#   Agent Skills open standard: https://agentskills.io/specification

set -eu

REPO_DIR="$(cd "$(dirname "$0")" && pwd -P)"
ONLY=""

AGENT="detected"
MODE="install"
SCOPE="user"
DRY_RUN=0
CHANGES=0
WARNINGS=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Symlink each skill in skills/ into your coding agents' skills folders.

Options:
  --agent NAME   claude | codex | antigravity | all   (default: every agent found on this machine)
  --skill NAME   only this skill (default: all of them)
  --project      install into ./.claude/skills and ./.agents/skills of the current folder
  --uninstall    remove this repo's symlinks (never touches real folders)
  --dry-run      print what would happen, change nothing
  -h, --help     show this help

Examples:
  ./install.sh                     # every detected agent, user level
  ./install.sh --agent codex
  ./install.sh --skill ship-it
  ./install.sh --project           # current project only
  ./install.sh --uninstall --dry-run
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --agent)
      [ $# -ge 2 ] || { echo "error: --agent needs a value" >&2; exit 2; }
      AGENT="$2"; shift 2 ;;
    --agent=*) AGENT="${1#--agent=}"; shift ;;
    --skill)
      [ $# -ge 2 ] || { echo "error: --skill needs a value" >&2; exit 2; }
      ONLY="$2"; shift 2 ;;
    --skill=*) ONLY="${1#--skill=}"; shift ;;
    --project) SCOPE="project"; shift ;;
    --uninstall) MODE="uninstall"; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "error: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

case "$AGENT" in
  claude|codex|antigravity|all|detected) ;;
  *) echo "error: --agent must be claude, codex, antigravity or all" >&2; exit 2 ;;
esac

# Which skills? Every folder in skills/ that holds a SKILL.md.
skills=""
for d in "$REPO_DIR"/skills/*/; do
  [ -f "$d/SKILL.md" ] || continue
  n="$(basename "$d")"
  if [ -z "$ONLY" ] || [ "$ONLY" = "$n" ]; then skills="$skills $n"; fi
done
if [ -z "$skills" ]; then
  if [ -n "$ONLY" ]; then
    echo "error: no skill named '$ONLY' in $REPO_DIR/skills" >&2
  else
    echo "error: no skills found in $REPO_DIR/skills; run this from a clone of the grepp repo" >&2
  fi
  exit 1
fi

say()  { printf '%s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; WARNINGS=$((WARNINGS + 1)); }
run()  {
  if [ "$DRY_RUN" -eq 1 ]; then say "  would run: $*"; else "$@"; fi
}

# Is an agent present on this machine?
detect() {
  case "$1" in
    claude)      [ -d "$HOME/.claude" ] || command -v claude >/dev/null 2>&1 ;;
    codex)       [ -d "$HOME/.codex" ] || [ -d "$HOME/.agents" ] || command -v codex >/dev/null 2>&1 ;;
    antigravity) [ -d "$HOME/.gemini/config" ] || [ -d "$HOME/.gemini/antigravity" ] || command -v antigravity >/dev/null 2>&1 ;;
  esac
}

# Print the target paths for one agent and one skill, one per line.
targets_for() {
  SKILL_NAME="$2"
  if [ "$SCOPE" = "project" ]; then
    case "$1" in
      claude)            echo "$PWD/.claude/skills/$SKILL_NAME" ;;
      codex|antigravity) echo "$PWD/.agents/skills/$SKILL_NAME" ;;
    esac
    return
  fi
  case "$1" in
    claude) echo "$HOME/.claude/skills/$SKILL_NAME" ;;
    codex)  echo "$HOME/.agents/skills/$SKILL_NAME" ;;
    antigravity)
      echo "$HOME/.gemini/config/skills/$SKILL_NAME"
      if [ -d "$HOME/.gemini/antigravity/skills" ]; then
        echo "$HOME/.gemini/antigravity/skills/$SKILL_NAME"
      fi ;;
  esac
}

link_one() {
  target="$1"
  if [ -L "$target" ]; then
    current="$(readlink "$target")"
    if [ "$current" = "$SRC" ]; then
      say "  ok        $target (already linked)"
      return
    fi
    say "  relink    $target (was -> $current)"
    run rm "$target"
    run ln -s "$SRC" "$target"
    CHANGES=$((CHANGES + 1))
    return
  fi
  if [ -e "$target" ]; then
    warn "$target exists and is not a symlink; left it alone. Move it away and re-run to link it."
    return
  fi
  say "  link      $target -> $SRC"
  run mkdir -p "$(dirname "$target")"
  run ln -s "$SRC" "$target"
  CHANGES=$((CHANGES + 1))
}

unlink_one() {
  target="$1"
  if [ -L "$target" ]; then
    current="$(readlink "$target")"
    if [ "$current" = "$SRC" ]; then
      say "  remove    $target"
      run rm "$target"
      CHANGES=$((CHANGES + 1))
    else
      warn "$target links to $current, not this repo; left it alone."
    fi
    return
  fi
  if [ -e "$target" ]; then
    warn "$target is a real folder, not a symlink; left it alone."
    return
  fi
  say "  absent    $target"
}

# Which agents?
if [ "$AGENT" = "all" ]; then
  agents="claude codex antigravity"
elif [ "$AGENT" = "detected" ]; then
  agents=""
  for a in claude codex antigravity; do
    if [ "$SCOPE" = "project" ] || [ "$MODE" = "uninstall" ] || detect "$a"; then
      agents="$agents $a"
    fi
  done
  if [ -z "$agents" ]; then
    say "No supported agent found (looked for Claude Code, Codex CLI, Antigravity)."
    say "Use --agent claude|codex|antigravity|all to install anyway."
    exit 0
  fi
else
  agents="$AGENT"
fi

[ "$DRY_RUN" -eq 1 ] && say "Dry run: nothing will change."
say "grepp: $MODE ($SCOPE) from $REPO_DIR/skills:$skills"

seen=" "
for a in $agents; do
  say "$a:"
  for s in $skills; do
    SRC="$REPO_DIR/skills/$s"
    # A here-doc rather than a pipe keeps the counters in this shell and survives spaces in paths.
    while IFS= read -r t; do
      [ -n "$t" ] || continue
      # In project mode codex and antigravity share .agents/skills; handle each path once.
      case "$seen" in *"|$t|"*) say "  shared    $t (see above)"; continue ;; esac
      seen="$seen|$t|"
      if [ "$MODE" = "install" ]; then link_one "$t"; else unlink_one "$t"; fi
    done <<EOF
$(targets_for "$a" "$s")
EOF
  done
done

if [ "$DRY_RUN" -eq 1 ]; then
  say "Done (dry run): $CHANGES change(s) planned, $WARNINGS warning(s)."
else
  say "Done: $CHANGES change(s), $WARNINGS warning(s)."
fi
if [ "$MODE" = "install" ] && [ "$DRY_RUN" -eq 0 ] && [ "$CHANGES" -gt 0 ]; then
  say "Restart your agent (or run /skills reload in Antigravity), then try: /smak or /ship-it  (Codex: \$smak, \$ship-it)"
fi
