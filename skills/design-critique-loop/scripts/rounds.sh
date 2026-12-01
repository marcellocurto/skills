#!/usr/bin/env bash
# Saves and restores whole-working-tree snapshots of design rounds in a git repository.
#
#   rounds.sh save <topic> <round>      snapshot the working tree as refs/design-critique/<topic>/round-<round>
#   rounds.sh restore <topic> <round>   make the working tree match that snapshot
#
# Snapshots are commits that no branch points to, so the branch, the index, and the stash are
# never touched. A saved round can't be overwritten, and restore refuses to run unless the
# current working tree is already saved, so no round's work is ever lost. Untracked files are
# included; ignored files and the .tmp/design-critique/ round folders are not.
set -euo pipefail
shopt -s inherit_errexit

usage() {
  echo "usage: rounds.sh save|restore <topic> <round>" >&2
  exit 2
}

[ $# -eq 3 ] || usage
action=$1
topic=$2
round=$3
prefix="refs/design-critique/$topic"
ref="$prefix/round-$round"

cd "$(git rev-parse --show-toplevel)"

# Keep the round folders out of commits and out of the snapshots themselves.
exclude_file=$(git rev-parse --git-path info/exclude)
mkdir -p "$(dirname "$exclude_file")"
grep -qxF '.tmp/design-critique/' "$exclude_file" 2>/dev/null || echo '.tmp/design-critique/' >>"$exclude_file"

# Prints the tree id of the current working tree, using a scratch index so the real one is untouched.
working_tree_id() {
  local index
  index=$(mktemp)
  cp "$(git rev-parse --git-path index)" "$index" 2>/dev/null || rm -f "$index"
  GIT_INDEX_FILE=$index git add -A
  GIT_INDEX_FILE=$index git write-tree
  rm -f "$index"
}

case $action in
  save)
    if git rev-parse -q --verify "$ref" >/dev/null; then
      echo "$ref already exists. Rounds are never overwritten; save under the next round number." >&2
      exit 1
    fi
    tree=$(working_tree_id)
    commit=$(git commit-tree "$tree" -p HEAD -m "design-critique $topic round $round")
    git update-ref "$ref" "$commit"
    echo "saved $ref"
    ;;
  restore)
    if ! git rev-parse -q --verify "$ref^{commit}" >/dev/null; then
      echo "No snapshot named $ref." >&2
      exit 1
    fi
    current=$(working_tree_id)
    saved=false
    while read -r tree; do
      [ "$tree" = "$current" ] && saved=true
    done < <(git for-each-ref --format='%(tree)' "$prefix/")
    if [ "$saved" != true ]; then
      echo "The working tree has changes that no round snapshot holds. Save them as a round first." >&2
      exit 1
    fi
    # Delete files the target round doesn't have, then write every file from it.
    git diff --name-only -z --diff-filter=D "$current" "$ref" | xargs -0 -r rm -f --
    git restore --source="$ref" --worktree -- .
    echo "restored $ref"
    ;;
  *)
    usage
    ;;
esac
