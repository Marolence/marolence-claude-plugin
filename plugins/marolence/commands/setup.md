---
description: Set up your Marolence project workspace on this computer
argument-hint: "[folder to put the workspace in]"
---

Set up the client's Marolence project workspace on this computer. Use the PRD Collaborator tools of this plugin; call them by their short names (`whoami`, `get_workspace_setup`). Speak to the client in plain words: no web addresses of services, no prices, no internal terms.

Target folder the client gave (may be empty): $ARGUMENTS

1. **Check the connection.** If the PRD Collaborator tools are not available, tell the client to type `/mcp`, choose the Marolence PRD Collaborator server, pick Authenticate and sign in with their Marolence account, then run `/marolence:setup` again. Stop.

2. **Check for a duplicate connector.** If PRD Collaborator tools also show up from a connector the client added by hand (one they added with `claude mcp add`, or the PRD Collaborator connector from claude.ai), tell them to remove that one so every tool doesn't appear twice. This plugin already brings it. Then carry on.

3. **Find the project.** Call `whoami` (no arguments). It lists the client's organizations, each with its `collaboratorSeat` and its `projects`.
   - Pick the project the client means. If there is more than one project and the client has not said which, list them by name and ask. Wait for the answer.
   - If there is no project at all, say that their account is not on any Marolence project yet and to ask their Marolence contact. Stop.

4. **Check the seat.** Look at the `collaboratorSeat` of the organization the chosen project belongs to.
   - If `active` is not true: write nothing to disk. Explain in plain words that working on the project from Claude Code needs a Collaborator Seat, which is free, and that an administrator of their organization turns it on from the organization's Billing page (Collaborator Seats). Use `collaboratorSeat.howToGet` from the answer for the exact steps. Stop.

5. **Get the setup.** Call `get_workspace_setup` with that project's `projectId`. The answer carries `message`, `instructions` and `script`.
   - The script holds a private workspace key. Never show the script, any part of it, or the key in the chat, and never put them in a message, a note or a file other than the one below.

6. **Run it.**
   - Write `script` exactly as given to a new temporary file (for example one made with `mktemp`), without printing it.
   - Run `bash <that file>`, adding the target folder as the one argument only when the client gave one. With no argument the script picks its own default folder in the client's home folder.
   - Delete the temporary file right after, whether the run worked or not.
   - The script is safe to run again: if the client already has a workspace it brings it up to date.
   - If the run fails, tell the client in plain words what went wrong from its output, without repeating any key, and stop.

7. **Report.** Tell the client:
   - the folder their workspace is in;
   - to start Claude Code from the folder ending in `-marolence-client-orchestrator` inside it from now on: that is the project's home folder, where Claude has the project's context loaded;
   - anything the `instructions` in the answer ask them to do.
