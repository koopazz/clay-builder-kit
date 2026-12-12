# Clay workspace

Your agent keeps this file up to date as it learns about your Clay setup. Blank lines mean "not known yet".

## Workspace

- Workspace name:
- Workspace ID:
- Signed in as:
- Plan (you told me; the CLI does not show it):
- Are you a workspace admin:
- Clay CLI version at setup:

## Spending

- Credit balance at setup (date, data credits, actions):
- Ask me first before any single run over: 10 credits
- Budgets found:
- Do other people use this workspace (the balance is shared):
- AI connection to use on AI steps (name and ID):

## Freshness

- Date stamps and their windows: see `context/data-fields.md` (one stamp per thing you pay for).
- Default window when nothing else is agreed: 30 days

## Company context in Clay

- Can the CLI read it in this workspace:
- Pasted into Clay by hand on:

## Do not contact

- Where the list lives (CRM, spreadsheet):
- Domains to exclude from every search (customers, partners, competitors):

## Live and automatic

Anything that runs without being asked: live workflows with automatic triggers, and active signals. Pause the workflows before any import.

| What | ID | What starts it | Cost per record | State (live / paused, since when) |
|---|---|---|---|---|

## Segments

Kind is one of: **home** (says what a record is or where it came from; a record stays in it), **work queue** (records leave when the work is done, such as "Email not enriched in 30 days"), or **catch-all** (the two "Unattributed" segments).

| Name | ID | People or companies | Kind | The rule in plain words | Count when made |
|---|---|---|---|---|---|

## Every record has a home

Every person and every company must be in at least one home or catch-all segment (rule 9). Total must equal placed.

- Catch-all for people (name and ID):
- Catch-all for companies (name and ID):

| Date checked | People or companies | Total | Placed (any home or the catch-all) | In the catch-all |
|---|---|---|---|---|

## Fields

Every field the kit created or uses is in `context/data-fields.md`.

## Not available in this workspace

Features Clay refused because of the plan or workspace settings, with the date and the exact error.

-
