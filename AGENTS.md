# Agent guide

This guide is for any AI agent that works on this repo. `CLAUDE.md` is a symlink
to this file, so edit this one.

This repo is the live [oku](https://github.com/y3owk1n/oku) config of the machine
you are on. `README.md` says what each file holds. `docs/make-a-change.md` says
where a new package, config file, or setting goes. For oku itself, read
<https://github.com/y3owk1n/oku/tree/main/docs>.

## Know what an edit does

- A file that a list places with `link` is live as soon as you save it. A mistake
  there can break the shell, the keyboard, or the window manager, so check the
  syntax right after the edit.
- Every other edit waits for a command. Run `oku sync --dry-run` and read what
  would change before you apply it.
- **After any edit in `packages/`, even of a comment, oku installs or builds the
  package again.** Finish all the edits first, then update once.
- Only oku writes `oku.lock`. Change the lock with oku commands.

## Update a manifest

1. Run `oku manifest lint packages/<name>.toml`.
2. Run `oku sync --dry-run`. oku stops and prints one `oku update` command. The
   command names every package that has to update together, including the packages
   that use a changed dependency or runtime.
3. Read the commands in the changed manifests. Outside a terminal, oku runs them
   only when you pass `--yes`.
4. Run the `oku update` command with `--dry-run`. oku builds the packages and
   switches nothing. Read the versions, because `oku update` also takes newer
   ones.
5. Run the `oku update` command without `--dry-run`. If it updates Rex, start the
   command with `nohup`, because you may be running inside Rex.

## Leave these to the user

- Give the user the command for `oku sync --system` and for the scripts in
  `bootstrap/`. They ask for a password.
- Ask the user to quit an app. Safari has to be closed before a sync that changes
  its settings.

## Protect the secrets

The repo is public. Put a secret in `secrets/secrets.yaml` with `sops`. Search the
diff for tokens and keys before you push. Leave the age key, the SSH key, and
`~/.config/gh/hosts.yml` unread.

## Follow the conventions

- Put an entry that only one OS gets in the list of that OS, without a `when`.
- When you remove a key from `files/claude/settings.json`, oku restores the value
  from before oku. If the key has to go, delete it from `~/.claude/settings.json`
  too.
- Write `\{{` in a `.tmpl` file to get two literal braces.
- `files/mimi/tiling/` holds changed copies of `examples/tiling/` in the mimi repo.
  Keep the diff between the two small.
- Write a comment only for a reason or a trap that the code does not show.
- Write commit subjects as lowercase conventional commits. Give each commit one
  concern, and do not credit an agent.

## Check your work

`oku doctor` finds no problems, and `oku sync --dry-run --exit-code` exits with 0.
Exit code 2 means that a change still waits for a sync.

Run the check for each kind of file you touched:

| Files | Check |
|---|---|
| `packages/` | `oku manifest lint packages/*.toml` |
| `files/rex/` | `rex config check` |
| `files/kanata/` | `kanata --check --cfg files/kanata/config.kbd` |
| `files/fish/` | `fish -n <file>` |
| `bootstrap/` | `sh -n <file>` |
| `files/skills/` | The checks in `files/skills/writing-for-agents/CHECKS.md` |
