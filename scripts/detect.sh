#!/usr/bin/env bash
# detect.sh — READ-ONLY project + environment signal dump for migrate-to-coshell.
# Prints a structured inventory the agent uses to generate the runbook. Mutates nothing.
# Usage: bash detect.sh [project-root]   (default: current directory)
set -u
ROOT="${1:-$(pwd)}"
cd "$ROOT" 2>/dev/null || { echo "cannot cd into $ROOT"; exit 1; }
export COREPACK_ENABLE_DOWNLOAD_PROMPT=0  # stop corepack pnpm/yarn shims from prompting/noising the version probe
sec() { printf '\n=== %s ===\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }
seen() { [ -e "$1" ] && printf '  found: %s\n' "$1"; }

printf '########## migrate-to-coshell detect :: %s ##########\n' "$ROOT"

sec "Git"
if [ -d .git ]; then
  printf '  remote: %s\n' "$(git remote get-url origin 2>/dev/null || echo none)"
  printf '  branch: %s\n' "$(git symbolic-ref --short HEAD 2>/dev/null || echo '?')"
  printf '  default: %s\n' "$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's@^origin/@@' || echo '?')"
else echo "  (not a git repo)"; fi

sec "Language / toolchain version files"
for f in .nvmrc .node-version .tool-versions .python-version .ruby-version .java-version \
         go.mod rust-toolchain rust-toolchain.toml runtime.txt .sdkmanrc mise.toml .mise.toml; do seen "$f"; done

sec "Package managers / lockfiles (→ install command)"
for f in bun.lock bun.lockb package-lock.json pnpm-lock.yaml yarn.lock \
         requirements.txt poetry.lock Pipfile.lock uv.lock pdm.lock \
         Gemfile.lock go.sum Cargo.lock composer.lock pubspec.lock mix.lock \
         gradle.lockfile pom.xml build.gradle build.gradle.kts; do seen "$f"; done

sec "package.json scripts (build/test/dev/deploy commands)"
if [ -f package.json ]; then
  if have node; then node -e 'try{const s=require("./package.json").scripts||{};for(const k of Object.keys(s))console.log("  "+k+": "+s[k])}catch(e){console.log("  (could not parse)")}' 2>/dev/null
  else grep -nE '"(build|test|dev|start|lint|typecheck|deploy|release|migrate|preview)"[[:space:]]*:' package.json | sed 's/^/  /'; fi
  printf '  packageManager: %s\n' "$(grep -oE '"packageManager"[[:space:]]*:[[:space:]]*"[^"]+"' package.json | sed 's/.*: *"//;s/"//')"
else echo "  (no package.json)"; fi

sec "Task runners"
for f in Makefile makefile justfile Justfile Taskfile.yml Taskfile.yaml Rakefile; do seen "$f"; done
[ -f Makefile ] && { echo "  Makefile targets:"; grep -nE '^[a-zA-Z0-9_.-]+:' Makefile | sed 's/:.*//;s/^/    /' | head -25; }

sec "CI workflows (MOST RELIABLE build/test/deploy source — agent must read these)"
ls .github/workflows/*.y*ml 2>/dev/null | sed 's/^/  /'
for f in .gitlab-ci.yml .circleci/config.yml azure-pipelines.yml .drone.yml Jenkinsfile bitbucket-pipelines.yml; do seen "$f"; done

sec "Containers / reproducible env"
for f in docker-compose.yml docker-compose.yaml compose.yaml \
         .devcontainer/devcontainer.json .devcontainer.json \
         flake.nix shell.nix default.nix .replit replit.nix; do seen "$f"; done
ls Dockerfile* */Dockerfile 2>/dev/null | sed 's/^/  found: /' | sort -u   # Dockerfiles (handles Dockerfile.* + monorepo)

sec "Deploy targets / hosting"
for f in wrangler.toml wrangler.jsonc fly.toml vercel.json netlify.toml \
         serverless.yml serverless.yaml Procfile app.yaml render.yaml \
         railway.json railway.toml ecs-task-def.json k8s kubernetes \
         helm charts terraform main.tf cdk.json amplify.yml; do seen "$f"; done

sec "Secrets surface (required env vars — VALUES NEVER READ HERE)"
for f in .env.example .env.sample .env.template .env.dist env.example .env.local.example; do seen "$f"; done
echo "  env-var names referenced in code (sampled):"
grep -rhoE '(process\.env|import\.meta\.env|Deno\.env\.get|os\.environ(\.get)?|ENV)\[?\.?[A-Z][A-Z0-9_]{2,}' \
  --include=*.ts --include=*.tsx --include=*.js --include=*.jsx --include=*.py --include=*.rb --include=*.go \
  . 2>/dev/null | grep -oE '[A-Z][A-Z0-9_]{2,}' \
  | grep -vE '^(GET|POST|PUT|HTTP|JSON|HTML|URL|API|ENV|TODO)$' | sort -u | head -40 | sed 's/^/    /'

sec "README prerequisites (grep)"
for r in README.md README README.rst CONTRIBUTING.md; do
  [ -f "$r" ] && { echo "  $r:"; grep -niE 'prerequisite|requires|install|node|python|ruby|go |docker|version' "$r" | head -8 | sed 's/^/    /'; break; }
done

sec "Host machine tools (for reproducing the env on a drive)"
for t in git node bun npm pnpm yarn deno python3 ruby go rustc cargo java mvn gradle \
         docker make gcc g++ rg jq curl wrangler flyctl gh stripe terraform aws gcloud op doppler vault; do
  if have "$t"; then printf '  %-9s %s\n' "$t" "$($t --version 2>&1 | head -n1)"; fi
done

printf '\n########## end detect — agent: read the flagged files, then generate the runbook ##########\n'
