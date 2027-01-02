# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working in any Marolence repository.

## Working Guidelines

**IMPORTANT: Follow these guidelines for every interaction:**

1. **Think First, Read Code** - Before making changes, thoroughly read the codebase for relevant files. Never speculate about code you haven't opened.

2. **Search Before Create (Anti-Duplication)** - Before creating ANY new helper, component, or type, you MUST search the codebase to see if it already exists. Reusing or wrapping existing code is better than duplicating it.

3. **Check In Before Major Changes** - Before making any significant changes, present the plan for verification.

4. **High-Level Explanations** - When the work is done, give one brief high-level explanation of what changed. Not step by step while you work: everything you write, the developer has to read.

5. **Simplicity First** - Make every task and code change as simple as possible. Avoid massive or complex changes. Every change should impact as little code as possible.

6. **No Speculation** - Never make claims about code before investigating. If a specific file is referenced, ALWAYS read the file before answering. Give grounded, hallucination-free answers.

7. **Never Commit Unverified Code** - Every repo carries committed scripted tests and a committed `.githooks/pre-commit` (enable per clone: `git config core.hooksPath .githooks`; check this at session start). The hook runs `npm run verify:commit` (lint and typecheck): commits are cheap save points. While you build, run the tests of what you changed and see each new test fail first. Run the full tests once, as the last step before `merge_to_beta`: `npm run verify:full` where the repo has it, else `npm run verify`; it must exit 0, and never merge to beta on red. Run it again before a seal only when a commit was added since. Where a repo carries `.github/workflows/e2e.yml`, its full browser suite runs in GitHub Actions on every branch push and ends in one check named `e2e-gate`: there, run `npm run verify`, the build and the specs of what you changed, push, and wait for that check to pass before `merge_to_beta`. A hosted worker reads it with `check_ci`, and `seal_work` refuses the item until it has passed at the branch tip. Never `git commit --no-verify`; after a hook failure the commit did NOT happen — fix and create a NEW commit (see Git Rules). The gate grows with the code: a new route gets its smoke assertion and a new page gets its browser test in the same commit. Lint and typecheck passing is not evidence a page renders — UI changes need a real browser test. Full recipe and templates: the **verify-before-commit** skill. If the repo is missing gate artifacts, bootstrap them from that skill before making changes.

8. **Keep Code-Coupled Files Current; Leave Doc Files to the Compliance Round** - `.env.example` and the deploy build files (`Dockerfile`, `prisma.config.ts`, `nixpacks.toml`) are part of the code change — update them in the SAME commit. The prose doc files (`ARCHITECTURE.md`, `README.md`, `DEPLOYMENT.md`, `API.md`/`openapi.yaml`) are the opposite: do NOT update them from feature/ticket work — parallel chains each regenerating them guarantees merge conflicts in beta and at accept. Doc drift is swept AFTER a feature ships, in a dedicated director-dispatched compliance chain (the MDM compliance system files the tasks). **One exception, keyed on the repo's own gate: if `verify` enforces API-spec coverage (e.g. an `openapi:coverage` step that fails any live route missing from the spec), then `openapi.yaml` is code-coupled ON THAT REPO — a new route is literally uncommittable without it, the pre-commit hook refuses the commit — so update it in the same commit as the route.** The conflict concern still holds for repos whose gate does not enforce coverage; there, leave it to the compliance chain. See the Tracked Files section below.

9. **No Dead Code, No "Just In Case"** - When a piece of code, file, table, feature, or UI element is no longer needed, delete it in the same change that retires it. Never keep things "just in case they might be useful later."

   The most dangerous variant is **abandoned exploration**: you build something, realize partway through it's the wrong direction or not actually needed, and leave it in place because "the code is already built, maybe we'll use it later." That code is now a trap. Future Claude sessions read it, assume it's a live feature, build on top of it, and introduce real bugs. Putting something back later when it's genuinely needed is cheap; carrying speculative inventory is expensive.

   When in doubt, delete. This applies to orphaned helper functions, scaffolded-but-unused tables/columns, commented-out code blocks, retired UI components, exports nobody imports, config flags that no longer gate anything, and abandoned features that didn't pan out.

   Two exceptions. (1) In-progress refactors where new and old code briefly coexist — finish the cutover and remove the old path before the change lands; don't leave both paths in the codebase as a permanent fallback. (2) Code that is live for a SIBLING CLIENT of the same spoke lineage. Spokes are copied between clients and commits propagate between the copies, so a provider another deployment actually uses (a Slack notifier in a repo whose sibling client runs Slack, while this client runs Teams) is not dead code and is not "just in case" — deleting it diverges the copies and makes every later propagation conflict. Keep such providers behind one configuration seam and select by which credentials are present (nothing configured → a logged no-op); never add a selector variable. What IS dead in a shared-lineage spoke: a provider no client of the lineage uses any more — delete that. Before removing something a sibling client may still use, check the sibling repo.

