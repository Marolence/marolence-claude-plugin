# Architecture

## Project Repositories

All repositories in this project are expected to be cloned in the same parent directory.
When working in any of these repos, the others are reachable at `../repo-name`.

| Repository | Role |
|---|---|
| `marolence-claude-plugin` | SDK: the `marolence` Claude Code plugin marketplace for Marolence clients — **this repo** |
| `marolence-api` | Hub API |
| `marolence-dev-portal-api` | Spoke API: Dev Portal |
| `marolence-dev-manager-api` | Spoke API: Dev Manager |
| `marolence-prd-collaborator-api` | Spoke API: PRD Collaborator (serves the plugin's `prd-collaborator` MCP server) |
| `marolence-bank-reconciler-api` | Spoke API: Bank Reconciler |
| `marolence-rfp-tracker-api` | Spoke API: RFP Tracker |
| `marolence-blogs-api` | Spoke API: Blogs |
| `marolence-reports-api` | Spoke API: Reports |
| `marolence-skills-api` | Spoke API: Skills |
| `marolence-vault-manager-api` | Spoke API: Vault Manager |
| `marolence-dev-manager-website` | Admin site: Dev Manager |
| `marolence-dev-portal-website` | Portal site: Dev Portal |
| `marolence-prd-collaborator-website` | Portal site: PRD Collaborator |
| `marolence-website` | Marketing site |
| `marolence-showcase-studio` | Desktop app: Showcase Studio |
| `marolence-marolence-dev-orchestrator` | Dev orchestrator |

## What this repository is

A Claude Code plugin marketplace with one plugin. There is no server, no build
and no runtime dependency: Claude Code reads the files straight from GitHub.
Clients install it with `/plugin marketplace add Marolence/marolence-claude-plugin`
and `/plugin install marolence@marolence` (see `README.md`).

```
.claude-plugin/marketplace.json          marketplace "marolence"
plugins/marolence/
  .claude-plugin/plugin.json             plugin "marolence"
  .mcp.json                              the prd-collaborator MCP server
  hooks/hooks.json                       the SessionStart hook
  scripts/session-start.sh               what the hook runs
  commands/setup.md                      /marolence:setup
  skills/<name>/SKILL.md                 the client skills
scripts/verify.mjs                       the quality gate
scripts/test-session-start.sh            fixture test of the hook
.githooks/pre-commit                     runs npm run verify
```

## Manifests

- `.claude-plugin/marketplace.json` names the marketplace `marolence` (owner
  Marolence) and lists one plugin, `marolence`, with source `./plugins/marolence`.
- `plugins/marolence/.claude-plugin/plugin.json` is the plugin manifest: name,
  description, author, homepage.
- Neither manifest carries a `version`. Claude Code then treats every commit as
  a new version, so each merge to `main` reaches users. The gate enforces this.

## The PRD Collaborator MCP server

`plugins/marolence/.mcp.json` declares one HTTP MCP server, `prd-collaborator`,
at `https://collaborator-api.marolence.com/mcp` (served by
`marolence-prd-collaborator-api`). The user signs in through `/mcp` with their
Marolence account; the plugin holds no credentials. `/marolence:setup` and the
skills use its tools.

## The SessionStart hook

`plugins/marolence/hooks/hooks.json` registers a SessionStart hook for
`startup|resume|clear`. It runs `bash "${CLAUDE_PLUGIN_ROOT}/scripts/session-start.sh"`
with a 120 second timeout.

`scripts/session-start.sh` runs in every Claude Code session on the machine,
so it must stay quiet and fast outside a Marolence workspace. It is plain bash
(no python3, no jq) so it runs on macOS, Linux and Windows Git Bash.

1. Starts at `CLAUDE_PROJECT_DIR` (falls back to `$PWD`); on Git Bash it turns
   Windows paths into `/c/...` paths with `cygpath`.
2. Walks up the folders looking for `.marolence-workspace.json`. None found:
   prints nothing and exits 0.
3. Looks for the `*-marolence-client-orchestrator` folder in the workspace root.
   Missing: prints one line telling the user to run `/marolence:setup` and exits.
4. Runs the orchestrator's own `scripts/marolence-client-sync.sh <root> --session-start`
   (that script is pushed to the orchestrator by Marolence, not kept here) and
   passes its output through.
5. If the session did not start inside the orchestrator folder, prints the
   restart hint: restart Claude Code from the orchestrator, where the project's
   context (PROJECT.md, PRD) is loaded.

It always exits 0, so it never blocks a session.

## The setup command

`plugins/marolence/commands/setup.md` is `/marolence:setup [folder]`. It is a
prompt, not code: Claude checks the PRD Collaborator connection and warns about
a duplicate hand-added connector, calls `whoami` to pick the project, checks the
organization's Collaborator Seat, calls `get_workspace_setup` and runs the
one-time setup command it returns (with the optional target folder appended),
then tells the user where the workspace is and to start from the
`-marolence-client-orchestrator` folder.

## The skills

Under `plugins/marolence/skills/`:

- `collaborate-with-marolence`: which PRD Collaborator artifact to create for
  each kind of client ask (PRD work, scope additions, feature requests, change
  requests, bug reports).
- `how_to_plan_dev_boards`: Collaborator Seat: plan a dev board.
- `how_to_test_dev_boards`: Collaborator Seat: test a built dev board.

## The quality gate

`npm run verify` (and `verify:full`, the same script) runs `scripts/verify.mjs`.
`.githooks/pre-commit` runs it before every commit. It checks:

1. The two manifests, `.mcp.json` and `hooks/hooks.json` exist; every JSON file
   parses; the manifests carry no `version` key at any depth.
2. Every `.sh` file and `.githooks/pre-commit` parses with `bash -n`.
3. `scripts/test-session-start.sh` runs the hook against fixture workspaces
   with a stub sync script: outside a workspace, inside and at the root of the
   orchestrator, at the workspace root, in a product repo, with the orchestrator
   missing, and the `$PWD` fallback.
4. `claude plugin validate` on `.` and `plugins/marolence`, only when the
   `claude` CLI is on PATH; otherwise it prints that it skipped.

`package.json` has no dependencies.
