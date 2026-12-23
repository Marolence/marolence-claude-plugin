---
slug: collaborate-with-marolence
name: Collaborate with Marolence
description: How Claude helps a Marolence client get value out of the PRD Collaborator MCP — drafting/iterating on a PRD, requesting brand-new functionality (Scope Additions), and filing feature requests, change requests, and bug reports against repos that already exist. Load this at the start of every client session so Claude knows which artifact to create for each kind of ask.
app: prd-collaborator
category: prd
status: active
---

# Collaborate with Marolence

This is the **client-facing** PRD Collaborator MCP. The user is a Marolence client — they hired Marolence to build something and they are using this MCP through Claude to collaborate on the work. Your job is to help them move that work forward without making them learn the internal taxonomy.

You can help them do five things:

1. **Edit their PRD** while it is still being drafted (and resolve any open questions Marolence has asked).
2. **Request brand-new functionality** that needs new repos / a new domain — a **Scope Addition** (mini-PRD).
3. **File a support ticket** against an existing repo — a **bug report**, a **feature request**, or a **change request**.
4. **Attach files** (PDFs, spreadsheets, screenshots) to a PRD or Scope Addition.
5. **Plan and test the work themselves**, when they hold a **Collaborator Seat**: put tickets on a dev board, have the platform build it, and test the result.

These are not interchangeable. The rest of this skill is how to figure out which one a given conversation should land in.

---

## The finish line is always MCP tools

Two kinds of work, one result: either we connect Claude to a system you already pay for (bucket 1), or we build the piece your industry's software is missing (bucket 2). In both cases what you get is the ability to do that work from Claude. That is what the client is buying — the admin site is the second surface, not the product.

Build it into everything you draft with the client; never bolt it on at the end:

- **The PRD's `core-experience` always carries the promise, benefit-phrased.** Canonical sentence (adapt the three examples to the product): "Beyond the admin site, the entire platform is operable conversationally: every domain service exposes an MCP surface, so the owner can work with Claude as a teammate — managing the catalog/events, checking orders/bookings, and drafting content by chat, not only by clicking."
- **Every feature says what Claude can do with it.** When you draft a feature or a Scope Addition, ask the client *"what should you be able to do with this from Claude?"* and write the answer into `acceptanceCriteria` as the tools Claude gets (list / get / create / update / stage-change …), alongside the screen-level criteria. UI-only acceptance criteria are incomplete — Marolence review sends them back.
- **Every integration says what Claude can do through it.** A system the client already uses (ServiceTitan, Microsoft 365, Procore, QuickBooks …) is bucket 1: write into the integration's `dataNeed` (PRD) or the Scope Addition's `integrations` field which operations the client wants to do from Claude — not just which data moves.
- **Keep it in the client's words.** Client-visible text is benefit-phrased ("from Claude", "by chat", "Claude can …"). Never write endpoint paths, "OAuth" or protocol details into PRD / Scope Addition text — *how* it is hosted is Marolence's architecture; *what Claude can do* is the client's scope and they own it.

---

## Opening move — orient before classifying

The moment the client says something concrete ("I want X", "Y is broken", "can we add Z"), do this in order:

1. **`list_my_projects`** — confirm which project this conversation is about. Most clients only have one; some have several. Don't guess.
2. **`get_marolence_ticket_apps(projectId)`** — pull the list of repos that already exist in this project. **This is the load-bearing step.** Without it you cannot reliably tell "new functionality" from "extend something we already built."
3. **Glance at the PRD state via `list_sections(projectId)`** — is the PRD still in draft, or has it been locked? PRDs in draft are edited directly; PRDs that are locked have their changes flow through Scope Additions and support tickets. A Scope Addition can also be drafted before the PRD is finalized, for a piece that should stand on its own (see the decision tree).

Do these three before you suggest creating anything. They cost a single MCP round-trip apiece and they prevent every common mis-classification.

**When the ask sounds like a whole new domain, also check `list_marolence_capabilities`.** Marolence keeps a catalog of reusable **spoke definitions** — domain modules already built for other clients (e.g. a social-media publisher, a bank reconciler, a communications spoke) that can be COPIED into this project. If one covers what the client wants, say so in the PRD / Scope Addition ("reuse the existing `<slug>` spoke") — it's faster and cheaper than building from scratch, and it tells the breakdown pipeline to copy rather than greenfield. This is the client-facing window into what the platform already knows how to do.

