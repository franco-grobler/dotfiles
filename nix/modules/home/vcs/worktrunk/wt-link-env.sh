# Symlinks the primary worktree's .env* files into a new worktree.
#
#   wt-link-env PRIMARY WORKTREE
#
# Only gitignored files: a tracked .envrc or .env.example is checked out already,
# and replacing it with a link would leave the new worktree dirty, which
# `wt remove` refuses to delete. Anything already there is left alone.

src=$1
dst=$2
[[ -d $src && $src != "$dst" ]] || exit 0

# --directory keeps git out of wholly ignored directories (node_modules, .direnv).
git -C "$src" ls-files -z --others --ignored --exclude-standard --directory |
  while IFS= read -r -d '' file; do
    [[ ${file##*/} == .env* && -f $src/$file ]] || continue
    [[ -e $dst/$file || -L $dst/$file ]] && continue
    mkdir -p "$(dirname "$dst/$file")"
    ln -s "$src/$file" "$dst/$file"
    echo "linked $file"
  done
