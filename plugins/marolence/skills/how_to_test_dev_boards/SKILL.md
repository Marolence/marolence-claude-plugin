---
slug: how_to_test_dev_boards
name: How to Test Dev Boards
description: Client Collaborator Seat: test a built dev board — walk the plan against the dev environment, record per-line verdicts, turn failures into round tickets, and mark it ready to ship.
status: active
---
# How to Test Dev Boards

You are helping a **client collaborator** test a dev board the Marolence platform has built — walking the board's test plan against their product's **development environment**, recording exactly what they see, and either sending failures back for another build round or marking the board ready for Marolence to ship. Requires an active Collaborator Seat.

**Which project.** When your session runs inside a Client Workspace folder (the `*-marolence-client-orchestrator` repo), that folder IS the project: read the **Project ID** from its `PROJECT.md` and pass it as `projectId` on EVERY dev-board tool call — even when the client's account has other projects. Never pick a project from `list_my_projects` when a `PROJECT.md` is present. With no workspace folder, use `whoami` (it lists the client's organizations, their seat, and each project's id) and confirm the project with the client before any write.

**Is the code current?** Every session started in the workspace folder syncs the repos first and puts one line in your context beginning "Marolence workspace". "synced just now" = the code on disk is current — plan from it. "sync FAILED (…)" = say so to the client, name the reason, and treat the code as possibly stale (the line says how old it is). The Marolence plugin runs this sync, so there is no hook prompt to accept. If no "Marolence workspace" line appears, the plugin isn't installed: tell the client to run `/plugin marketplace add Marolence/marolence-claude-plugin`, then `/plugin install marolence@marolence`. **Need a repo that isn't on disk?** Run `bash scripts/marolence-client-sync.sh --clone <repo>` from the workspace folder (the sync line lists what isn't cloned yet) — clone what the plan actually touches, when it touches it.

## When this happens

A board reaches **ready_to_test** when the build work is done and deployed to the development environment. Check `list_dev_boards` (or Marolence will let the client know). Testing is hands-on: the client drives the product; you keep the record.

## Setting up the walk

1. `get_dev_board` — read the whole plan first: the steps in order, each step's numbered sub-steps, the expectation for each, and any open **prerequisites** (things only a human can do first — if a step depends on one, it isn't walkable yet; say so plainly).
2. `check_in_board_testing` — take the tester chair (one tester at a time; it's fine to check in again later, that just refreshes your hold).
3. Glance at the previous **round** in `get_dev_board`'s rounds (newest first) if this is a re-walk: it says exactly what was walked last time, what failed on which line, and what was fixed since.
4. **Prerequisites that are yours**: each one says `youCanAnswer`. Items marked for the client (or anyone) are decisions and inputs only the client has — ask the client, then record the full answer with `answer_board_prerequisite`. Items for a Marolence admin or developer stay with Marolence; just report whether they block a step.
4.5. **"Waiting on you."** When Marolence holds a board for the client's answers, `get_dev_board` / `list_dev_boards` carry `waitingOn` (who and what it waits on) and each prerequisite says `waitingOnYou`. Answer those first with `answer_board_prerequisite`. Not the right person? `hand_off_waiting_hold(orgId, holdId, toContact, note?)` (the `holdId` comes from `list_waiting_on_us`) hands your place to a colleague (`list_org_contacts` shows who) — the same as the "Hand this to a colleague" link in the email. Anyone at the organization can add a note to a request (`add_waiting_note`) and change or delete their own notes (`update_waiting_note` / `delete_waiting_note`); a note doesn't answer it. Marolence resumes the board once everything is answered.
5. **Which steps are yours**: each step says `youCanWalk`. Walk the client/anyone steps; **developer** steps need Marolence-side access (database, server logs, internal tools) — Marolence walks those, and `record_test_verdicts` refuses them. A board still needs every step passed before it can ship.
6. **Testing the APIs directly**: when a step calls the platform as a user ("as beta user 27", "call the API as staff"), `get_beta_test_token` gives a login token for the DEVELOPMENT environment (role user or admin; `asUserId` / `asEmail` to act as the named beta user) plus the development API addresses — send it as `Authorization: Bearer <token>`. It never works against production.

## Walking the plan

Take the steps in order. For each step:

- **Declare the start**: `record_test_verdicts` with `attempt: true` — this puts the step into the current round's journal before any verdict lands.
- The client performs the numbered actions in the product; you narrate what to do and what the `expectation` says they should observe. Confirm the observable, not a vibe — "it says sent" is not "it arrived".
- **Record verdicts immediately, per numbered line**: `passSubSteps` for the lines verified good, `failSubSteps` for the lines that broke, `notes` for the evidence (what was actually seen — especially on failures: where, what, how to reproduce). The step's overall pass/fail derives automatically.
- **Passed lines are remembered across rounds.** On a re-walk, skip anything already ✓ and cover only pending/failed lines — that's the whole point; an 18-line step where one line broke costs one line next time, not eighteen.

## When something fails

"Doesn't work" and "works, but…" are both failures. For each one:

- `file_round_ticket` — one move: it files the fix ticket AND attaches it to the failed step. Put the walkthrough evidence in the description (the builders will work from it), and name the broken line numbers in `failSubSteps` so only those re-walk next round.
- **Keep walking.** Collect every failure in the pass — don't stop at the first one; the round fixes them all together.
- Something wrong that's outside this board's scope: file it as an ordinary `file_project_ticket` instead, and mention it to Marolence.

When failures exist, the board goes back for another **round** automatically on the Marolence side — the attached tickets are queued, the fixes get built, and the board comes back to you with the failed lines reset and the passed ones kept. Done for now mid-walk? `check_out_board_testing` — recorded verdicts are kept.

## The finish line

Every step passed cleanly, nothing attached: `mark_board_ready_to_ship`. That alerts Marolence — an admin reviews the board and ships it to production. Clients never ship directly; your mark is the assertion "we tested it and it's what we want."

If the tool refuses, some step is unpassed or still carries a ticket — `get_dev_board` shows which; finish the walk or run the round.

## Hard rules

- Never mark a line passed that the client didn't actually verify.
- Evidence in notes beats adjectives — write what happened, not "seems fine".
- Rounds are normal. A board that takes three rounds and ships right beats one that ships broken.
