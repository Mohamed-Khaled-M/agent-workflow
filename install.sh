#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_SKILLS_DIR="$REPO_DIR/skills"
GEMINI_DIR="$HOME/.gemini/config"
GEMINI_SKILLS_DIR="$GEMINI_DIR/skills"
SKILLS_DIR="$HOME/.agents/skills"

mkdir -p "$GEMINI_DIR" "$SKILLS_DIR"

rm -f "$GEMINI_DIR/GEMINI.md"
ln -s "$REPO_DIR/GEMINI.md" "$GEMINI_DIR/GEMINI.md"

# Remove dangling symlinks in ~/.agents/skills that pointed to renamed/removed skills in this repo
for existing in "$SKILLS_DIR"/*; do
  if [ -L "$existing" ] && [ ! -e "$existing" ]; then
    target="$(readlink "$existing" || true)"
    case "$target" in
      "$REPO_SKILLS_DIR"/*)
        rm -f "$existing"
        echo "Removed stale symlink: $(basename "$existing")"
        ;;
    esac
  fi
done

for skill_path in "$REPO_SKILLS_DIR"/*/; do
  [ -d "$skill_path" ] || continue
  skill_path="${skill_path%/}"
  skill_name="$(basename "$skill_path")"

  shadow_path="$GEMINI_SKILLS_DIR/$skill_name"
  if [ -e "$shadow_path" ] || [ -L "$shadow_path" ]; then
    rm -rf "$shadow_path"
    echo "Removed shadowing copy: $shadow_path"
  fi

  target_path="$SKILLS_DIR/$skill_name"
  if [ -L "$target_path" ]; then
    rm -f "$target_path"
  elif [ -e "$target_path" ]; then
    rm -rf "$target_path"
  fi

  ln -s "$skill_path" "$target_path"
  echo "Linked skill: $skill_name"
done

echo "Done! All skills and GEMINI.md are linked."
