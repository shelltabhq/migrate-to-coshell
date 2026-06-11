Run the **migrate-to-coshell** workflow on the current project.

Read and follow this playbook end to end, using your own tools for shell, file read/write, and
asking the user questions:

  __SKILL_DIR__/PLAYBOOK.md

It also references these files in the same directory — use them:
- `__SKILL_DIR__/scripts/detect.sh` (run it on the project root first)
- `__SKILL_DIR__/references/` (detection map, runbook template, secrets rules)
- `__SKILL_DIR__/assets/report.html.template` (the branded HTML report to fill)

Goal: detect the project's stack + build/test/deploy process + required env vars, generate (or
append to) its AGENTS.md/CLAUDE.md runbook + a DEPLOYMENT.md, optionally stage secrets (only if
the user opts in — never print values), and produce COSHELL-MIGRATION.md + a branded
coshell-migration.html. Detect before asking; cite a source for every step; never clobber an
existing runbook.
