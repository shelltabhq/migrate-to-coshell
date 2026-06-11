---
description: Migrate an existing project + environment onto Coshell — generate the AGENTS.md runbook, optionally stage secrets, produce a branded migration report.
---

Run the migrate-to-coshell workflow on the current project. Read and follow this playbook end to
end, using your own tools for shell, file read/write, and asking the user questions:

  __SKILL_DIR__/PLAYBOOK.md

Also use, in that same directory: `scripts/detect.sh` (run on the project root first),
`references/` (detection map, runbook template, secrets rules), and `assets/report.html.template`
(the branded HTML report).

Detect the project's stack + build/test/deploy + required env vars, generate (or append to)
AGENTS.md/CLAUDE.md + DEPLOYMENT.md, optionally stage secrets (opt-in only; never print values),
and output COSHELL-MIGRATION.md + a branded coshell-migration.html. Detect before asking; cite a
source for every step; never clobber an existing runbook.
