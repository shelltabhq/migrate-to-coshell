# Detection signal map

`scripts/detect.sh` flags these files; here's what each tells you. **Read the flagged
files** — the script only locates them. Record each conclusion with its source path.

## Toolchain → install + versions
| Signal | Conclusion |
|---|---|
| `bun.lock`/`bun.lockb` | Bun project → `bun install`; pin Bun version from `packageManager` in package.json |
| `package-lock.json` / `pnpm-lock.yaml` / `yarn.lock` | npm / pnpm / yarn → matching install cmd |
| `.nvmrc` / `.node-version` | Node version to pin |
| `.tool-versions` / `mise.toml` | asdf/mise — multiple runtimes pinned; read it |
| `requirements.txt`/`poetry.lock`/`uv.lock`/`Pipfile.lock` | Python → pip/poetry/uv/pipenv |
| `go.mod`+`go.sum` / `Cargo.lock` / `Gemfile.lock` / `composer.lock` / `pom.xml` | Go / Rust / Ruby / PHP / Java |
| `flake.nix`/`shell.nix` | Nix env — reproducible; prefer it |

## Commands → the runbook core
- **`package.json` scripts** — `build`, `test`, `dev`/`start`, `lint`, `typecheck`,
  `deploy`, `migrate`. The names ARE the commands.
- **Makefile/justfile/Taskfile** — read the targets; common entry points.
- **CI workflows** (`.github/workflows/*`, `.gitlab-ci.yml`, `.circleci/config.yml`,
  Jenkinsfile) — **the single best source.** They list the exact install → build → test →
  deploy steps that actually run in production, including env setup and secrets used.
  Read every job. Deploy jobs (`on: push: branches: [main]`) reveal the deploy command +
  target. **Prefer CI-derived steps over guesses.**

## Environment → how to reproduce the box
- **`Dockerfile`** — the canonical env. `FROM` = base; `RUN apt-get/apk/brew install` =
  system deps; `WORKDIR`, `EXPOSE`, `CMD`/`ENTRYPOINT` = run shape. A drive can be built
  from it.
- **`docker-compose.yml`** — the services the app needs (db, redis, queues). Each service
  is a dependency to provision.
- **`devcontainer.json`** — explicit dev env: `image`/`build.dockerfile`, `features`,
  `postCreateCommand` (setup), `forwardPorts`. Honor it directly — it's the portable spec.

## Deploy targets → where it ships
`wrangler.toml`→Cloudflare Workers; `fly.toml`→Fly; `vercel.json`/`netlify.toml`→Vercel/
Netlify; `serverless.yml`→AWS Lambda; `Procfile`/`app.yaml`→Heroku/App Engine; `*.tf`→
Terraform; `k8s`/`helm`→Kubernetes. Combine with the CI deploy job for the exact command.

## Secrets surface → required env vars
- `.env.example`/`.env.sample` — the declared list (names only; values are placeholders).
- Code grep (`process.env.X`, `import.meta.env.X`, `os.environ["X"]`, `ENV["X"]`,
  `Deno.env.get("X")`) — the vars actually consumed. Union with `.env.example`.
- **Never read real `.env` values during detection** — that's step 4, opt-in, and values
  never enter chat.

## Services → external dependencies
From compose, env var names (`DATABASE_URL`, `REDIS_URL`, `STRIPE_*`, `OPENAI_API_KEY`,
`AWS_*`, `CLOUDFLARE_*`, `FLY_*`), and CI: infer the stack (Postgres, Redis, S3/R2, Stripe,
an LLM provider, etc.). Each is something the migrated env must reach or provide.