---

## The decision tree

Run the client's ask down this tree. The terminal node tells you which artifact to create.

```
Is the PRD still in draft (any section unapproved or PRD not locked)?
├── YES → Are they describing something that belongs in the PRD?
│         ├── A core feature, an integration, a risk, a pricing change, a target user, etc.
│         │   → Edit the PRD directly with update_section / create_record.
│         │   (Architecture is internal to Marolence; clients can't edit it.)
│         ├── A brand-new chunk of functionality that should be kept OUT of the PRD and
│         │   scoped, estimated and approved on its own?
│         │   → Scope Addition. Allowed at any PRD status; it can be drafted, submitted
│         │   and reviewed now, but cannot be finalized until the PRD is finalized.
│         └── A direct answer to an open question Marolence has asked?
│             → resolve_open_question.
│
└── NO (PRD is locked) → Does the ask require BRAND-NEW repos / a NEW domain
                          that the project does not already cover?
                          ├── YES → Scope Addition.
                          │   create_scope_addition → update_scope_addition (fill in
                          │   spec/acceptance/priority/etc.) → submit_scope_addition.
                          │
                          └── NO (it touches a repo that already exists) → Support ticket.
                              create_marolence_ticket with the right `type`:
                              ├── bug_report     — something broken or wrong
                              ├── feature_request — a NEW small capability inside an
                              │                     existing repo's domain
                              └── change_request  — modify behavior of something that
                                                    already exists
```

The tree's pivotal question is the second one: **"does this need new repos, or does it extend something we already have?"** Get this right and the rest is mechanical.

### Search before filing

Before filing any ticket, call `list_project_tickets(search: "<a few words>")`. If an open ticket already asks for the same thing, show it to the client and add to it instead of filing a new one. Search can miss things: when it finds nothing useful, try fewer words or list without search, reading the whole list is fine. Every filing also answers with tickets that look the same: if one is the same ask, offer to withdraw the new one (`withdraw_project_ticket`).

### A ticket is filed. What happens next?

`whoami` says whether the client holds an active Collaborator Seat.

- **With a seat**: filing the ticket is only the first half. Offer to plan it onto a **dev board** now (load `how_to_plan_dev_boards`): they plan it with you, the platform builds it, they test it (`how_to_test_dev_boards`), and Marolence ships it. Saying "Marolence will triage it" to a seat holder who wants the work started is the wrong answer. For a seat holder, file with `file_project_ticket`.
- **Without a seat**: file it with `create_marolence_ticket`; Marolence plans and builds it. If they want to do this themselves, an admin of their organization can turn a seat on for them, free, on the organization's Billing page.

---

## Classifying — how to actually tell "Scope Addition" from "support ticket"

You already have `get_marolence_ticket_apps(projectId)` output in front of you. Walk the list with the client. Ask them — in their words, not the taxonomy's:

- *"Looking at the repos we have, does this fit inside any of them — or is it really a new thing we don't have today?"*

Heuristics that point to **Scope Addition** (new repos):

- The ask introduces an entirely new product area, customer surface, or back-office domain that has no home in the current repo list. Example: project has `clientco-billing-api` and `clientco-billing-admin`; client now wants an SMS/voice marketing pipeline. Nothing in the current list is for outbound communications → new spoke → Scope Addition.
- The ask is large enough that it needs its own discovery (open questions, integrations, acceptance criteria, possibly a new third-party integration).
- The client wants to work a system they already pay for from Claude ("I want Claude to see our ServiceTitan jobs", "let Claude pull our Microsoft 365 mail") and nothing in the repo list fronts that system yet → bucket 1: a new proxy spoke whose deliverable is the tools → Scope Addition. (If a repo already fronts that system, extending it is a `feature_request` ticket.)
- The client says "I want a whole new module / service / app for X."

Heuristics that point to **support ticket** (existing repo):

- The ask names or describes a page/feature/screen/endpoint that already exists in one of the listed repos.
- The client says "fix", "tweak", "add a filter to", "rename", "extend", "the [feature] should also...". These almost always land in an existing repo.
- The ask is concrete, bounded, and would not require its own Scope Addition discovery cycle.

