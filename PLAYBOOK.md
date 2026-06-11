# migrate-to-coshell — the playbook

Model-agnostic. Whatever agent you are (Claude, Codex, Gemini, opencode, …), follow this
to turn an existing project into an **agent-ready, Coshell-ready** project from the user's
own machine. Use your environment's own tools for running shell commands, reading/writing
files, and asking the user questions — the steps below name *what* to do, not *which tool*.

**Core principle: detect, don't invent.** Every claim in the generated runbook must trace to
a real signal — a file, a command's output, or a user answer. Can't verify a step? Write
`# TODO: confirm` — never guess a deploy command.

> Paths below (`scripts/detect.sh`, `references/…`, `assets/report.html.template`) are
> relative to THIS skill's directory. The adapter that launched you knows its absolute path.

## 0. Locate the project
Default to the current directory; confirm the project root. If it's a git repo, note the
remote + default branch. If the user gave only a URL, offer to clone it first, then proceed.

## 1. Detect FIRST (the exploratory sweep — before asking anything you can answer yourself)
Run `scripts/detect.sh <project-root>` for a structured signal dump, then **read the flagged
files yourself**. Cover (full map in `references/detection.md`):
- **Toolchain:** lockfiles + version files (`.nvmrc`, `.tool-versions`, `.python-version`,
  `go.mod`, `Gemfile`, …) → languages, versions, package manager.
- **Commands:** `package.json` scripts, Makefile/justfile/Taskfile, **and CI workflows**
  (`.github/workflows/*`, `.gitlab-ci.yml`, `.circleci/`). **CI is the most reliable source
  of the real build/test/deploy steps — read it.** Note which BRANCH CI deploys from
  (`on: push: branches: […]`); it often differs from the local branch — flag the mismatch.
- **Environment:** `Dockerfile`(s), `docker-compose.yml`, `devcontainer.json` (honor these —
  they ARE the reproducible env), system deps from `apt-get`/`apk`/`brew` lines, README "prerequisites".
- **Deploy targets:** `wrangler.toml`, `fly.toml`, `vercel.json`, `netlify.toml`,
  `serverless.yml`, `Procfile`, k8s/terraform, `app.yaml`.
- **Secrets surface:** `.env.example`/`.env.sample` + grep the code for env access
  (`process.env`, `import.meta.env`, `os.environ`, `ENV[`, `Deno.env`) → the var list.

**Record every signal with its source file** — the runbook cites these.

## 2. Interview (ONLY the gaps detection couldn't fill)
Ask concise, targeted questions for what's genuinely ambiguous — never re-ask what you
detected. Typically: anything unclear in build/test/deploy, where staging/prod live, the
#1 footgun/tribal knowledge, any required service not obvious from the repo. Keep it short.

## 3. Generate the runbook (cite a source for every step)
- **AGENTS.md** — agent-facing guide (use `references/runbook-template.md`): stack + versions,
  one-command setup, build/test/dev/deploy commands, required env-var **names**, gotchas, and a
  "the repo is the shared memory" note.
  - **If AGENTS.md or CLAUDE.md already exists: NEVER clobber it.** Append a clearly-marked
    `## Coshell / agent runbook` section, or merge only the missing pieces — preserve what's there.
  - If neither exists: create `AGENTS.md` and make `CLAUDE.md` a symlink to it (one source, every
    agent reads it). Where symlinks aren't available, write `CLAUDE.md` containing `@AGENTS.md`.
- **DEPLOYMENT.md** — only if deploy is non-trivial: order, exact commands, gotchas.
- **coshell-setup.sh** (optional) — an idempotent toolchain-install script for a fresh drive.

## 4. Secrets (OPTIONAL — ask before doing anything)
Only if the user opts in. Stage required secrets for import into Coshell's encrypted env,
**without ever exposing a value in the transcript.** Follow `references/secrets.md`:
enumerate required vars → source each (existing `.env` → secret manager → else "user must
provide") → write found values ONLY to `./coshell-secrets.env` (chmod 600, gitignored). Report
only NAME + source + found/not-found. **Never print a secret value.**

## 5. Output — the migration report
Produce, then list back with paths:
- Every doc created/modified.
- **COSHELL-MIGRATION.md** — human summary + a numbered next-steps checklist to land on
  Coshell (connect GitHub → create a drive → run setup → import secrets → invite team).
- **coshell-migration.html** — fill `assets/report.html.template`: replace every
  `{{PLACEHOLDER}}` AND remove **every** HTML comment block (`<!-- … -->`), including the
  descriptive one at the very top — leaving any breaks the rendered page. In the "files generated" section,
  every row must be a **clickable relative link** to the actual file (e.g.
  `<a class="file" href="AGENTS.md">AGENTS.md</a>`) so the user opens them from the report. Keep
  the Coshell branding in the template intact. Tell the user to open it in a browser.
- **`.gitignore`** — if missing/incomplete, add `coshell-secrets.env`.

## Rules — do not violate
- Detect before asking; cite before claiming; unverifiable → `# TODO: confirm`.
- Never clobber an existing AGENTS.md/CLAUDE.md — append/merge.
- Never print secret values — names + sources only.
- Detection is read-only; only step 3+ writes the new docs/scripts.

## Common mistakes
- Inventing a deploy command not found in CI/scripts → mark TODO.
- Re-asking what's detectable → detect first.
- Creating a fresh CLAUDE.md when one exists → append/merge.
- Leaving `{{PLACEHOLDERS}}` or ANY `<!-- … -->` comment (esp. the top one) in the HTML → strip them all.
- Non-clickable file list in the report → use relative `<a href>` links.
