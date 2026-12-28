# Deletes local branches whose changes are already in the default branch.
#
#   git cleanup
#
# `git branch --merged` alone misses squash merges: the squashed commit is a new
# one, so the branch's own commits never appear in the default branch. For those,
# squash the branch the same way and ask `git cherry` whether that patch is there.
#
# Kept: the current branch, any branch checked out in a worktree, and anything
# with changes the default branch lacks. git prints each deleted branch's commit,
# so `git branch NAME COMMIT` brings one back.

git fetch --quiet --prune || echo "git cleanup: fetch failed, using what is here" >&2

base=$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD || true)
if [[ -z $base ]]; then
  for name in origin/main origin/master main master; do
    if git rev-parse --quiet --verify "$name^{commit}" >/dev/null; then
      base=$name
      break
    fi
  done
fi
if [[ -z $base ]]; then
  echo "git cleanup: no default branch found" >&2
  exit 1
fi

is_merged() {
  local branch=$1 fork squashed
  git merge-base --is-ancestor "$branch" "$base" && return 0
  fork=$(git merge-base "$base" "$branch") || return 1
  squashed=$(git commit-tree "$branch^{tree}" -p "$fork" -m squashed) || return 1
  [[ $(git cherry "$base" "$squashed") == "- "* ]]
}

while IFS=$'\t' read -r branch worktree; do
  [[ -z $worktree ]] || continue
  case $branch in
    main | master | develop | "${base#origin/}") continue ;;
  esac
  if is_merged "refs/heads/$branch"; then
    git branch -D -- "$branch"
  fi
done < <(git for-each-ref --format='%(refname:lstrip=2)%09%(worktreepath)' refs/heads)
