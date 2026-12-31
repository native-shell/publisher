#!/usr/bin/env bash
# Prints the notes of a release of $GH_REPO:
#   release-notes.sh <tag>
#   release-notes.sh <tag> <commit> <previous tag>    for a tag not made yet
set -euo pipefail
args=(-f "tag_name=$1")
[[ -z "${2:-}" ]] || args+=(-f "target_commitish=$2" -f "previous_tag_name=$3")
gh api -X POST "repos/$GH_REPO/releases/generate-notes" "${args[@]}" |
  jq -r --arg pull "https://github.com/$GH_REPO/pull/" -f "$(dirname "$0")/release-notes.jq"
