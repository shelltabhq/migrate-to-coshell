<div align="center">

# `/migrate-to-coshell`

**Point any coding agent at your repo. It learns how your project is built, tested, and
deployed — and writes the runbook so a fleet of agents can work it on [Coshell](https://coshell.ai).**

Model-agnostic · Claude · Codex · Gemini · opencode · or any agent that can read a file

</div>

---

## What it does

Runs the onboarding a senior engineer would do by hand, automatically:

1. **Detects** your stack, package manager, build/test/deploy commands (from `package.json`,
   Makefiles, and especially your **CI workflows**), reproducible env (`Dockerfile` /
   `devcontainer.json`), and the env vars your code requires.
2. **Interviews** you only about the gaps detection couldn't fill.
3. **Generates the runbook** — `AGENTS.md` (+ a `CLAUDE.md` symlink) and a `DEPLOYMENT.md`,
   each command cited to the file it came from. If you already have an `AGENTS.md`/`CLAUDE.md`,
   it **appends** — never clobbers.
4. **Stages secrets** (optional, opt-in) into a gitignored `coshell-secrets.env` — *values never
   touch the chat transcript*.
5. **Produces a report** — `COSHELL-MIGRATION.md` and a branded, self-contained
   `coshell-migration.html` you open in your browser, with clickable links to everything created
   and a checklist to land on Coshell.

**Core rule: it detects, it doesn't invent.** Every step traces to a real file or your answer;
anything unverifiable is marked `# TODO: confirm`.

## Install (humans)

```sh
git clone https://github.com/shelltabhq/migrate-to-coshell
cd migrate-to-coshell
./install.sh
```

`install.sh` registers `/migrate-to-coshell` for every agent CLI it finds:

| Agent | Installed to | Invoke |
|---|---|---|
| Claude Code | `~/.claude/skills/migrate-to-coshell` | `/migrate-to-coshell` |
| Codex | `~/.codex/prompts/migrate-to-coshell.md` | `/migrate-to-coshell` |
| Gemini CLI | `~/.gemini/commands/migrate-to-coshell.toml` | `/migrate-to-coshell` |
| opencode / coshell | `~/.config/opencode/command/migrate-to-coshell.md` | `/migrate-to-coshell` |

Restart your agent, `cd` into your project, and run `/migrate-to-coshell`.

## Use it from any agent (no install)

It's just a playbook + scripts. Tell **any** agent:

> Read and follow `PLAYBOOK.md` in this repo, then run it on my project.

`PLAYBOOK.md` is model-neutral — it names *what* to do, not which tool — so Claude, Codex,
Gemini, opencode, or anything that can read a file and run shell can execute it.

## What's in here

```
PLAYBOOK.md                 # the model-agnostic core (single source of truth)
scripts/detect.sh           # read-only project + environment signal probe
references/                 # detection signal-map · runbook template · secrets-safety rules
assets/report.html.template # the branded Coshell migration report
adapters/                   # thin per-agent command wrappers (claude/codex/gemini/opencode)
install.sh                  # registers the slash command for every agent found
SKILL.md                    # Claude Code entrypoint → PLAYBOOK.md
```

## Safety

- **Detection is read-only** — it inventories your project; it changes nothing until it writes
  the new docs.
- **Secrets are opt-in** and values are **never printed** — only staged into a local, gitignored
  file you control.

## Output

`AGENTS.md` · `CLAUDE.md` · `DEPLOYMENT.md` · `COSHELL-MIGRATION.md` ·
`coshell-migration.html` · (optional) `coshell-secrets.env`

---

<div align="center"><sub>Made for <a href="https://coshell.ai">coshell.ai</a> — the multiplayer
agent workspace.</sub></div>
