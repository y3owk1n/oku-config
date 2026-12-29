#!/bin/sh
# What a new Mac needs as root, which oku does not do. Run it once by hand, as
# your own user, not with sudo:
#
#     sh ~/.config/oku/bootstrap/macos.sh
#
# It asks before each group, and every group is safe to run again.

set -eu

HOST_NAME="Kyles-MacBook-Air"
TIME_ZONE="Asia/Kuala_Lumpur"
MAXFILES="524288"
MAXPROC="2048"

KARABINER_APP="/Applications/.Karabiner-VirtualHIDDevice-Manager.app"
KARABINER_BIN="${KARABINER_APP}/Contents/MacOS/Karabiner-VirtualHIDDevice-Manager"

OKU_FISH="${HOME}/.local/share/oku/profiles/global/current/bin/fish"
AGE_KEY="${HOME}/.config/sops/age/keys.txt"
FIREWALL="/usr/libexec/ApplicationFirewall/socketfilterfw"

say() { printf '%s\n' "$*"; }

group() {
    say ""
    say "== $* =="
}

# Reads the terminal, so it works when the script is piped in too.
ask() {
    printf '%s [y/N] ' "$1"
    read -r answer </dev/tty || answer=""
    case "$answer" in
        y | Y | yes | YES) return 0 ;;
        *) return 1 ;;
    esac
}

run() {
    say "  + $*"
    "$@"
}

if [ "$(uname -s)" != "Darwin" ]; then
    say "This script is for macOS only." >&2
    exit 1
fi

if [ "$(id -u)" -eq 0 ]; then
    say "Run this as your own user, not as root. It calls sudo where needed." >&2
    exit 1
fi

group "Age key for secrets (check only)"
if [ -s "$AGE_KEY" ]; then
    say "Found $AGE_KEY"
    mode=$(stat -f '%Lp' "$AGE_KEY")
    if [ "$mode" != "600" ] && [ "$mode" != "400" ]; then
        say "WARNING: its mode is $mode. Run: chmod 600 $AGE_KEY"
    fi
else
    say "WARNING: $AGE_KEY is missing or empty."
    say "Place it by hand BEFORE the first 'oku sync':"
    say "    mkdir -p ${HOME}/.config/sops/age && chmod 700 ${HOME}/.config/sops/age"
    say "    (copy keys.txt there) && chmod 600 $AGE_KEY"
    say "Without it the secrets of the list cannot be placed."
fi

group "Computer name and host name"
say "Now:  ComputerName=$(scutil --get ComputerName 2>/dev/null || echo unset)" \
    "HostName=$(scutil --get HostName 2>/dev/null || echo unset)" \
    "LocalHostName=$(scutil --get LocalHostName 2>/dev/null || echo unset)"
say "Will set all three to: $HOST_NAME"
if ask "Set the names?"; then
    run sudo scutil --set ComputerName "$HOST_NAME"
    run sudo scutil --set HostName "$HOST_NAME"
    run sudo scutil --set LocalHostName "$HOST_NAME"
fi

group "Application firewall"
say "Will: turn the firewall on, not block all incoming, turn stealth mode on,"
say "      allow built-in signed software, allow downloaded signed software."
if ask "Set the firewall?"; then
    run sudo "$FIREWALL" --setglobalstate on
    run sudo "$FIREWALL" --setblockall off
    run sudo "$FIREWALL" --setallowsigned on
    run sudo "$FIREWALL" --setallowsignedapp on
    run sudo "$FIREWALL" --setstealthmode on
fi

# systemsetup can print "Error:-99 File:... InternetServices" lines, which are
# noise. A fixed zone only holds when "Set time zone automatically" is off in
# System Settings > General > Date & Time.

group "Time zone"
current_zone=$(readlink /etc/localtime 2>/dev/null | sed 's|.*/zoneinfo/||')
say "Now: ${current_zone:-unknown}. Will set: $TIME_ZONE"
if [ "$current_zone" = "$TIME_ZONE" ]; then
    say "Already set, nothing to do."
elif ask "Set the time zone?"; then
    run sudo /usr/sbin/systemsetup -settimezone "$TIME_ZONE" || true
    new_zone=$(readlink /etc/localtime 2>/dev/null | sed 's|.*/zoneinfo/||')
    if [ "$new_zone" = "$TIME_ZONE" ]; then
        say "Time zone is now $new_zone."
    else
        say "WARNING: the time zone is still ${new_zone:-unknown}." >&2
        say "Set it in System Settings > General > Date & Time." >&2
    fi
fi

# softwareupdated and the App Store read this copy, not the one in user scope that
# lists/macos.toml sets.

group "Login window, Software Update and App Store (system scope)"
say "Will write, as root:"
say "  com.apple.loginwindow    DisableConsoleAccess=true GuestEnabled=false SHOWFULLNAME=false"
say "  com.apple.SoftwareUpdate AutomaticCheckEnabled=true ScheduleFrequency=1"
say "                           AutomaticDownload=1 CriticalUpdateInstall=1"
say "  com.apple.commerce       AutoUpdate=true"
if ask "Write these settings?"; then
    lw="/Library/Preferences/com.apple.loginwindow"
    run sudo defaults write "$lw" DisableConsoleAccess -bool true
    run sudo defaults write "$lw" GuestEnabled -bool false
    run sudo defaults write "$lw" SHOWFULLNAME -bool false

    su="/Library/Preferences/com.apple.SoftwareUpdate"
    run sudo defaults write "$su" AutomaticCheckEnabled -bool true
    run sudo defaults write "$su" ScheduleFrequency -int 1
    run sudo defaults write "$su" AutomaticDownload -int 1
    run sudo defaults write "$su" CriticalUpdateInstall -int 1

    run sudo defaults write /Library/Preferences/com.apple.commerce AutoUpdate -bool true
