---
name: migrate-to-coshell
description: Use when a user wants to bring an existing project and its dev environment onto Coshell, make a repository agent-ready, capture how a project is built / tested / deployed, or generate (or extend) an AGENTS.md or CLAUDE.md runbook for migration.
---

# Migrate to Coshell

Make any existing project agent-ready and Coshell-ready: detect its stack + build/test/deploy
process + required secrets, generate (or extend) the AGENTS.md/CLAUDE.md runbook, optionally
stage secrets, and produce a branded, browser-viewable migration report.

**Read and follow the full, model-agnostic playbook in [PLAYBOOK.md](PLAYBOOK.md)** (same
directory), using the `scripts/`, `references/`, and `assets/` files it references.

Non-negotiables: detect before asking; cite a source for every runbook step; never clobber an
existing AGENTS.md/CLAUDE.md (append/merge); never print secret values.