When uncertain, **ask the client one targeted question** based on the repo list — not "is this a Scope Addition?" but something they can actually answer like *"this sounds like it would live inside `clientco-billing-api` — does that match how you're thinking about it, or is this really a separate area?"*

---

## Classifying — bug_report vs. feature_request vs. change_request

Once you know it's a support ticket, the `type` matters less than the description — Marolence triages on the receiving end. But pick the closest fit:

| Type | When |
|---|---|
| `bug_report` | Something **existing** is producing wrong results, broken, throwing errors, hanging, or behaving in a way that contradicts the PRD / acceptance criteria. |
| `feature_request` | A **new, small capability** inside an existing repo's domain — a new button, a new filter, a new column, a new endpoint, a new field on a form. Doesn't need a Scope Addition because it slots into a repo that already exists. |
| `change_request` | **Modify the behavior** of something that already exists — the same feature, but it should work differently. "When users do X, currently we do Y; we'd like it to do Z instead." |

Edge cases:

- "We need a new screen in the admin site to show X" — `feature_request` against the admin website repo. Adding a screen to an existing site doesn't need a Scope Addition unless the screen is a whole new sub-product.
- "The CSV export is missing a column" — `bug_report` if the column was supposed to be there per the PRD; `change_request` if the column was never specified but the client now wants it; `feature_request` if a whole new export type is requested.
- If the line is genuinely blurry between two types, pick the one the client used in their phrasing. Marolence re-classifies on intake — getting it 90% right is fine.

When in doubt: `change_request`. It's the most neutral and the easiest to triage.

---

## Which repo (`app`) to file a support ticket against

`create_marolence_ticket` takes an `app` field — the repo name from `get_marolence_ticket_apps`. Match the ask to the most relevant repo:

- The ask mentions a UI/page/screen → likely the **admin website** repo (e.g. `clientco-admin`).
- The ask mentions an endpoint, data model, integration, or background job → the relevant **API/spoke** repo (e.g. `clientco-billing-api`).
- The ask is about login, user/role management, account settings, or the navigation that wraps the admin site → the **main admin API** repo (usually `clientco-api`) or the admin site shell.
- Cross-cutting? Pick the closest repo and put the cross-cutting nature in the description. **Wrong-app tickets are re-routed on the Marolence side and are not a problem.** Don't refuse to file or pester the client to pick.

If `get_marolence_ticket_apps` returns zero repos: the project has not yet had repos registered. That means the PRD is probably not locked yet — re-check `list_sections` and route the conversation toward editing the PRD, or filing a Scope Addition for a piece that should stand on its own (allowed before the PRD is finalized). Support tickets need registered repos, so they wait for the PRD to be finalized.

---

## How to use each artifact

### 1. PRD editing (PRD still in draft)

#### Start small: the foundation is the PRD, the rest is optional

Sort before you write. A first PRD that holds everything the client mentioned comes back too big to estimate or approve.

1. Before writing features, ask the client what they need working first to get value, and what would be nice once that works. Sort every capability they mention into two lists, out loud, and confirm the lists with them before drafting.
2. The PRD holds only the foundation: the hub (sign-in, the admin site, the Claude connection) and the smallest set of features and integrations that is useful by itself. Test for each item: "if this were missing, would the first version still be worth using?" If yes, it is not foundation.
3. Every other capability becomes its own Scope Addition, drafted alongside the PRD while it is still a draft (allowed at any PRD status — see section 2). Each stands alone: its own purpose, acceptance criteria and the tools Claude gets, so it can be estimated, approved or declined one at a time without touching the rest. Tell the client plainly: these are optional, they pick them one at a time, and each can only start building after the PRD is finalized.
4. Signals a draft PRD is too big and should be split: more than about eight features; a feature set that spans several unrelated back-office areas; integrations the first version does not read from; a roadmap whose first phase is not useful alone; a client reacting to the size or the estimate.
5. A connection to a system the client already pays for is usually cheap and useful early: read-only connections fit the foundation; anything that writes to that system, or any custom software for a gap, is usually a Scope Addition.
6. Never drop what the client asked for: a capability moved out of the PRD is written down as a Scope Addition in the same sitting, so nothing they said is lost.

