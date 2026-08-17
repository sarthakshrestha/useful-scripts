# AI setup guide for useful-scripts

> **For developers:** clone this repo, then paste the contents of this file
> into your AI coding assistant (Claude Code, Cursor, etc.) with the repo as
> the working directory, and ask it to follow the instructions below. It
> will install and configure `generate-tasks` and `gacm` for you.
>
> **For the AI assistant:** you are being asked to install and configure the
> two CLI tools in this repo (`generate-tasks` and `gacm`) for the developer
> running you. Work through the steps below in order. Each step is a
> concrete action — run the commands, inspect their output, and adapt based
> on what you find (e.g. skip steps that are already done, ask the developer
> when a choice is genuinely theirs to make). Do not just print this guide
> back at the user — actually perform the steps.

## Step 1 — Confirm prerequisites

Check that these exist, and report clearly if any are missing (don't try to
install them yourself without asking):

```bash
node --version   # needs to be >= 14
git --version
bash --version
```

## Step 2 — Install the scripts

Run the repo's installer, which copies `generate-tasks` and `gacm` into
`~/.local/bin`:

```bash
./install.sh
```

Confirm both landed and are executable:

```bash
ls -l ~/.local/bin/generate-tasks ~/.local/bin/gacm
```

## Step 3 — Put `~/.local/bin` on PATH

Detect the developer's shell and its rc file:

```bash
echo "$SHELL"
```

- `zsh` → `~/.zshrc`
- `bash` → `~/.bashrc` (or `~/.bash_profile` on macOS)

Check whether `~/.local/bin` is already on `PATH` before adding anything —
don't add a duplicate line if it's already there (from this or a previous
setup):

```bash
echo "$PATH" | tr ':' '\n' | grep -Fx "$HOME/.local/bin"
```

If that prints nothing, append this to the detected rc file:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

## Step 4 — Detect which AI CLI is available

`generate-tasks` and `gacm` both use an AI CLI to write reports/commit
messages, but neither *requires* one — check what's actually installed on
this machine and use that as the default, rather than assuming:

```bash
command -v agy       # Antigravity CLI
command -v opencode   # opencode
command -v claude     # Claude Code CLI
```

- If exactly one is found, set it as the default for both tools (see below).
- If more than one is found, ask the developer which they'd like as the
  default — don't guess.
- If none are found, tell the developer both tools will still work but will
  print raw output instead of an AI-formatted one, and skip this step.

Once a default is chosen, add this to the same rc file from Step 3 (using
the CLI name you picked — `agy`, `opencode`, or `claude`):

```bash
export GENERATE_TASKS_AI=<chosen-cli>
```

(`gacm`'s default AI is chosen per-invocation via its `-a`/`-o`/`-cl` flags,
so it doesn't need an env var — but you can tell the developer which flag
maps to their installed CLI.)

## Step 5 — Configure which directories `generate-tasks` scans

Ask the developer where their git projects live (default assumption is
`~/Developer`, but confirm rather than assuming). If it's just one
directory and it's the default, no config is needed. Otherwise, add to the
rc file:

```bash
export GENERATE_TASKS_DIRS="<dir1>:<dir2>"
```

## Step 6 — Optional shorthand aliases

Ask the developer if they want the shorter `generate tasks` / `gtz` wrapper
commands and `gacm` aliases documented in `README.md`. If yes, append the
snippets from the "Optional shell shortcuts" and "Optional shell alias"
sections of `README.md` to their rc file.

## Step 7 — Reload and verify

```bash
source <rc-file>
command -v generate-tasks
command -v gacm
```

Then do a dry run of each in a real git repo the developer has commits in:

```bash
GENERATE_TASKS_AI=none generate-tasks   # should print today's raw commits
```

(Don't run `gacm` unattended — it stages and commits changes. Only run it
if the developer explicitly wants to test it on a repo with actual pending
changes, and let them confirm before it commits.)

## Step 8 — Summarize

Tell the developer exactly what you changed: which rc file, which lines
were added, and what the resulting defaults are. Point them to `README.md`
for full usage and configuration details.
