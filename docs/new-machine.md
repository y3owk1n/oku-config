# Set up a new machine

You need the age key from another machine. The first sync downloads about 9 GB
and builds some packages from source, so it takes a while.

## Install oku and clone the repo

1. On a Mac, install the Command Line Tools:

   ```sh
   xcode-select --install
   ```

2. Install oku. This config needs oku 0.20.0. Until that release is out, install
   the nightly build:

   ```sh
   curl -fsSL https://raw.githubusercontent.com/y3owk1n/oku/main/install.sh | OKU_VERSION=nightly sh
   ```

3. Add the line that the installer prints to the startup file of your shell. Then
   open a new shell.

4. Copy the age key to `~/.config/sops/age/keys.txt`, and let only your user read
   it. Without the key, the sync stops before it changes anything.

   ```sh
   chmod 600 ~/.config/sops/age/keys.txt
   ```

5. Clone the repo over https, because the machine has no SSH key yet:

   ```sh
   git clone https://github.com/y3owk1n/oku-config ~/.config/oku
   ```

6. Set a GitHub token that has no scopes. Without a token, the rate limit of
   GitHub can stop the sync.

   ```sh
   export GITHUB_TOKEN=<token>
   ```

Continue with [macOS](#set-up-macos) or [Linux](#set-up-linux).

## Set up macOS

1. Check what the sync would do. `--yes` approves the commands that the manifests
   run.

   ```sh
   oku sync --dry-run --yes
   ```

2. Apply the config:

   ```sh
   oku sync --yes
   ```

3. Install Tailscale and the Karabiner driver, which need your password:

   ```sh
   oku sync --system
   ```

4. Set `HOST_NAME` and `TIME_ZONE` at the top of `bootstrap/macos.sh`.

5. Run the script. It asks before each step that needs root, such as the
   firewall, Touch ID for `sudo`, and fish as the login shell.

   ```sh
   sh ~/.config/oku/bootstrap/macos.sh
   ```

6. Open Tailscale, approve its extension, and sign in.

7. Grant Accessibility to mimi, neru, and skhd when macOS asks.

8. Load the keys and actions of Rex, which it reads only on a reload:

   ```sh
   rex config reload
   ```

9. [Import the theme into Rex](#import-the-theme-into-rex).

10. [Sign in and build the bat cache](#sign-in-and-build-the-bat-cache).

### Import the theme into Rex

Rex keeps its own copy of the theme, so you import it after each change.

1. Import the theme:

   ```sh
   rex do client.theme.import path=$HOME/.config/rex/themes/stylix
   ```

2. In Rex, open **Settings > Themes** and pick `stylix` as the **Dark** theme.

## Set up Linux

I built and ran this config on Debian 12 and Fedora 44, both on arm64. neru is
the exception, because Debian 12 is too old for it. I have not tested Arch.

1. Install the system packages that the builds need. The script knows `apt`,
   `dnf`, and `pacman`.

   ```sh
   sh ~/.config/oku/bootstrap/linux.sh
   ```

2. If the script says that neru cannot build, move the `neru` line from
   `lists/packages.toml` to `lists/darwin.toml`.

3. Check what the sync would do:

   ```sh
   oku sync --dry-run --yes
   ```

4. Apply the config:

   ```sh
   oku sync --yes
   ```

5. Run `bootstrap/linux.sh` again. The script now finds fish and makes it the
   login shell.

6. Install the service of neru. oku does not run neru on Linux, because neru has
   to wait for the graphical session.

   ```sh
   neru services install
   ```

7. [Sign in and build the bat cache](#sign-in-and-build-the-bat-cache).

`oku.lock` pins the Linux downloads too, so the machine gets the same versions as
the Mac.

Some programs have limits on Linux:

- neru needs Debian 13, Ubuntu 24.04, or Fedora.
- niwa needs `/dev/kvm`. A virtual machine has it only with nested virtualization.
- tree-sitter needs glibc 2.39, which Debian 13 and Ubuntu 24.04 have.
- atuin runs as a service only on a machine that uses systemd.

## Sign in and build the bat cache

```sh
bat cache --build
gh auth login
atuin login
```