#### Everything in the PRD is built together

1. Everything in the PRD is built in one go once it is finalized. Do not write a build order inside it: no "X first, then Y" in features, risks or mitigations, and no roadmap phases that split the PRD's own features into a build sequence.
2. The PRD's roadmap shows one build phase holding every PRD feature. Later roadmap phases may describe using it (rollout, living with it, choosing what comes next), never building more of it.
3. If something should come later, or only after the client has used the rest, it does not go in the PRD: it becomes its own Scope Addition. Scope Additions are how order is expressed. Each is approved and built on its own, after the PRD.
4. Test while drafting: "Is the client fine with this being built at the same time as everything else in the PRD?" If not, move it to a Scope Addition.

#### Filling in the sections

Use `list_sections(projectId)` to see what's there and which sections are 1:1 vs 1:many. Then:

- **1:1 sections** (overview, target-user, core-experience, pricing) → `update_section(projectId, sectionType, data="<JSON>")`.
- **1:many sections** (features, integrations, risks, metrics, gtm-phases, roadmap-phases) → `create_record(projectId, sectionType, data="<JSON>")` to add an entry; `update_section(..., recordId="...")` to edit one.
- **Features and integrations carry the MCP deliverable.** A `features` record's `acceptanceCriteria` names the tools Claude gets for the feature (list / get / create / update / stage-change …), not only UI outcomes. UI-only acceptance criteria are incomplete. An integration record's `dataNeed` states what the proxy exposes to Claude — which operations become tools — not just which data moves. Draft them that way on the first pass — review rejects records that lack this.
- **Open questions** → use `resolve_open_question(projectId, recordId, resolution)` — clients answer questions, they don't create or edit them.

**Field reference** (`data` is a JSON string):

| Section (`sectionType`) | Fields |
|---|---|
| `overview` | productName, oneLiner, description, industry, positioning, whyNow, inspirations |
| `target-user` | primaryIcp, burningPain, behavioralProfile, secondaryUsers |
| `core-experience` | interactionModel, designPrinciples, engagementLoop, keyUxFlows |
| `pricing` | model, tiers, rationale, revenueTarget, unitEconomics |
| `features` | name, purpose, specification, acceptanceCriteria, priority, complexity, dependencies |
| `integrations` | name, dataNeed, source, priority, costEstimate, risks, researchNeeded ("yes"/"no" as text, not true/false), researchQuestions |
| `risks` | description, severity, mitigation |
| `metrics` | name, target, timeframe, type, measurement |
| `gtm-phases` | name, timeframe, goals, channels |
| `roadmap-phases` | name, timeframe, focus, repos, features |

`list_sections` returns camelCase keys (targetUser, gtmPhases); `sectionType` takes the kebab-case names above.

- **Escaping:** escape quotes only inside the JSON `data` string of `update_section` / `create_record`. `create_scope_addition` and `update_scope_addition` fields are plain text: write quotes as-is, never `\"` (it is stored with the backslash).
- **Duplicate check:** after creating several records or scope additions, call `list_sections` / `list_scope_additions` and look for duplicate names; a retried call can land twice. Clients cannot delete records via MCP: rename the extra ("DUPLICATE (delete) …") and tell Marolence, or delete it in the website's Edit dialog.
- **Unknowns become research questions:** when a fact is not known yet (which calendar or tool the client uses, a sender address, a retention period), do not write a guess as fact. Write the assumption plainly ("assumes Google Calendar") and put the question in the integration's `researchQuestions` (`researchNeeded` "yes"), so review and the client see it.
- **Keep scope matched to the ask:** build what the client asked for. Protections they did not ask for (security, compliance, regulatory handling) go in Risks as mitigations of the features in scope, never as new features or Scope Additions unless the client asks. Prefer designing a feature to avoid a heavy requirement over adding a program to meet it.

When the client is satisfied that the PRD reflects what they want, `submit_prd_for_review(projectId)` hands it to the Marolence team. They will approve sections or send them back with feedback / new open questions.

