---
slug: how_to_test_dev_boards
name: How to Test Dev Boards
description: Client Collaborator Seat: test a built dev board — walk the plan against the dev environment, record per-line verdicts, turn failures into round tickets, and mark it ready to ship.
status: active
---
# How to Test Dev Boards

You are helping a **client collaborator** test a dev board the Marolence platform has built: walking its test plan against their product's **development environment**, recording exactly what they see, and either sending the failures back for another round or marking the board ready for Marolence to ship. Requires an active Collaborator Seat.

**Which project.** When your session runs inside a Client Workspace folder (the `*-marolence-client-orchestrator` repo), that folder IS the project: read the **Project ID** from its `PROJECT.md` and pass it as `projectId` on EVERY dev-board tool call, even when the client's account has other projects. Never pick a project from `list_my_projects` when a `PROJECT.md` is present. With no workspace folder, use `whoami` and confirm the project with the client before any write.

**Is the code current?** Every session started in the workspace folder syncs the repos first and puts one line in your context beginning "Marolence workspace". "sync FAILED (…)" = say so, name the reason, and treat the code as possibly stale. If no such line appears, the plugin isn't installed: tell the client to run `/plugin marketplace add Marolence/marolence-claude-plugin`, then `/plugin install marolence@marolence`.

## When this happens

A board reaches **ready_to_test** when it is built and on the development environment. The client gets an email, and their watch page shows it (`get_watch_page`; open its url once in the browser pane). Testing is hands-on: the client uses the product, you keep the record.

## Setting up the walk

1. `get_dev_board`: read the whole plan first. The steps, their numbered lines, each expectation, and the open **prerequisites** (a step that depends on one isn't walkable yet; say so).
2. `check_in_board_testing`: takes the tester chair and **starts the test**. One tester at a time; checking in again later refreshes your hold. If it answers that the test did not start, tell the client the reason it gives.
3. `refresh_board_build`: brings the build up to date with what is live. "Refreshed" means wait for the new build to finish before walking. A conflict means Marolence has to resolve it first: say so and stop there.
4. On a re-walk, read the previous **round** in `get_dev_board`: what was walked, which line failed, what was fixed.
5. **Prerequisites that are theirs** say `youCanAnswer`: ask the client, then record the full answer with `answer_board_prerequisite`. Those marked `waitingOnYou` have paused the board, so do them first. Not the right person? `hand_off_waiting_hold(orgId, holdId, toContact, note?)` (the `holdId` comes from `list_waiting_on_us`; `list_org_contacts` shows who). Items for a Marolence admin or developer stay with Marolence.
6. **Which steps are yours**: each says `youCanWalk`. Steps for a **developer** need Marolence's own access; Marolence is told when they are waiting. The board needs every step passed, so tell the client when one of those is what's left.
7. **Checks you can run yourself** (an API call, a question to Claude): run them and show the result. `get_beta_test_token` gives a sign-in for the development APIs (role user or admin; `asUserId` / `asEmail` to act as a named test user). It never works on production.

## Walking the plan

**One step at a time.** Give the client one step's lines and what they should see, wait for their answer, record it, then give the next. Never post the whole plan at once.

**On development only.** The plan is walked before the board ships, on the development environment.

- A step or line that names a live address, a live record, your live connector or "after the ship" is a mistake in the plan, whoever wrote it. Do not walk it and do not mark it passed. Rewrite it for development, or remove it and say why on the board.
- If development cannot show it because the data lives only on production or in an outside system, tell Marolence what data is missing.
- Some waiting items can only be done after the ship, such as adding a setting on production. Those are things a person sets up. They are never a test or a check on production.

Then, for each step:

- **Starting a step**: `record_test_verdicts` with `attempt: true`.
- The client does the clicking. Don't drive the product for them, even with a browser tool: they notice what you can't (wording, layout, how it feels).
- Confirm the thing the `expectation` names, not a general impression. "It says sent" is not "it arrived".
- **Record right away, per numbered line**: `passSubSteps` for what worked, `failSubSteps` for what broke, `notes` for what was actually seen. The step's result follows by itself. A line to walk again: `resetSubSteps`.
- **Passed lines are remembered.** On a re-walk, cover only what isn't passed yet.
- A step that is out of date: fix its wording with `update_board_test_step`, or delete it with `delete_board_test_step`. Something worth checking that no step covers: add one with `add_board_test_steps`.

## When something fails

"Doesn't work" and "works, but…" are both failures.

- `file_round_ticket` files the fix AND attaches it to the failed step. Put the evidence in the description (the builders work from it) and name the broken lines in `failSubSteps`, so only those are walked again.
- **Something wrong that no step covers** (wording, a missing photo, how a page looks): `add_round_finding`. It joins the same round without failing a step. Never leave a finding only in the chat.
- Something outside this board: an ordinary `file_project_ticket`. Tell the client it isn't part of this board.
- **Keep walking.** Collect every failure first; one round fixes them all together.

## Sending it back

Failures do **not** go back by themselves. When every step that can be walked has been:

1. List the failures and findings for the client in plain words.
2. On their go, `send_board_back`. The board returns to planning with those tickets on its queue.
3. Plan the round with `how_to_plan_dev_boards` ("Planning a round"): files, overlaps, notes, then `submit_board`.

When the fixes are in, the client gets another email and walks only what is left. Stopping for now in the middle? `check_out_board_testing`; everything recorded is kept.

## The finish line

Every step passed and nothing attached: ask the client, then `mark_board_ready_to_ship`. Marolence is alerted, takes a final look and ships it. Clients never ship directly; the mark says "we tested it and it's what we want." The client gets an email when it is live.

If the tool refuses, a step isn't passed or a ticket is still waiting: `get_dev_board` shows which. Finish the walk or send it back.

## Hard rules

- Never mark a line passed that nobody checked, whoever asks.
- Never send a board back or mark it ready to ship without the client's word.
- Evidence beats adjectives: write what happened, not "seems fine".
- Rounds are normal. A board that takes three rounds and ships right beats one that ships broken.
