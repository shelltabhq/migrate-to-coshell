# Secrets staging (OPTIONAL — opt-in only)

Goal: get as many of the project's required secrets ready to import into Coshell's
encrypted env, **without ever exposing a value in the conversation transcript.**

## Hard rules
- **Ask first.** Do nothing here unless the user explicitly opts into secrets migration.
- **Values NEVER enter chat.** Print only: var NAME, where you sourced it, and found/not-found.
- Write found values ONLY to `./coshell-secrets.env`, then `chmod 600` it and ensure
  `.gitignore` contains it (add the line if missing). It is a staging file the user moves —
  you never commit it, never cat it, never echo a value.

## Procedure
1. Build the required-var list from detection (step 1: `.env.example` ∪ code grep).
2. For each var, source a value in priority order — **redirect into the file, don't print**:
   - existing `./.env` / `./.env.local` (if present) → copy matching lines
   - `op` (1Password CLI), `doppler secrets download`, `vault kv get`,
     `aws secretsmanager get-secret-value`, `gcloud secrets versions access` — only if the
     tool is installed AND authenticated; otherwise skip
   - else: leave it blank in the template and mark "user must provide"
3. Produce `./coshell-secrets.env`:
   ```
   # Staged for Coshell import. chmod 600. NEVER commit. Fill blanks before importing.
   export DATABASE_URL="…"        # found in .env.local
   export STRIPE_SECRET_KEY=""    # user must provide
   ```
4. Report a STATUS TABLE to the user (names + source + found?), e.g.:
   | Var | Source | Staged? |
   |---|---|---|
   | DATABASE_URL | .env.local | ✅ |
   | STRIPE_SECRET_KEY | — | ⬜ provide |
5. In the migration report, tell the user how to import on Coshell: paste/import
   `coshell-secrets.env` into the drive's env (`/data/.coshell-secrets.env` for a dev drive,
   or the org/drive env in the dashboard) — these get encrypted at rest (org_env, AES-GCM).

## Safety checks before finishing
- `grep -c '=' coshell-secrets.env` to confirm it captured lines — do NOT print the contents.
- Confirm `coshell-secrets.env` is gitignored (`git check-ignore coshell-secrets.env`).