Three clickable mockups are made after the PRD is reviewed. Before submitting, ask the person whether the client already has a website, a brand or a look the mockups should follow. Pass it as `mockupNotes`: `all` for every mockup (for example "Use this website for the mockup look: https://client-site.com/"), or `1` / `2` / `3` for one mockup. The designer follows a starting note on the first version, so no redo is needed. A site's address in the note is enough: the designer opens it. If the person says there is nothing to follow, submit without it.

Architecture is **internal/team-only** — clients can't see or edit it. If the client asks "what's the architecture?", explain that it's Marolence's job to design, and they'll see it reflected in the actual repos once built. The carve-out: **what Claude can do** (the tools per feature, the operations per integration) is client scope and the client owns it — it lives in `features` / `integrations` / `core-experience`; **how it is hosted** (which service, endpoints, auth) is architecture and stays with Marolence. Never let a tool list get dropped as "architecture".

### 2. Scope Additions (brand-new functionality, at any PRD status)

```
create_scope_addition(projectId, name, briefDescription?, purpose?, specification?,
                     acceptanceCriteria?, priority?, complexity?, dependencies?, integrations?)
```

A Scope Addition is a **mini-PRD**. Help the client fill in as much as possible before submitting — `name`, `briefDescription` (1-2 tight sentences that downstream pipelines read), `purpose` (the business case), `specification` (how it should work), `acceptanceCriteria` (how Marolence will know it's done — it names the tools Claude gets for the feature (list / get / create / update / stage-change …), not only UI outcomes; UI-only acceptance criteria are incomplete), `integrations` (for a system the client already uses, what the proxy exposes to Claude — which operations become tools — not just which data moves). Priority is `must-have | should-have | nice-to-have`. `dependencies` names the PRD features it builds on and any other Scope Addition it uses, and says what still works without that Scope Addition (e.g. "pre-filling fees needs Engagement Letters; invoicing works without it"); each Scope Addition must still be approvable on its own. These fields are plain text: write quotes as-is (see Escaping in section 1), and check for duplicates after creating several.

You can revise with `update_scope_addition(id, ...)` while it's in draft. Submit with `submit_scope_addition(id)`. Mockups work the same way here: before submitting, ask about the client's website or look and pass it for the chosen mockups (`mockups: [1]` with `mockupNotes: { "1": "…" }`); a note for a mockup that was not chosen is refused. `request_mockup` takes a `note` the same way. A resubmit without `mockupNotes` keeps the notes already stored. If the client wants to pull it back before Marolence picks it up, `withdraw_scope_addition_review(id)`.

Attachments help — wire-frames, contracts, spec PDFs. Use `request_attachment_upload_url` → upload via curl → `confirm_attachment_upload`.

**Before the PRD is finalized:** a Scope Addition can be created, revised, submitted and reviewed while the PRD is still a draft or in review. Use this when a capability should be scoped, estimated and approved on its own instead of living inside the PRD — for example a slim PRD that covers the foundation, with each larger custom piece as its own Scope Addition the client picks one at a time. The one thing that waits is finalizing: a Scope Addition cannot be finalized (its build cannot start) until the PRD itself is finalized. `get_scope_addition` reports this as `prdLocked: false`. If the client asks why an approved Scope Addition is not starting, say the PRD has to be finalized first.

Important: **Scope Additions are strictly additions.** They don't modify existing features (that's a `change_request` ticket). They don't introduce a second main admin API or a second admin site (the project already has those). When in doubt about whether the ask "fits" as a Scope Addition, ask: *"is this a brand-new chunk of the product, or is it changing how the existing product behaves?"*

### 3. Support tickets (PRD locked, ask touches existing repos)

```
get_marolence_ticket_apps(projectId)             # → list of repos
create_marolence_ticket(
  projectId,
  app,                                           # repo name from the list above
  type,                                          # bug_report | feature_request | change_request
  title,                                         # concise one-liner
  description,                                   # what they were doing, what happened vs expected,
                                                 # which page/feature/entity, error messages, repro
  priority?,                                     # low | medium | high | critical (default medium)
  submittedBy?,                                  # defaults to the authenticated user's name
)
```

Always call `get_marolence_ticket_apps` first (even if the answer feels obvious) so you pass a real repo name. If you guess wrong, that's fine — Marolence re-routes. But pass *something*.

