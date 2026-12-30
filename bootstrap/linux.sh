#!/bin/sh
# What a Linux machine needs before the first `oku sync`, because about thirty
# packages build from source with the system's compiler and libraries.
#
#     sh ~/.config/oku/bootstrap/linux.sh
#
# Run it as your own user, and again after the first sync, which makes fish the
# login shell. It is safe to run again. The apt and dnf lists were proven with a
# full build on Debian 12 and Fedora 44, arm64. The pacman list was never run.
#
# Debian 12 and Ubuntu 22.04 have no libei, so neru cannot build there. Move its
# line from lists/packages.toml to lists/darwin.toml on such a machine.
#
# fuse is for the AppImage of ghostty. The ssh client is for
# files/git/config.tmpl, which sends every github.com URL through ssh.

set -eu

NERU=
SUDO=sudo
[ "$(id -u)" -eq 0 ] && SUDO=

if command -v apt-get >/dev/null 2>&1; then
	$SUDO apt-get update
	$SUDO apt-get install -y --no-install-recommends \
		build-essential pkg-config git curl ca-certificates xz-utils unzip bzip2 file python3 gperf \
		zlib1g-dev libbz2-dev libexpat1-dev openssh-client libfuse2t64
	$SUDO apt-get install -y --no-install-recommends \
		libcairo2-dev libwayland-dev libx11-dev libxtst-dev libxrandr-dev libxrender-dev \
		libxext-dev libxfixes-dev libxkbcommon-dev libei-dev liboeffis-dev libfontconfig-dev \
		libtesseract-dev tesseract-ocr-eng libpipewire-0.3-dev wayland-protocols fonts-dejavu-core ||
		NERU="this release has no libei, which Debian 13 and Ubuntu 24.04 have"
elif command -v dnf >/dev/null 2>&1; then
	$SUDO dnf install -y \
		gcc gcc-c++ make pkgconf-pkg-config git curl ca-certificates xz unzip bzip2 file python3 gperf \
		zlib-devel bzip2-devel expat-devel openssh-clients fuse fuse-libs \
		tar gzip diffutils findutils which perl-core \
		cairo-devel wayland-devel libX11-devel libXtst-devel libXrandr-devel libXrender-devel \
		libXext-devel libXfixes-devel libxkbcommon-devel libei-devel liboeffis-devel fontconfig-devel \
		tesseract-devel tesseract-langpack-eng pipewire-devel wayland-protocols-devel \
		dejavu-sans-fonts
elif command -v pacman >/dev/null 2>&1; then
	$SUDO pacman -S --needed --noconfirm \
		base-devel git curl ca-certificates xz unzip bzip2 file python gperf \
		zlib expat openssh fuse2 \
		cairo wayland libx11 libxtst libxrandr libxrender libxext libxfixes libxkbcommon libei \
		fontconfig tesseract tesseract-data-eng libpipewire wayland-protocols ttf-dejavu
else
	echo "no apt-get, dnf or pacman here. Install a C and C++ compiler, make, pkg-config," >&2
	echo "git, curl, xz, unzip, bzip2, file, python3, gperf, an ssh client, and" >&2
	echo "the headers of zlib, bzip2 and expat." >&2
	exit 1
fi

if [ -n "$NERU" ]; then
	echo
	echo "neru cannot build here: $NERU."
	echo "Move its line from lists/packages.toml to lists/darwin.toml on this machine."
fi

# niwa runs its machines with KVM, which most distributions give to one group only.
if [ -e /dev/kvm ] && [ ! -w /dev/kvm ] && getent group kvm >/dev/null; then
	$SUDO usermod -aG kvm "$(id -un)"
	echo
	echo "niwa: you are in the group kvm from the next login"
fi

# chsh refuses a path that goes through a symlink, and oku's fish is one. So a
# script in /usr/local/bin execs it, and that script is the login shell.
OKU_FISH="$HOME/.local/share/oku/profiles/global/current/bin/fish"
LOGIN_FISH=/usr/local/bin/oku-fish
login_shell=$(getent passwd "$(id -un)" | cut -d: -f7)

echo
if [ ! -x "$OKU_FISH" ]; then
	echo "login shell: $OKU_FISH does not exist yet. Run 'oku sync --yes', then this script again."
elif [ "$login_shell" = "$LOGIN_FISH" ]; then
	echo "login shell: already $LOGIN_FISH"
else
	echo "login shell: now $login_shell"
	printf '#!/bin/sh\nexec "$HOME/.local/share/oku/profiles/global/current/bin/fish" "$@"\n' |
		$SUDO tee "$LOGIN_FISH" >/dev/null
	$SUDO chmod 755 "$LOGIN_FISH"
	grep -qxF "$LOGIN_FISH" /etc/shells || printf '%s\n' "$LOGIN_FISH" | $SUDO tee -a /etc/shells >/dev/null
	# chsh refuses to change away from a shell that /etc/shells does not list.
	if grep -qxF "$login_shell" /etc/shells; then
		chsh -s "$LOGIN_FISH"
	else
		$SUDO usermod -s "$LOGIN_FISH" "$(id -un)"
	fi && echo "login shell: $LOGIN_FISH, from the next login"
fi

echo
echo "done. Next: copy the age key, clone the config and run 'oku sync --yes'."
