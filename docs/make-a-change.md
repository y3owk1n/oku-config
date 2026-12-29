# Make a change

## Apply an edit

The file you edit decides how the edit goes live.

| You edit | You run |
|---|---|
| A file that a list places with `link`, such as the nvim, fish, or kanata config | Nothing. The edit is live at once |
| A file in `files/rex/` | `rex config check`, then `rex config reload` |
| A list, a `.tmpl` file, or `files/claude/settings.json` | `oku sync` |
| A manifest in `packages/` | `oku update <name>` |

After any edit of a manifest, even of a comment, oku installs or builds that
package again. `oku update` also takes a newer version when one exists.

## Add a package

1. Run `oku add github:owner/repo`. oku writes the package to `oku.toml`.
2. Move the new line to `lists/packages.toml`. If only macOS gets the package,
   move the line to `lists/darwin.toml`.
3. Run `oku sync`.

If oku cannot work out the package from its releases, write
`packages/<name>.toml` and add that file to the list.

## Add a config file

1. Put the file in `files/<program>/`.
2. Add an entry to `lists/files.toml`. If only one OS gets the file, add the
   entry to the list of that OS.
3. Run `oku sync`.

The entry takes one of these keys:

- `link` places a symlink to the file in this repo.
- `render` fills in the variables of a `.tmpl` file. If a value differs by OS,
  set it under `[vars]` in the list of each OS, as `neru-shell` does.
- `merge` sets some keys of a JSON file and leaves the other keys alone.

## Add a macOS setting

1. Run `defaults read-type <domain> <key>` to see the type of the value.
2. Add the key under its domain in `lists/macos.toml`. If the setting belongs to
   one app, use `lists/macos-apps.toml`. Write a float with a decimal point, such
   as `3.0`.
3. If you changed a Safari setting, quit Safari. Safari writes its own values
   when it quits. The terminal also needs Full Disk Access.
4. Run `oku sync`.

## Change the theme

1. Edit the colours under `[vars.theme]` in `oku.toml`.
2. Run `oku sync` to render every themed config again.
3. Run `bat cache --build`.
4. [Import the theme into Rex](new-machine.md#import-the-theme-into-rex).
5. Restart the terminal.

## Add a skill

Follow the steps in [`add-skill`](../files/skills/add-skill/SKILL.md).

## Add a secret

1. Run `sops secrets/secrets.yaml` and add the value.
2. Name the value in a `secret` entry, as `lists/files.toml` does for the SSH key.
3. Run `oku sync`.