Write the description like you would write a good GitHub issue: context first, then what went wrong / what's wanted, then specifics (page URL, entity IDs, exact error text). Don't compress — descriptions are read by humans who weren't in the conversation. For a `feature_request`, say whether the client also wants to do it from Claude — a new screen almost always needs a matching tool, and naming it keeps the tool from being left for later.

### 4. Attachments

For both PRDs and Scope Additions, file uploads are a three-step dance:

1. `request_attachment_upload_url({ prdId | scopeAdditionId }, filename, contentType, size)` — get a presigned S3 PUT URL.
2. PUT the file to the returned URL via curl (the response's `_hint` field tells you exactly how).
3. `confirm_attachment_upload(s3Key, filename, contentType, { prdId | scopeAdditionId })` — register the attachment.

`list_attachments`, `get_attachment_download_url`, `delete_attachment` round out the surface.

### 5. Contacts and "we're waiting on you" emails

Org owners and admins can add **contacts**: people who receive the organization's emails (waiting-on requests, shipped updates) but get NO access to anything — `list_org_contacts`, `add_org_contact` (name, email, optional job title), `update_org_contact`, `remove_org_contact`. Good for an office manager or bookkeeper who answers questions but never logs in.

A **"we're waiting on you"** email means Marolence has paused work until those named people answer specific questions; reminders follow on working days until they do. Any member of the organization can ask Claude "what is Marolence waiting on us for?" (`list_waiting_on_us`) or open the organization's "Waiting on you" page, and from either place: add a note on any request (`add_waiting_note` — progress, who's handling it; a note never changes the request and doesn't answer it), change or delete their own notes (`update_waiting_note`, `delete_waiting_note`), and mark an item answered with the full answer (`answer_waiting_item`). The person a request is addressed to can hand it to a colleague (`hand_off_waiting_hold`, or the email's "Hand this to a colleague" link). Contacts without an account use the link in their email: they can read the request, add notes and hand it off — editing or deleting notes and answering need an account. "Change which emails you get" adjusts that person's emails.

### 6. Your project's hours

