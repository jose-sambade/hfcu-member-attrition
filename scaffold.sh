#!/usr/bin/env bash
# scaffold.sh
# Scaffolds the folder structure for an HFCU project repo, per the
# Session Zero v3 charter (§8 GitHub Portfolio Structure) and the
# project's PROJECT_CHARTER.md.
#
# Run from inside the repo's root folder (the one containing .git).
# Idempotent: safe to re-run; existing folders/files are left alone.

set -e  # Exit immediately if any command fails

echo "Scaffolding folder structure in $(pwd)..."

# Define folders to create. Each gets a README.md as the git anchor
# and purpose documentation (the convention we established).
folders=(
  "problem-framing"
  "data"
  "data/raw"
  "data/processed"
  "drift-monitoring"
  "feature-store"
  "notebooks"
  "semantic"
  "reports"
  "models"
  "deployments"
  "deployments/aws"
  "deployments/aws/infra"
  "deployments/azure"
  "deployments/azure/infra"
  "depth-prompts"
)

for folder in "${folders[@]}"; do
  mkdir -p "$folder"
  if [ ! -f "$folder/README.md" ]; then
    echo "# $folder" > "$folder/README.md"
    echo "" >> "$folder/README.md"
    echo "Purpose of this folder — to be documented." >> "$folder/README.md"
    echo "  created: $folder/README.md"
  fi
done

echo ""
echo "Scaffold complete. Run 'git status' to see new files."