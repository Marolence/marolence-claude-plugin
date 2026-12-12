# Marolence plugin for Claude Code

This repository is the `marolence` plugin marketplace. Its one plugin, `marolence`, brings Marolence clients:

- **The PRD Collaborator connector.** You sign in once with your Marolence account and Claude can read and work on your project: its requirements, its boards and its tickets.
- **The Marolence skills** for planning and testing your project.
- **`/marolence:setup`**, which sets up your project workspace on this computer.
- **A session start check.** When you open Claude Code inside your Marolence workspace, it brings your project files up to date and tells you if you started in the wrong folder. Anywhere else it does nothing.

## Install

In Claude Code, run these two commands:

```
/plugin marketplace add Marolence/marolence-claude-plugin
/plugin install marolence@marolence
```

On Claude Code 2.1.275 or later one command does both:

```
/plugin install marolence --marketplace Marolence/marolence-claude-plugin
```

Install it for your user (the default), not only for one project folder.

## Turn on auto-update

Marolence publishes new skills and fixes to this plugin often. Auto-update is off by default for marketplaces that are not Anthropic's own, so turn it on once: run `/plugin`, open **Marketplaces**, choose `marolence` and turn on auto-update.

## Sign in

Run `/mcp`, choose the `prd-collaborator` server of the `marolence` plugin, pick **Authenticate** and sign in with your Marolence account in the browser.

If you added a PRD Collaborator connector by hand before (with `claude mcp add`, or the connector on claude.ai), remove it. The plugin brings its own, and with both every tool shows up twice.

## Set up your workspace

Run:

```
/marolence:setup
```

It checks which project you work on and that you have a Collaborator Seat on it. A seat is free; an administrator of your organization turns it on from the organization's Billing page. With a seat, it creates your project workspace on this computer (or brings it up to date if you already have one). You can give it a folder to use: `/marolence:setup ~/projects`.

## Where to start Claude Code

Start your sessions from the folder ending in `-marolence-client-orchestrator` inside your workspace. That is the project's home folder: Claude starts there with your project's context loaded.
