#!/usr/bin/env bash
#
# Safe to run more than once.

set -euo pipefail

DOTFILES="$HOME/.dotfiles"

if ! command -v brew >/dev/null && [ -x /opt/homebrew/bin/brew ]; then
	eval "$(/opt/homebrew/bin/brew shellenv)"
fi

if ! command -v brew >/dev/null; then
	echo 'Homebrew is required, install it first: https://brew.sh' >&2
	exit 1
fi

if ! [ -d "$DOTFILES" ]; then
	echo 'Cloning repository'
	git clone https://github.com/renan/dotfiles.git "$DOTFILES"
fi

echo 'Installing packages'
# Homebrew refuses formulae from third-party taps until they are trusted.
brew trust --formula azure/kubelogin/kubelogin
brew trust --formula johanhaleby/kubetail/kubetail
brew bundle --file "$DOTFILES/Brewfile"

# kubectl needs this gcloud component to reach GKE clusters.
gcloud components install gke-gcloud-auth-plugin --quiet

# Symlink $1 to $2, keeping one backup of any real file that was there.
link () {
	local source="$1" target="$2"
	if [ -e "$target" ] && ! [ -L "$target" ] && ! [ -e "$target.bak" ]; then
		echo "- Backing up $target to $target.bak"
		mv "$target" "$target.bak"
	fi
	echo "- Linking $target"
	ln -sfn "$source" "$target"
}

echo 'Installing config files'
link "$DOTFILES/git/config" "$HOME/.gitconfig"
link "$DOTFILES/vim/profile" "$HOME/.vimrc"
link "$DOTFILES/zsh/profile" "$HOME/.zshrc"

if ! [ -d "$HOME/.oh-my-zsh" ]; then
	echo 'Cloning oh-my-zsh'
	git clone https://github.com/ohmyzsh/ohmyzsh "$HOME/.oh-my-zsh"
fi

echo 'Done, open a new terminal.'
