#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GEMINI_DIR="$HOME/.gemini/config"
SKILLS_DIR="$HOME/.agents/skills"

mkdir -p "$GEMINI_DIR" "$SKILLS_DIR"

rm -f "$GEMINI_DIR/GEMINI.md"
ln -s "$REPO_DIR/GEMINI.md" "$GEMINI_DIR/GEMINI.md"

for skill_path in "$REPO_DIR"/skills/*/; do
  skill_name="$(basename "$skill_path")"
  rm -rf "$SKILLS_DIR/$skill_name"
  ln -s "$skill_path" "$SKILLS_DIR/$skill_name"
  echo "Linked skill: $skill_name"
done

echo "Done! All skills and GEMINI.md are linked."