10. **MCP Tools Are the Deliverable** - Marolence work lands in one of two buckets that end the same way. **Bucket 1** MCP-fies a SaaS the client already uses: a proxy spoke (`{client}-{saas}-api`, e.g. `greenersolutions-st-reporting-api` for ServiceTitan) wraps the vendor's API and exposes it as `/admin/mcp` tools, so the client's Claude reaches the SaaS through the platform and back. **Bucket 2** is custom software for a gap the industry's SaaS leaves: a spoke with its own data, its own REST surface, and its own `/admin/mcp` tools. Regardless of whether we build it or there is a SaaS for it, we always finish with MCP tools — that is the critical part of the offering. The admin UI is the second surface; a feature is done when it works from Claude.

   In practice: a task that adds a domain route, external-API client, webhook or job exposes its `/admin/mcp` tool(s) in the same change or the immediately following one — never in a trailing "MCP" / "integrations" phase. Don't `seal_member` a feature whose tools don't exist or weren't exercised on the deployed beta: `tools/list` on `/admin/mcp` with a JWT signed with the PROJECT's own admin role (never `marolence_admin`), then one real call per new or changed tool, pasted in the wrap-up. A missing tool for the route you just built is the unfinished half of the item, not extra scope. The hub API (`{client}-api`) keeps exactly ONE MCP, the platform connector; domain tools and agent jobs (`/agent/mcp`, run by MassifyAI) live on spokes. Client-facing text (PRD sections, ship notes) says what the owner can do from Claude — never endpoint paths or auth jargon.

## UI Rules

- **No browser modals** — Never use `window.alert()`, `window.prompt()`, or `window.confirm()`. Always use proper UI components (Dialog for confirmations/input, toast for notifications).
- **Toasts over inline feedback** — Use toast notifications for all success/error feedback — both results of direct user actions and background events. Never build inline success/error messages next to the action that triggered them.

## Git Rules

**CRITICAL - NEVER AMEND COMMITS:**
- ALWAYS create NEW commits. NEVER use `git commit --amend` unless explicitly requested.
- After a pre-commit hook failure, the commit did NOT happen - using --amend would modify the PREVIOUS commit and destroy work.
- If you need to fix something, create a new commit with the fix.

**Every piece of work rides a dev board.** A dev board (Dev Portal → Dev Boards) is the unit of work: a named, testable outcome with its queue, its human prerequisites (waiting items) and its test plan, moving `planning → ready → running → ready_to_test → testing → ready_to_ship → shipped`. Every board is built by the hosted director and hosted workers. A developer plans the board, sets it ready and tests it; nobody starts a ticket or phase or runs a director from their own computer. Before a ticket or phase is built, it is queued on a dedicated board — planned with the `dev-board-planner` skill, or, for a small fix, a **quick board** in one call: `create_board(projectId, name, goal, items: [{kind, id}], chain, testSteps: [...], ready: true)` — `ready: true` hands it to the hosted director. Unplanned `start_ticket` / `start_phase` are refused — every start comes from a board's queue. There is no General / default / catch-all board: every queue, directive and waiting-item write names a dedicated board. Boards can depend on each other (`dependsOn`: a board can't start running until the boards it builds on have shipped), and a board can't ship while any of its waiting items is open. A board blocked only on people can be put **on hold** (`hold_board`, on the developer's word): its waiting items of one audience, addressed to named people for every audience; they get alerts and reminders and can hand it to a colleague (`hand_off_hold`). A hold is not a status — it refuses status moves and dispatch until `resume_board`, and nothing resumes automatically. **File claims:** every queued ticket/phase declares the files it will change (`files` on `add_to_queue` / `create_board`, or `set_task_files`). The Dev Portal names every overlap with other live work in the same repo (another chain, any board). Open the other item and decide one thing: will the two edits touch the same lines? If yes, a conflict is certain, so one waits for the other (`waitsFor` on the queue item, or `dependsOn` on the board; one chain only when they are really one change). If no, same file but different places, `acknowledge_overlap` and say where each side edits. Never acknowledge from the file list alone, and never make a board wait just because a file is shared. A board can't go `ready` with an undeclared item or an unanswered overlap with work that got there first (first come, first served); `merge_to_beta` / `ready_for_prod` record each leg's real changed files and report undeclared changes.

