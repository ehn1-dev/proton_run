#!/usr/bin/env bash
#
# Symlink `proton` onto your PATH and (optionally) install bash completion.
#
#   ./install.sh                 # -> ~/.local/bin/proton
#   PREFIX=~/bin ./install.sh    # -> ~/bin/proton
#   ./install.sh --uninstall

set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
src=$here/bin/proton
bindir=${PREFIX:-$HOME/.local/bin}
dest=$bindir/proton

comp_src=$here/completions/proton.bash
comp_dir=${XDG_DATA_HOME:-$HOME/.local/share}/bash-completion/completions
comp_dest=$comp_dir/proton

if [[ ${1:-} == --uninstall ]]; then
	[[ -L $dest ]] && { rm -v "$dest"; }
	[[ -L $comp_dest ]] && { rm -v "$comp_dest"; }
	exit 0
fi

mkdir -p "$bindir" "$comp_dir"
ln -sfn "$src" "$dest"
ln -sfn "$comp_src" "$comp_dest"
chmod +x "$src"

printf 'installed: %s -> %s\n' "$dest" "$src"
printf 'installed: %s -> %s\n' "$comp_dest" "$comp_src"

case ":$PATH:" in
	*":$bindir:"*) ;;
	*) printf '\nnote: %s is not on your PATH. Add this to your shell rc:\n  export PATH="%s:$PATH"\n' "$bindir" "$bindir" ;;
esac
