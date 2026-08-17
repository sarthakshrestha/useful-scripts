# useful-scripts

A small collection of dev CLI scripts:

- **[`generate-tasks`](#generate-tasks)** — scans your local git repos for commits and turns them into a formatted standup/status report.
- **[`gacm`](#gacm)** — stages and commits your changes with an AI-generated conventional commit message.

Both are plain, dependency-free scripts (`generate-tasks` is Node, `gacm` is Bash) that you can drop straight into your `PATH`.

## Requirements

- Node.js >= 14 (for `generate-tasks`)
- `git`, `bash`, `find` (all preinstalled on macOS/Linux)
- Optional: an AI CLI for message/report generation — [Antigravity CLI](https://antigravity.google/) (`agy`), [opencode](https://opencode.ai/), or the [Claude Code CLI](https://claude.com/claude-code) (`claude`). Neither script requires one — both fall back gracefully (raw commit list / a "no message generated" error) if the CLI isn't installed.

## Install

**Option A — copy to `~/.local/bin`:**

```bash
./install.sh
```

This copies both scripts to `~/.local/bin` and tells you if that directory isn't already on your `PATH`.

**Option B — npm link:**

```bash
npm link
```

This puts `generate-tasks` and `gacm` on your `PATH` via npm's global bin directory.

**Option C — let an AI set it up:** paste the contents of [`ai-guide.md`](./ai-guide.md) into your AI coding assistant (Claude Code, Cursor, etc.) with this repo as the working directory, and ask it to follow the instructions. It will install both scripts, put them on your `PATH`, detect which AI CLI you have installed, and configure it as the default — all in one go.

---

## `generate-tasks`

Walks a configurable set of directories for git repos, pulls your commits in
a given time window across all local and remote-tracking branches (matched
against each repo's `git config user.name` /
`user.email`), groups them by project, and hands them to an AI CLI to
rewrite as polished bullet points for a standup/status update. If no AI tool
is configured or available, it just prints the raw commit list.

### Usage

```bash
generate-tasks               # today's commits
generate-tasks yesterday     # yesterday's commits
generate-tasks 3             # commits from the last 3 days, up to now
generate-tasks 2026-05-19    # commits from a specific date
```

### Configuration

Nothing is hardcoded to any one machine or team — configure it with either
environment variables or a JSON config file.

**Environment variables:**

| Variable                | Default          | Purpose                                                              |
|--------------------------|------------------|------------------------------------------------------------------------|
| `GENERATE_TASKS_DIRS`    | `~/Developer`    | Colon-separated list of directories to scan for git repos             |
| `GENERATE_TASKS_DEPTH`   | `4`               | Max directory depth to search for `.git` folders                      |
| `GENERATE_TASKS_AI`      | `agy`             | AI CLI to format the report (`agy`, `opencode`, `claude`, `none`, or any `--print`-style CLI) |
| `GENERATE_TASKS_CONFIG`  | `~/.config/generate-tasks/config.json` | Path to the JSON config file (see below) |
| `GENERATE_TASKS_FETCH`   | `false`          | `1`/`true` to run `git fetch --all --prune` in each repo before scanning, so work pushed to GitHub/GitLab appears |

```bash
export GENERATE_TASKS_DIRS="$HOME/Developer:$HOME/work"
export GENERATE_TASKS_AI=claude   # or opencode, or none to skip AI formatting
```

**Config file** — copy `config.example.json` to `~/.config/generate-tasks/config.json`:

```bash
mkdir -p ~/.config/generate-tasks
cp config.example.json ~/.config/generate-tasks/config.json
```

```json
{
  "scanDirs": ["~/Developer", "~/work"],
  "scanDepth": 4,
  "aiTool": "agy",
  "fetchFirst": false,
  "friendlyNames": {
    "my-backend-repo": "My Backend",
    "my-frontend-repo": "My Frontend"
  }
}
```

- `scanDirs` / `scanDepth` — same as the env vars above; env vars take priority if both are set.
- `aiTool` — same as `GENERATE_TASKS_AI`; env var takes priority if set.
- `fetchFirst` — same as `GENERATE_TASKS_FETCH`; set to `true` to fetch from all remotes before scanning. Useful for repos hosted on GitHub/GitLab where you push work from other machines or branches that are only fetched, not checked out. Fetches that fail (offline, bad auth) are silently ignored.
- `friendlyNames` — maps a repo's directory name to a display name in the report. Any repo not listed falls back to a title-cased version of its directory name (e.g. `my-cool-app` → `My Cool App`), so this is entirely optional.

---

## `gacm`

`git add` + `git commit`, with the commit message written for you by an AI
CLI from your staged diff. Ships with a typo guard (so `gacm wip` or `gacm
asdf` doesn't silently become your commit message) and always shows you the
proposed message before committing.

### Usage

```bash
gacm "your message"      # commit staged changes with an explicit message
gacm -m "your message"   # same as above

gacm -a                  # stage all changes, generate message with Antigravity CLI (agy)
gacm -o                  # stage all changes, generate message with opencode
gacm -cl                 # stage all changes, generate message with Claude Code CLI (claude)

gacm                     # if you've already `git add`-ed changes yourself, generates with Antigravity CLI
gacm --amend -a          # amend the previous commit instead of creating a new one (works with -a/-o/-cl too)
```

Every run shows the proposed commit message and asks for confirmation:

```
Apply commit? [y]es / [n]o / [e]dit:
```

`e` opens the message in `git commit -e` so you can tweak it before it's finalized.

### Configuration

| Variable                | Default    | Purpose                                  |
|--------------------------|-----------|-------------------------------------------|
| `GACM_ANTIGRAVITY_CMD`   | `agy`      | Command used for `-a`                     |
| `GACM_OPENCODE_CMD`      | `opencode` | Command used for `-o`                     |
| `GACM_CLAUDE_CMD`        | `claude`   | Command used for `-cl`                    |
| `GACM_MAX_DIFF_CHARS`    | `400000`   | Truncates very large diffs before sending them to the AI CLI |

### Optional shell alias

If you'd rather type a shorter command, add this to your `~/.zshrc` /
`~/.bashrc` once `gacm` is on your `PATH`:

```bash
alias gcl="gacm -cl"
alias gao="gacm -o"
```

---

## Optional shell shortcuts for `generate-tasks`

Add these to your `~/.zshrc` / `~/.bashrc` if you want shorter commands:

```bash
generate() {
  if [ "$1" = "tasks" ]; then
    shift
    generate-tasks "$@"
  else
    echo "Usage:"
    echo "  generate tasks             (today's tasks)"
    echo "  generate tasks yesterday   (yesterday's tasks)"
    echo "  generate tasks <days-ago>  (tasks from the last N days)"
    echo "  generate tasks YYYY-MM-DD  (tasks for a specific date)"
  fi
}

# Force a specific AI tool for one call, e.g. `gtz` to use opencode
gtz() {
  GENERATE_TASKS_AI=opencode generate-tasks "$@"
}
```
