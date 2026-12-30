# Keeps tmux sessions in step with worktrees.
#
#   wt-session start WORKTREE [LAYOUT]   detached session, laid out by tmux-layout
#   wt-session stop WORKTREE             kills every session rooted there
#
# start does nothing when WT_NO_SESSION is set, as `wt-clone -S` does.
#
# tmux rather than sesh, which can only create a session by switching to it. The
# picker still lists these: sesh reads live tmux sessions.

# The name terminal/sesh/worktrees.sh gives the same worktree, or the picker
# would offer it twice.
session_name() {
  local common container repo name
  common=$(git -C "$1" rev-parse --path-format=absolute --git-common-dir)
  case $common in
    */.bare | */.git) container=${common%/*} ;;
    *) container=$common ;;
  esac
  repo=${container##*/}
  repo=${repo%.git}
  if [[ $1 == "$container"/* ]]; then
    name=$repo/${1#"$container"/}
  else
    name=$repo/${1##*/}
  fi
  # tmux rejects . and : in session names.
  name=${name//./_}
  printf '%s' "${name//:/_}"
}

action=$1
worktree=$2
layout=${3:-}

case $action in
  start)
    [[ -n ${WT_NO_SESSION:-} ]] && exit 0
    name=$(session_name "$worktree")
    tmux has-session -t "=$name" 2>/dev/null && exit 0
    pane=$(tmux new-session -d -P -F '#{pane_id}' -s "$name" -c "$worktree")
    if [[ -n $layout ]]; then
      tmux send-keys -t "$pane" "tmux-layout $layout" Enter
    fi
    ;;
  stop)
    tmux list-sessions -F '#{session_id} #{session_path}' 2>/dev/null |
      while read -r id path; do
        [[ $path == "$worktree" ]] || continue
        # Move anyone attached to another session instead of detaching them.
        tmux set-option -t "$id" detach-on-destroy off
        tmux kill-session -t "$id"
      done || true
    ;;
  *)
    echo "usage: wt-session start WORKTREE [LAYOUT] | stop WORKTREE" >&2
    exit 2
    ;;
esac