**The branch workflow (what the hosted worker does).** A ticket or phase is never committed straight to `main`. Work rides **chains**: a chain is one named work branch that MANY tickets/phases can ride, materialized as one branch per repo its members touch (same name everywhere, each forked from `main`). Chains are parallel — any number open per repo, each releasing independently; other work never blocks yours. `start_ticket` / `start_phase` found a fresh chain (`ticket-<n>`/`phase-<slug>`) or JOIN an existing one via the `chain` option — e.g. run a feature’s phases 1–8 plus its tickets on ONE branch, and let the matching admin/marketing work join the same chain from its own repos. The hosted worker commits on the branch → `merge_to_beta` (merges every leg into `beta`, deploying the development environment(s) to test; repeatable after fixes) → `seal_member` (seals ONE member — QUIET, no PRs open, with that item's work log). Starting, committing, merging to beta and sealing are the hosted worker's moves; a person's part is the tester seat (`sync_chain`, `ready_for_prod`, `accept`). When the board's walkthrough passes, the board's TESTER seat, taken by the planning session after the walk (`dev-board-planner`), finishes the chain: `ready_for_prod` (chain-level — requires every member sealed and every leg tested in beta; opens each leg’s PR into `main` ready-for-review; a member joining later converts them back to draft until it seals too) → `accept` (merges every leg’s PR to production, deletes the branches, and completes every member — its repo’s commits linked, its own work log attached). After accepting a feature, the director dispatches a compliance/docs chain to sweep doc drift the feature left behind. Fully-sealed chains are never modified or abandoned: a fix or follow-up is a NEW ticket on a new chain — roll forward. `detach_from_chain` pulls an unsealed member off a chain; `abandon_work` scraps a whole unshipped chain (any beta that contained it is rebuilt without it). `main` and `beta` are branch-protected — you cannot push to them directly; the tools do the merges. Marolence's own platform works the same way: branch, `beta`, production. Only an urgent fix that an admin asks for by name goes to `main` directly. See the Dev Portal MCP section for the tools.

## Dev Portal MCP

**Phases, tasks, and support tickets for every repo live in the Developer Portal, accessed via the Dev Portal MCP.** This is where you find the work to do. There is no PLAN.md file — the MCP replaces it entirely.

### MCP Installation

All developers must have the Dev Portal MCP installed. If it is not configured, install it now before continuing:

**MCP URL:** `https://dev-portal-api.marolence.com/mcp`

### Multi-repo projects

**All repositories belonging to this project are listed in `ARCHITECTURE.md` (the "Project Repositories" section).** They are all cloned in the **same parent directory** as the repo you are currently working in and are reachable at `../repo-name`.

**Cross-repo work is expected and normal.** When a task requires changes in a sibling repo, navigate there and make the changes directly. Do NOT tell the user "you need to go to the other repository" or refuse to work in sibling repos — the user expects you to work across all project repos in a single session. Use `get_project_repos` via the Dev Portal MCP to discover repos if the ARCHITECTURE.md list is stale.

### How to find your work

At the start of a session, use these tools to orient yourself:

- `my_assignments` — lists the projects you're assigned to
- Note the project id of whatever you are about to work on before your first tool call.
- `get_project_repos` (projectId) — lists all repos in a project (use to find sibling repos in your parent directory)
- `my_phases` (projectId) — lists phases for one of your projects with task-level stats
- `get_phase` (phaseId) — phase detail including all its tasks
- Each phase and task carries `scopingDoc` — the PRD or scope addition it came from, with a link an assigned developer can open view-only
- `list_project_tickets` (projectId, search?) — every support ticket of a project; search it before filing a new one
- `get_ticket` (ticketId) — support ticket detail
- `compliance_overview` — per-project breakdown of pending compliance tasks (admins see all projects)
- `get_compliance_tasks` (projectId) — list compliance tasks for a project
- `get_master_claude_md` — fetch the master CLAUDE.md content (for fixing mismatch tasks)

### The chains workflow (two environments)

Every project has a production environment (deploys `main`) and a development environment (deploys `beta`). Work rides **chains with membership**: a chain is one named work branch that many tickets/phases join over time, with one leg per repo its members touch (same branch name everywhere, each forked from `main`). Chains are parallel — any number open per repo, releasing independently — and `beta` is the shared integration branch where parallel work is tested together. Members seal INDIVIDUALLY and QUIETLY (each with its own work log, no PR side effects); the chain’s PRs open only when the board's tester seat runs the chain-level `ready_for_prod` at ship. Branches started before the parallel cutover (2026-08-25) were stacked — each contains its predecessors — and still accept oldest-first among themselves; everything since is parallel. You never push to `main`/`beta` directly (they are protected):

- `start_ticket(ticketId, chain?)` / `start_phase(phaseId, chain?)` — the hosted worker's move (a person is refused): the item must be queued on a dedicated dev board (see "Every piece of work rides a dev board" in Git Rules); an unplanned start is refused — every start comes from a board's queue. Default: found a fresh chain named `ticket-<n>`/`phase-<slug>` (branch off `main` in the entity’s repo). Pass `chain` (an active chain’s name/CH-number/id, or a new name) to JOIN — many entities, one branch; joining from another repo creates the same-named branch there, and joining a chain whose PRs are already open converts them back to DRAFT until the new member seals. Refused only if the entity already rides an active chain (resumed automatically) or the branch name is taken. Safe to retry after a timeout — the retry resumes the claim instead of starting twice.
- `merge_to_beta(chain?)` — merge every leg of the chain into its repo’s `beta`; auto-deploys the development environment(s) for testing (repeatable after fixes). Pass `chain` when you have more than one active.
- `seal_member({ticketId|phaseId}, workLog)` — the hosted worker's per-item finish line (a person is refused): assert the ticket/phase is done and record ITS work log. Quiet: no PRs open. Seals are QUIET in Slack too (per-seal DMs retired 2026-09-15) — board lifecycle notifications are the human signal: a dev board reaching ready_to_test DMs its testers.
- `ready_for_prod(chain?)` — the TESTER seat’s chain-level finisher (`dev-board-planner`, Shipping), run when the board’s walkthrough passes: opens each leg’s PR into `main` ready-for-review. Requires every member sealed and every leg tested in beta. Not a per-item step.
- `accept(chain?)` — the TESTER seat’s ship move: a walk that passed every line with no ticket ships without asking, anything less waits for the developer’s word (see `dev-board-planner`, Shipping); requires `ready_for_prod` first (PRs open, every member sealed). Merges every leg’s PR to `main` (production) and deletes the branches — chains release in any order (legacy pre-cutover branches still go oldest-first among themselves). Completes every member deterministically: links each member’s repo-leg commits, marks tickets verified / phases’ tasks completed, and attaches each member’s own work log (rendered into the orchestrator’s phases/support-tickets files). Don’t seal a phase whose tasks you knowingly didn’t finish — file a ticket for the leftover work first (`create_marolence_ticket`) and say so in the work log; an admin can move a task intact with the admin MCP `repair_task`. Beta is untouched — other in-beta chains stay testable.
- `save_work_log(projectId, level, title, workLog, sessionId)` — save a session's log at project or repo level (for conversations worth keeping that aren't tied to a branch); lands in the orchestrator's `work-logs/` dir. Re-saving from the same session overwrites.
- `abandon_work(chain?)` — scrap a whole unshipped chain: deletes its branch in every repo, rebuilds any beta that contained it, and frees its members. Refused once the chain is fully sealed with PRs ready (sealed work rolls forward: accept it, remove it with a follow-up ticket); requires `confirmScrapSealed: true` when some members are sealed. To free just one unsealed member, `detach_from_chain(ticketId|phaseId)` (the hosted worker's move) does that instead — it leaves the chain running (commits already pushed for that member stay on the branch).
- `my_work_branches` — your chains: members (active | sealed) and per-repo branch state (legacy chains are flagged).

### The director cockpit (queue, directives & waiting items)

The planner and the hosted director maintain three surfaces in the Dev Portal, each scoped to a **dev board** (Dev Portal → Dev Boards). Every write takes a required `board` — the dedicated board the work belongs to; there is no General / default / catch-all board. Boards themselves: `create_board` (incl. the one-call quick board and `dependsOn`), `update_board`, `set_board_status`, `list_boards`, `get_board`.

- **The run queue** — planned work items (tickets/phases) staged in run order, grouped by the CHAIN their sequence rides (which usually doesn't exist yet — the queue names it ahead of time, and the eventual start calls use the same name): items on one chain run one after another; independent tracks get different chains. Queueing needs NO directive — it is the plan, staged the moment sequencing is decided. The board shows each item with a position pill colored per chain; `start_ticket`/`start_phase` dequeue the item automatically and its group renumbers. Tools: `add_to_queue`, `update_queue_item`, `remove_from_queue`, `list_queue`.
- **Directives** — the hosted director's dispatch record: the prompt it composes for ONE repo and hands a hosted worker, written only when the item's turn arrives (never pre-written for work whose predecessor hasn't finished), carrying what the predecessor's results taught. The portal shows them as a read-only dispatch log on each board; for a person they are read-only. Status (`queued | running | done | cancelled`) is moved by the hosted director as it dispatches and reviews, never derived. Tools for a person: `list_directives`.
- **Waiting items** — things only a HUMAN can do: provision a credential, run a device check, make a policy call. They render as ONE "Waiting On" table with an audience column — `anyone` (default: any human on the project can take care of it), `client` (the client's decisions and inputs, including what their vendors must do), `developer` (a technical ask for a Marolence developer) or `admin` (owner-only asks: credentials, billing, DNS). The table is read-only in the portal UI — these MCP tools are the only write path. They never gate `accept` or a board running, but a board cannot move to `shipped` while any of its waiting items is open (in `ready_to_ship` they are the ship checklist) — so file each on the board whose outcome it belongs to. Tools: `file_waiting_item`, `update_waiting_item`, `resolve_waiting_item`, `list_waiting_items`; holds: `hold_board`, `resume_board`, `list_hold_candidates`, `hand_off_hold`, `set_hold_recipients`, `list_waiting_alerts` (`anyone` items cannot be held on; a held item can't be edited, moved or deleted). Notes (`add_waiting_item_note` / `update_waiting_item_note` / `delete_waiting_item_note`) are the item's trail: the people asked add notes and never edit the item, an author changes only their own, and a note never resolves the item. The other board lock sits at planning time: a board cannot go `ready` while a queued item declares no files or has an unanswered overlap with work that got there first (Git Rules → File claims).
- **Parks and hand-backs** — a hosted run tries once. When it cannot finish (the machine cannot run the gate, a required check cannot pass, a worker's runs died), the item becomes a developer's: the item is parked while the rest of the board keeps building, and the board parks by itself when nothing else can run. The board keeps the whole record (who parked it, the item, branch, commit, what was done, what is left) and shows it on the Dev Boards page and the watch page; planners and assigned developers are told once. A developer does what is left and hands it back with `hand_back_board` (what was done on which commit, what the worker still has to do; or `retry` with a reason). When an item is parked because the real sign-in check cannot pass, run `check_beta_sign_in` yourself first. If it passes now, hand the item back with `retry`. If it fails because the platform cannot read that client's hub, file a Marolence Platform ticket: that is the platform's to fix, and developers are not expected to have a login on a client's hub. Only a developer who does have one may sign in by hand and record it in `signInByHand`. To drop a parked item, take it off the board and hand the board back with `retry` and no item. The worker then finishes and seals: a person never merges to beta or seals on a hosted board. Read with `get_board` (`park`, `itemParks`, `parks`).

A waiting item is only for what truly needs a person's account, money or decision. Work a hosted run could not finish is never a waiting item: it is a park and a hand-back.

### Changing scope

Phases and tasks are made by the platform (the task proposer and the phase grouper, from the PRD or a scope addition) and are READ-ONLY for everyone else: there are no tools to create, edit or delete one, and no assignee or priority on them. Each phase and task names the PRD or scope addition it came from, with a link (`scopingDoc`). New work on an existing app is a TICKET (`create_marolence_ticket`); brand-new functionality that merits a new repo is a scope addition through the PRD Collaborator. A phase or task that is wrong or stale is not edited: file a ticket for the difference and build to the ticket. A Marolence admin can repair one with the admin MCP (`repair_task` and the rest).

Support-ticket changes are trusted and apply immediately, with you recorded on the ticket for attribution (there is no approval queue):

- `update_ticket` — edit a ticket's content fields (title, description, type, priority) with a `from` snapshot of the current values (optimistic concurrency); status stays platform-derived
- `delete_ticket` — soft-delete a ticket that shouldn't be worked (duplicate, invalid, works-as-intended, resolved without code); requires a reason, recorded for the audit trail. Refused while the ticket rides an active chain (`detach_from_chain`, `abandon_work`, or ship it first) or is already verified. (The old `skip_ticket` flow is retired — deletion with a reason replaced it.)

**File tickets under the client's name when the work is theirs.** `create_marolence_ticket` takes `submittedBy`. When a ticket exists because of a client's ask — a companion ticket in a sibling repo, the MCP-tool half of their feature, the follow-up or retirement their decision implies, a ticket you write from their email or meeting — set `submittedBy` to the client contact who asked (e.g. 'Chuck Nunez'), not yourself. The client's shipped updates list the tickets they submitted with their current state, so a client-driven ticket filed under a developer's name is invisible to them and their update reads "not planned yet" while the work ships. `submittedBy` is not editable afterwards (re-file and delete the wrong one). File under your own name only for work that is genuinely Marolence's (platform maintenance, compliance, a bug you found on your own). Say in the description where the ask came from (date, ticket, email).

### Rules you must follow

1. **Never try to set status (`pending`, `in_progress`, `completed`) manually.** Status is derived by the platform: accept completes every member of the chain it ships. There are no tools to set it, and attempting to do so via direct DB calls or REST would be wrong.
2. **Never edit phases or tasks at all: they are the platform's.** No REST calls, no direct DB writes.
3. **Use `claim_ticket` to signal intent** on a support ticket — it just assigns the ticket to the current user; status stays platform-derived. Content fixes go through `update_ticket`; tickets that shouldn't be worked at all are `delete_ticket`-ed with a reason.
4. **When the user wants a "current view", call `my_phases` first.** Don't rely on stale in-memory state — the current values may have changed (other sessions, pipeline updates).

### Why this model exists

The platform creates the phase/task breakdown from the PRD and each scope addition; developers read it and add work through tickets. Completion is deterministic under the chains flow: every ticket/phase rides a chain as a member, and `accept` links each member's repo-leg commits to it and marks it complete — chain membership IS the attribution (the old AI commit-matching pipelines are retired). This means you should work through the branch tools and keep commits clean; the system handles attribution at accept.

## Tracked Files

Marolence Dev Manager (MDM) tracks the freshness of standard files in every repo. When these files fall out of date, MDM automatically creates compliance tasks in the Developer Portal. **The policy (since 2026-08-27): code-coupled files (`.env.example`, deploy build files) are updated in the same commit as the change that affects them; the prose docs (`ARCHITECTURE.md`, `README.md`, `DEPLOYMENT.md`, `API.md`/`openapi.yaml`) are NOT touched from feature/ticket chains** — parallel chains editing the same doc files conflict in beta and at accept. Instead, after a feature's chain is accepted, the director dispatches a dedicated compliance/docs chain (its own small chain per repo) that sweeps the accumulated doc drift and pending compliance tasks in one pass.

The tracked files and when to update each:

### `ARCHITECTURE.md`
Describes how the system is built — components, data flow, key design decisions, integration points.
- **Required first section: "Project Repositories"** — must appear before any other `##` heading. The backend parses this section to verify all project repos are listed. If this section is missing or incomplete, MDM creates a compliance task automatically.
- **Exact format** (the parser relies on this structure):
  ```markdown
  ## Project Repositories

  All repositories in this project are expected to be cloned in the same parent directory.
  When working in any of these repos, the others are reachable at `../repo-name`.

  | Repository | Role |
  |---|---|
  | `repo-name-here` | Short description of the repo's role — **this repo** |
  | `other-repo` | Short description |
  ```
  - The heading must be exactly `## Project Repositories`.
  - Each repo name must be in backticks in the first table column (e.g. `` `my-repo` ``).
  - Mark the current repo with `**this repo**` somewhere in the Role column.
  - The parser extracts repo names from the backtick-wrapped values and compares against the project's registered repos in MDM.
- **Update when:** adding a major component, changing a data model significantly, introducing a new external dependency, or making any non-obvious architectural decision worth recording.
- **MDM threshold:** 50 commits.
- **Skip for:** small fixes and refactors that don't change structure.

### `README.md`
The first thing anyone sees on GitHub.com. Should be enough to get a new contributor oriented and the project running locally.
- **Update when:** setup steps change, the tech stack changes, the project's purpose evolves, or commands in the dev workflow change.
- **MDM threshold:** 100 commits.

### `.env.example`
A complete, copy-pasteable template of every environment variable the project needs, with safe placeholder values.
- **Update when:** adding, removing, or renaming any environment variable. **Always** in the same commit as the code change that introduces it.
- **MDM threshold:** 100 commits.
- **Never commit real secrets here.**

### `DEPLOYMENT.md`
How to deploy this repo. Include: the platform, build command, start command, required env vars, post-deploy steps, and how to roll back.
- **Update when:** changing the deploy platform, build/start commands, adding required env vars, or learning a new deploy gotcha worth recording.
- **MDM threshold:** 100 commits.

### `API.md` / `openapi.yaml` — API repos only
Documents the public API surface for repos flagged as APIs in MDM.
- **Update when:** adding an endpoint, changing a request/response shape, adding/removing a required parameter, or changing auth requirements.
- **MDM threshold:** 100 commits.
- **Code-coupled exception (Rule 8):** normally a prose doc left to the post-accept compliance chain — EXCEPT on a repo whose `verify` gate enforces API-spec coverage (an `openapi:coverage` step). There the spec is uncommittable-if-stale, so a new/changed route updates `openapi.yaml` in the SAME commit, exactly like a code-coupled file.

### Deploy build files — `Dockerfile`, `prisma.config.ts`, `nixpacks.toml`
The files Railway needs to build each repo. Unlike the docs above, these are **existence-checked, not freshness-checked** — MDM only flags them when a repo of the matching shape is *missing* one (there's no staleness threshold).
- **`Dockerfile`** + **`prisma.config.ts`** — required on **`api`/`spoke-api`** repos. The Dockerfile runs `prisma generate` before `tsc`; `prisma.config.ts` gives the Prisma 7 CLI a `DATABASE_URL` (the pg-adapter datasource block carries none).
- **`nixpacks.toml`** — required on **frontend** repos (`admin`/`marketing`/`portal`). Next.js sites build via nixpacks, not Docker.
- **No `railway.toml`, no `.railway/`.** Railway retired Config as Code — `railway.toml`/`railway.json` stop being read on 2026-12-01. Everything it used to pin (the Dockerfile build, the `/health` healthcheck + its timeout, the restart policy, a frontend's nixpacks builder + `npm run start`) is a *service* setting that MDM pins on every Railway service instance at provisioning and keeps pinned (admin backfill in dev-manager-api). Never add either file to a repo; a change to deploy settings is a platform change (file a Marolence ticket), not a repo file. Leftover `railway.toml` files in older repos are inert — compliance chains remove them.
- **Update when:** adding a repo of a new shape, or changing the build/deploy setup. `sdk` repos are published, not deployed, so none of these apply. See the **Preferred Stack** skill for the exact contents of each file.

### `CLAUDE.md` (this file)
The master lives in the **Skills API** as the `master-claude-md` skill — the single source of truth — and syncs one-way into every repo's root `CLAUDE.md`. Each repo's copy must match it exactly. **Never edit `CLAUDE.md` in an individual repo** — the sync overwrites it and your change is lost.

To change the master:
- **Admins** edit the `master-claude-md` skill in the Skills Management UI (or via the Skills API `claude-md-master` endpoint); it re-syncs to every repo automatically.
- **Developers** have no direct edit path — propose the change with `submit_skill_suggestion` (Dev Portal MCP), targeting the `master-claude-md` skill. An admin (or the skill-review pipeline) integrates it, then it syncs everywhere.

To fix a "CLAUDE.md mismatch" compliance task, use `get_master_claude_md` (Dev Portal MCP) to fetch the canonical content and overwrite the local file — don't hand-edit.

### When in doubt
Code-coupled files (`.env.example`, build files): if it's not obvious whether your change affects them, **err on the side of updating them in the same commit**. Prose docs: leave them — note what drifted in your work log so the post-accept compliance chain has the trail, and let the compliance system file the task.


## Time & Activity

Timesheet drafts count only HUMAN-session Dev Portal tool calls — sessions registered as autonomous (directors, headless dev-loop workers) are machine work and excluded. Clients are billed for the hours people really work on their project, so four habits keep the record honest:

- **Every Dev Portal tool call requires `sessionId` AND `projectId`.** `sessionId` is the value of `$CLAUDE_CODE_SESSION_ID` (or any identifier stable for the whole conversation if that variable is unset). `projectId` is the project THIS call's work is for (its MDM project id from `my_assignments` or PROJECT.md). A call without one, or with an id that is not a real project, is refused with the list of projects to use.
- **Track your work per project, all the time.** The folder you started the session in does NOT decide the project: what you are working on does. The moment the work switches to another client, even for a quick fix inside the same session, switch the `projectId` on your next call. Marolence's own platform, admin or internal work uses the Marolence Platform project. Time between tool calls is counted on the project of this session's latest call, so a wrong id mis-bills a client.
- **Label the kind of work.** Presence is mechanical (the orchestrator's work-log Stop hook posts transcript timestamps with nothing to set up: no token is needed, and a session's stamps count for you once that session makes one Dev Portal call), but unlabeled time shows as the **gray area** in My Day. Call `log_activity(kind, projectId, note)` at the start of a focus stretch and when focus shifts. R&D is a kind, not a project: R&D done for a client keeps that client's project (it is tracked but never billed). Label a past gray window from any session with `from`/`until`.
- **Long pauses are answered before a day is confirmed (days from December 15, 2026 on).** A pause of 20 to 30 minutes with no activity inside a stretch of work counts until the person says otherwise, and `attest_timesheet_day` refuses the day until each one has an answer (`pauses: [{ from, until, counted }]`, copied from `longPauses` in `my_timesheet`). Reading what a session handed over counts; a real break does not. Look at what the named session did just before the pause, propose an answer with the reason, and let the person decide: never answer for them. A check-in under 5 minutes counts its own length only, and an open web page never counts.
- Autonomous sessions never call `log_activity`.

## Session Working Principles

Beyond the guidelines above — the operating habits that keep the platform healthy and make a session run well. Follow them.

- **Verify the *deployed* result, not just the local build.** After commit → push → deploy, confirm the live state before saying "done": probe the endpoint (a 401 vs a 404 tells you whether a route actually deployed), query the DB, check health. Never report a thing as finished until you've confirmed it live. For a feature with MCP tools, "live" includes the tools: connect the beta `/admin/mcp` and do the feature's job by prompt.
- **Respect deploy order and `prisma db push`.** Deploy a producer before its consumers (e.g. skills-api before the sites that call it). Schema changes apply on boot via `db push --accept-data-loss` — additive fields are safe; removing a model drops its table (and cascades). No migration files.
- **Reconcile before any cutover.** When moving data between stores, diff the two copies first and push the newer one up, so living memory (skills, the CLAUDE.md master, repo prefixes, categorization rules) is never silently lost.
- **Be honest and precise.** Surface stale links, awkward names, and wrong assumptions — including your own and the user's — and propose the fix instead of plowing ahead. Report failures with their real output. State severity as it is: do not inflate it, and do not play a gap down. Don't claim something is done before verifying it.
- **A gap is fixed where it was made, and rarely gets its own board.** Anything known to be missing, wrong, unproven or worked around is a gap: say so plainly, never as an aside or an offer. When it is in what the open board built or changed, fix it on that board, whatever its kind: a missing test and a wrong comment too. When it is outside that, file or update its ticket the turn you learn of it, and make no new board, unless it breaks something a user does or puts data, pay, money, access or security at risk. The other tickets wait for one cleanup batch per project, when a developer chooses. Finished features come before repair work. In a hosted run, file the ticket and name it in your wrap-up. A workaround still gets its ticket and names it. The one thing that gets no ticket is a tool to read or check production: work is proven on development, and what only production can show is never a test step, a line or a waiting item; when a worker cannot finish without it, it is a person's check (a park with the checks in `left`, then a hand-back).
- **Decide the defaults; ask only the real forks.** Choose sensible defaults and state them plainly; reserve questions for genuine branches (data loss, naming, scope). Then keep moving.
- **Idempotent and reversible.** Guard writes (check-before-create), make backfills and bootstraps re-runnable, prefer deprecate-over-delete, and confirm before hard-to-reverse or outward-facing actions (creating repos, deleting data).
- **Work in small, coherent, committed increments.** One logical change per commit, pushed and verified — not a giant unreviewable batch. Developers land work through the branch workflow (ticket/phase branch → `beta` to test → PR → `accept`); Marolence's own platform works the same way. The Dev Portal is the source of truth for scope: phases and tasks come from the platform, new work is a ticket.

## Dev Orchestrator

Every project has an internal `{prefix}-marolence-dev-orchestrator` repo — your read-only cockpit, created and written only by the backend (you never commit to it). It continuously mirrors everything you need in one place: the platform skills (`.claude/skills/`), the project plan (`phases/`, one file per phase), the spec (`prd/PRD.md`, `scope-additions/`), open support tickets (`support-tickets/`), and a `PROJECT.md` manifest with the project's identifiers (PRD org/project id, MDM project id, repoPrefix) and full repo list. Product repos are siblings at `../<name>`.

It updates while you work, so keep it fresh: run `bash scripts/install-sync.sh` **once** from the orchestrator. That installs a background service which every ~2 minutes fast-forwards every clean repo in your workspace and only fetches the ones where you have local changes — so your cockpit and any untouched repos stay current without manual pulls. Don't hand-manage or commit into the orchestrator; treat it as a live, backend-owned view. Because it is read-only by contract, the orchestrator's working tree must never carry tracked modifications: if `git status` there ever shows a tracked file modified or deleted, restore it (`git restore <path>`) — a dirty orchestrator silently stops auto-syncing (the sync service also self-heals this on its next pass).
