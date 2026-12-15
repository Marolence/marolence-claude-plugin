# Deployment

There is no server and no hosting platform. The plugin is published from this
GitHub repository: Claude Code reads the marketplace and the plugin files
straight from it.

## Platform

GitHub, `Marolence/marolence-claude-plugin`, branch `main`. Merging to `main`
is the release.

Users install it once (from `README.md`):

```
/plugin marketplace add Marolence/marolence-claude-plugin
/plugin install marolence@marolence
```

## Build command

None. Nothing is compiled or bundled, and `package.json` has no dependencies.

## Check command

```
npm run verify
```

It runs `scripts/verify.mjs` (see `ARCHITECTURE.md`, "The quality gate").
`.githooks/pre-commit` runs it before every commit once
`git config core.hooksPath .githooks` is set.

## Start command

None. Claude Code runs the plugin's SessionStart hook and connects to the
`prd-collaborator` MCP server itself.

## Required environment variables

None. See `.env.example`: the only values the plugin reads,
`CLAUDE_PLUGIN_ROOT` and `CLAUDE_PROJECT_DIR`, are set by Claude Code at run time.

## Versions

`.claude-plugin/marketplace.json` and `plugins/marolence/.claude-plugin/plugin.json`
carry no `version`, so every commit on `main` is a new version. `verify.mjs`
fails if either gains one. Do not add one: with a fixed version, users would
not get later commits.

## After a merge: how users get the update

- With auto-update on for the `marolence` marketplace, Claude Code picks up the
  new commit on its own. Auto-update is off by default for marketplaces that are
  not Anthropic's; `README.md` tells users to turn it on once (`/plugin`,
  Marketplaces, `marolence`).
- Without it, a user runs `/plugin marketplace update marolence`.

Changes to the MCP server's address, the hook or the skills reach users only
this way; nothing else needs to be redeployed.

## Rollback

Roll forward: file a ticket and revert the bad commit on `main` with a new
commit. Users pick up the revert the same way as any other update.
