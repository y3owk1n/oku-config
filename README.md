# oku config

This repo describes my machines for [oku](https://github.com/y3owk1n/oku). It
holds my packages, desktop apps, dotfiles, macOS settings, theme, and encrypted
SSH key. I use it on a Mac every day. It also sets up Debian, Ubuntu, and Fedora.

The config contains my name, my host name, and a secret that only my key can
open. Copy the parts you like, but do not sync the whole repo.

- [Set up a new machine](docs/new-machine.md)
- [Make a change](docs/make-a-change.md)
- [Guide for AI agents](AGENTS.md)

## Commands

| Command | What it does |
|---|---|
| `oku sync --dry-run` | Shows what a sync would change |
| `oku sync` | Applies the lists and the files |
| `oku outdated` | Lists the packages that have a newer version |
| `oku update` | Installs the newer versions and rewrites `oku.lock` |
| `oku rollback` | Goes back one generation |
| `oku doctor` | Checks the setup |

Tailscale and the Karabiner driver need administrator rights. Add `--system` to
`oku sync` or `oku update` to include them.

oku updates the apps, so their own updates are off. Discord has no setting for
that and still updates itself.

## Layout

| Path | What it holds |
|---|---|
| `oku.toml` | The included lists, runtimes, variables, theme colours, and `[env]` |
| `oku.lock` | The version and hash of every download. Only oku writes this file |
| `config.toml` | The settings of oku itself |
| `lists/packages.toml` | The packages, apps, and fonts that more than one OS gets |
| `lists/files.toml` | The config files that more than one OS gets, and the SSH key |
| `lists/ai.toml` | The agent skills, the agent instructions, and the Claude Code settings |
| `lists/darwin.toml` | What only macOS gets |
| `lists/macos.toml` | The settings of macOS itself |
| `lists/macos-apps.toml` | The settings of single macOS apps |
| `lists/linux.toml` | What only Linux gets |
| `lists/windows.toml` | What only Windows gets |
| `packages/` | My package manifests |
| `files/` | The config files and templates that the lists place |
| `files/ublock/` | A backup of my uBlock Origin settings, which oku does not place |
| `secrets/` | My SSH key, encrypted with sops |
| `bootstrap/` | One script for macOS and one for Linux, for the steps that oku cannot do |
| `docs/` | The guides |
