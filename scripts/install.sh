#!/usr/bin/env bash
# Install the skills of this repo for the AI coding tools you use.
#   ./scripts/install.sh user                 -> your home folder (all projects)
#   ./scripts/install.sh project <repo-path>  -> one repository
# Optional: TOOLS="claude copilot codex gemini cursor windsurf" (default: all)
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
scope="${1:-user}"; target="${2:-}"
tools="${TOOLS:-claude copilot codex gemini cursor windsurf}"
case "$scope" in
  user)    base="$HOME" ;;
  project) [ -n "$target" ] || { echo "usage: $0 project <repo-path>"; exit 1; }; base="$(cd "$target" && pwd)" ;;
  *) echo "usage: $0 user | project <repo-path>"; exit 1 ;;
esac
copy_skills() { mkdir -p "$1"; for d in "$here"/skills/*/; do n="$(basename "$d")"; rm -rf "$1/$n"; cp -R "$d" "$1/$n"; echo "  $1/$n"; done; }
for t in $tools; do
  echo "[$t]"
  case "$t:$scope" in
    claude:*)        copy_skills "$base/.claude/skills" ;;
    copilot:user)    copy_skills "$base/.copilot/skills" ;;
    copilot:project) copy_skills "$base/.github/skills"
                     mkdir -p "$base/.github/prompts"; cp "$here"/adapters/copilot-prompts/*.prompt.md "$base/.github/prompts/"; echo "  $base/.github/prompts" ;;
    codex:*)         copy_skills "$base/.agents/skills" ;;
    gemini:project)  copy_skills "$base/.gemini/skills" ;;
    gemini:user)     echo "  user scope: run 'gemini skills install $here/skills/<name>' (see README)" ;;
    cursor:project)  mkdir -p "$base/.cursor/rules"; cp "$here"/adapters/cursor/*.mdc "$base/.cursor/rules/"; echo "  $base/.cursor/rules" ;;
    cursor:user)     echo "  Cursor user rules live in Settings: paste adapters/cursor/<name>.mdc there, or install per project" ;;
    windsurf:project) mkdir -p "$base/.windsurf/rules"; cp "$here"/adapters/windsurf/*.md "$base/.windsurf/rules/"; echo "  $base/.windsurf/rules" ;;
    windsurf:user)   echo "  Windsurf: install per project, or paste adapters/windsurf/<name>.md into global rules" ;;
    *) echo "  unknown tool $t" ;;
  esac
done
echo "Done. Restart the IDE or start a new chat session so the skills are picked up."
