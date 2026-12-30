# Clones a repo as a bare one with a worktree per branch.
#
#   wt-clone [-S] [-b BRANCH] URL [DIR]
#
#   -S              no tmux session for the new worktrees
#
#   DIR/.git        the bare repo
#   DIR/<default>   worktree for the default branch, home of the .env files
#   DIR/<BRANCH>    worktree for BRANCH, created off the default if it is new
#
# Not `git clone --bare`: that makes a local branch of every remote one, and
# leaves out the fetch refspec, so nothing would track origin.

usage() {
  echo "usage: wt-clone [-S] [-b BRANCH] URL [DIR]" >&2
  exit 2
}

branch=
while getopts Sb: opt; do
  case $opt in
    b) branch=$OPTARG ;;
    # Read by wt-session. Not `wt --no-hooks`, which would skip the .env links.
    S) export WT_NO_SESSION=1 ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))
[[ $# -eq 1 || $# -eq 2 ]] || usage

url=${1%/}
# Last component of either URL form: https://host/a/b.git or git@host:b.git.
dir=${url##*[:/]}
dir=${2:-${dir%.git}}

if [[ -e $dir ]]; then
  echo "wt-clone: $dir already exists" >&2
  exit 1
fi
# A local path has to survive being used from inside DIR.
[[ -d $url ]] && url=$(realpath "$url")

# Until the clone has worked there is nothing in DIR worth keeping.
trap 'rm -rf "$dir"' EXIT
git init --quiet --bare "$dir/.git"
git -C "$dir/.git" remote add origin "$url"
git -C "$dir/.git" fetch --quiet origin
git -C "$dir/.git" remote set-head origin --auto >/dev/null
default=$(git -C "$dir/.git" symbolic-ref --short refs/remotes/origin/HEAD)
default=${default#origin/}
git -C "$dir/.git" symbolic-ref HEAD "refs/heads/$default"
trap - EXIT

wt -C "$dir" switch --no-cd "$default"
if [[ -n $branch && $branch != "$default" ]]; then
  if git -C "$dir/.git" show-ref --quiet --verify "refs/remotes/origin/$branch"; then
    wt -C "$dir" switch --no-cd "$branch"
  else
    wt -C "$dir" switch --no-cd --create "$branch"
  fi
fi