fi

# %01 mutes the chime, %00 turns it on.

group "Startup chime off"
say "Now: $(nvram StartupMute 2>/dev/null || echo 'StartupMute is unset')"
if ask "Mute the startup chime?"; then
    run sudo nvram StartupMute=%01
fi

# NOTE on maxproc: a MacBook Air showed 5333 8000 although the daemon asked for
# 2048, so macOS did not take it, and 2048 would be lower than the stock value.
# Look at your own numbers below before you say yes to it.

write_limit_daemon() {
    label=$1
    resource=$2
    value=$3
    plist="/Library/LaunchDaemons/${label}.plist"
    tmp=$(mktemp)
    cat >"$tmp" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key>
	<string>${label}</string>
	<key>ProgramArguments</key>
	<array>
		<string>/bin/launchctl</string>
		<string>limit</string>
		<string>${resource}</string>
		<string>${value}</string>
		<string>${value}</string>
	</array>
	<key>RunAtLoad</key>
	<true/>
	<key>ServiceIPC</key>
	<false/>
</dict>
</plist>
EOF
    plutil -lint "$tmp" >/dev/null
    # A launch daemon must belong to root:wheel with mode 644, or launchd refuses it.
    run sudo install -o root -g wheel -m 644 "$tmp" "$plist"
    rm -f "$tmp"
    # Unload an older copy first, so that a second run does not fail.
    sudo launchctl bootout "system/${label}" 2>/dev/null || true
    run sudo launchctl bootstrap system "$plist"
}

group "Launch daemon: maxfiles $MAXFILES"
say "Now: $(launchctl limit maxfiles)"
if ask "Install /Library/LaunchDaemons/limits.maxfile.plist and load it?"; then
    write_limit_daemon limits.maxfile maxfiles "$MAXFILES"
fi

group "Launch daemon: maxproc $MAXPROC"
say "Now: $(launchctl limit maxproc)"
say "Read the note about maxproc in this script first."
if ask "Install /Library/LaunchDaemons/limits.maxproc.plist and load it?"; then
    write_limit_daemon limits.maxproc maxproc "$MAXPROC"
fi

# This replaces the whole file, which survives macOS updates.

group "Touch ID for sudo (/etc/pam.d/sudo_local)"
if [ -f /etc/pam.d/sudo_local ]; then
    say "Now:"
    sed 's/^/    /' /etc/pam.d/sudo_local
else
    say "Now: no /etc/pam.d/sudo_local"
fi
say "Will replace it with one line: auth sufficient pam_tid.so"
if ! grep -q 'sudo_local' /etc/pam.d/sudo 2>/dev/null; then
    say "WARNING: /etc/pam.d/sudo does not include sudo_local (macOS older than 14?)."
    say "         The file will be written, but sudo will not read it."
fi
if ask "Write /etc/pam.d/sudo_local?"; then
    tmp=$(mktemp)
    cat >"$tmp" <<'EOF'
# sudo_local: local config file which survives system update and is included for sudo
# Written by ~/.config/oku/bootstrap/macos.sh
auth       sufficient     pam_tid.so
EOF
    run sudo install -o root -g wheel -m 444 "$tmp" /etc/pam.d/sudo_local
    rm -f "$tmp"
fi

# chsh only takes a shell from /etc/shells. The path goes through oku's "current"
# link, so it stays valid when oku updates fish.

group "Login shell: fish from oku"
if [ ! -x "$OKU_FISH" ]; then
    say "Skipped: $OKU_FISH does not exist yet."
    say "Run 'oku sync' first, then run this script again for this group."
else
    login_shell=$(dscl . -read "/Users/$(id -un)" UserShell 2>/dev/null | sed 's/^UserShell: //')
    say "Now: ${login_shell:-unknown}. Will set: $OKU_FISH"
    if [ "$login_shell" = "$OKU_FISH" ] && grep -qxF "$OKU_FISH" /etc/shells; then
        say "Already set, nothing to do."
    elif ask "Add it to /etc/shells and make it the login shell?"; then
        if grep -qxF "$OKU_FISH" /etc/shells; then
            say "  /etc/shells already lists it."
        else
            say "  + append $OKU_FISH to /etc/shells"
            printf '%s\n' "$OKU_FISH" | sudo tee -a /etc/shells >/dev/null
        fi
        # chsh asks for YOUR password, it is not run through sudo.
        run chsh -s "$OKU_FISH"
    fi
fi

# oku installs the driver, but only you can turn it on.

group "Karabiner DriverKit VirtualHIDDevice"
if [ ! -f "$KARABINER_BIN" ]; then
    say "The Manager app is missing. Run \`oku sync --system\` first."
elif /usr/bin/systemextensionsctl list | grep -q 'org.pqrs.Karabiner-DriverKit-VirtualHIDDevice.*\[activated enabled\]'; then
    say "The driver is on."
elif ask "Turn the driver on?"; then
    run sudo "$KARABINER_BIN" activate
    say "Now allow the driver extension in System Settings when macOS asks."
fi

# To remove Tailscale, first run `tailscale configure sysext deactivate`, or oku
# refuses to delete the app.

group "Tailscale (advice only)"
say "Open Tailscale from /Applications once, approve its extension and sign in."
if [ -f /Library/LaunchDaemons/com.tailscale.tailscaled.plist ]; then
    say "NOTE: a tailscaled daemon is installed too"
    say "      (/Library/LaunchDaemons/com.tailscale.tailscaled.plist)."
    say "      Remove it, two Tailscale daemons on one Mac fight over the network."
fi

say ""
say "Done. Log out and in again for the login window, shell and limit changes."