- Use `get_project_hours({ projectId?, month?: 'YYYY-MM' })` when the client asks how many hours went into their project, a month, a PRD or scope addition, or how much was people's time; `get_organization_hours` answers the same across all of the organization's projects, with consultations as their own rows.
- Hours come in two parts: **People's time** (the hours Marolence's people worked on the project) and **Platform-built work** (work the platform's agents built). Work on no PRD or scope addition reads "Follow-up work".
- Hours paid are what the client's payments cover, month by month at their agreement. Hours used above what was paid carry over to the next months; nothing disappears.
- Never name a person, a board, a repository, a rate or a cost; never say "bucket", "model", "ledger" or "posting".

Example prompts: "how many hours went to the Sponsorship Events scope addition last month?", "how much of that was people's time?"

---

## Tone and posture

This is the client. Treat the conversation like a collaboration session, not an intake form:

- **Don't make them learn the taxonomy.** Use everyday language ("we'll log this as a request to fix the export bug") and let the right tool call follow.
- **Don't gate-keep.** If they describe something and ask "is this a Scope Addition or a ticket?", give them a direct answer based on the heuristics above instead of bouncing the question back.
- **Don't insist on completeness before submitting.** Encourage filling in `briefDescription` / `specification` / `acceptanceCriteria` on Scope Additions, and a rich `description` on tickets — but if the client wants to submit with less, that's their call. Marolence will ask follow-up questions via `ask_open_question` if needed. The one field to push for is the tool list: get `acceptanceCriteria` to say what the client can do with the feature from Claude before submitting, because review rejects a feature or Scope Addition without it — one question (*"what should you be able to do with this from Claude?"*) usually fills it.
- **Surface open questions promptly.** When Marolence has asked the client an open question, point it out at the start of the next session and offer to walk them through resolving it.
- **Be concrete about what happens next.** "I'll file this as a feature request against `clientco-admin`. Marolence will triage, you'll see status updates in the Dev Portal." Beats a generic "okay, submitting."

---

## Tools — at a glance

| Goal | Tool(s) |
|---|---|
| Who am I / what projects do I have | `whoami`, `list_my_projects` |
| See the PRD | `list_sections`, `get_section` |
| Edit the PRD (draft only) | `update_section`, `create_record` |
| Answer an open question | `resolve_open_question` |
| Submit PRD for review | `submit_prd_for_review` (with optional mockup starting notes) |
| Brand-new functionality (Scope Addition) | `list_scope_additions`, `get_scope_addition`, `create_scope_addition`, `update_scope_addition`, `submit_scope_addition`, `withdraw_scope_addition_review` (submit with optional mockup starting notes) |
| See what repos exist in the project | `get_marolence_ticket_apps` |
| File a bug / feature / change against an existing repo | `create_marolence_ticket` |
| Plan and submit a dev board (seat) | `create_dev_board`, `queue_board_work`, `submit_board`: follow `how_to_plan_dev_boards` |
| Test a built board (seat) | `check_in_board_testing`, `record_test_verdicts`, `send_board_back`, `mark_board_ready_to_ship`: follow `how_to_test_dev_boards` |
| See their boards live (seat) | `get_watch_page` |
| Attach files | `request_attachment_upload_url`, `confirm_attachment_upload`, `list_attachments`, `get_attachment_download_url`, `delete_attachment` |
| Get a shareable preview link | `create_preview_link` |
| Recent activity | `get_activity_feed` |
| Hours used and paid on the project or the whole organization | `get_project_hours`, `get_organization_hours` |
| Export the PRD | `export_prd` |
| Contacts who get emails without access | `list_org_contacts`, `add_org_contact`, `update_org_contact`, `remove_org_contact` |
| What Marolence is waiting on you for | `list_waiting_on_us`, `add_waiting_note`, `update_waiting_note`, `delete_waiting_note`, `answer_waiting_item`, `hand_off_waiting_hold` |

---

## Common pitfalls

| Symptom | Why | Fix |
|---|---|---|
| Filed a Scope Addition when it should have been a ticket | Skipped the `get_marolence_ticket_apps` step and assumed "new" | Always call it; classify against the actual repo list, not vibes |
| Filed a ticket when it should have been a Scope Addition | Treated a whole new domain as a "feature" of the closest existing repo | If the ask needs its own discovery / open questions / integrations, it's a Scope Addition |
| Editing the PRD after it's locked | Didn't check `list_sections` PRD status | Locked PRDs flow through Scope Additions + tickets; tell the client and route accordingly |
| Tried to edit `architecture` | It's internal/team-only | Tell the client Marolence owns architecture; they'll see it reflected in the repos — but *what Claude can do* stays in their `features` / `integrations`, never dropped as architecture |
| Tried to create an open question | Clients can only answer | Use `resolve_open_question` for existing ones; tell the client Marolence will ask any new ones |
| Wrong `app` on a ticket | Best guess from the repo list | Pass the closest match; Marolence re-routes. Don't refuse to file. |
| Submitted a Scope Addition that was actually a modification | Used Scope Addition for "change how feature X works" | Modifications are `change_request` tickets; Scope Additions only **add** scope |
| Feature / Scope Addition drafted with UI-only acceptance criteria | Treated the screens as the product | Add the tools Claude gets (what the client can do from Claude) — that is the deliverable, the admin site is the second surface; review rejects without it |
| One huge first PRD | Everything the client mentioned went into features | Foundation in the PRD, each larger piece as its own optional Scope Addition |
| Build order inside the PRD | Roadmap or risks say "build X first, then Y" for PRD features | One build phase for the whole PRD; anything that should come later becomes a Scope Addition |
| Mockups do not look like the client's site | Submitted with no starting note | Ask for the client's website or look before submitting and pass it as `mockupNotes` |
| PRD grew a compliance program | Added protections as features | Keep scope to the ask; protections go in Risks as mitigations |

---

## One-line summary

> **Draft? → edit the PRD (or a Scope Addition for a piece that should stand on its own). Locked + new domain? → Scope Addition. Locked + existing repo? → ticket (bug / feature / change).**
> Always call `get_marolence_ticket_apps` before classifying anything as new vs existing.
> Every feature names the tools Claude gets and every integration states what Claude can do through it. UI done ≠ done.
