---
name: build-workflow
description: Build a Clay workflow as a draft, test it on a few named rows, report the cost, and go live small only on the person's yes. Use after the five-questions spec is agreed, when asked to change, test or publish an existing workflow, whenever they want to import a list or CSV into Audiences (imports are always a named "Data Import" workflow, for traceability), and when the same steps are needed in two workflows (build them once as a workflow function).
---

# Build a workflow

The order never changes: spec, draft, test small, show the draft and the cost, go live small on a yes, log it.

Clay's plugin has its own detailed workflow skills, and `clay workflows --help` is the live reference. Use them for the exact commands and node settings. This skill is the order of work and the rules around it.

## 1. Before you build

- There must be a spec in `specs/` (see the `five-questions` skill). If there is none and they declined the questions, write the spec yourself with your decisions in it.
- Read `context/clay-workspace.md`: their "ask me first" number and anything listed as not available on their plan.
- Read `context/data-fields.md` and compare it with `clay audiences fields list` (rule 8). Find the date stamp for each paid step in the spec. If one doesn't exist yet, create it (date field, named "<what> enriched"), give it a description in Clay, and add it to the doc and the build log. Say what you created.
- Run `clay credits balance` and tell them the starting balance.
- Run `clay budgets list` before creating a workflow. One budget: use it. Several: ask which one. Empty, or "not enabled": create the workflow without a budget and say nothing about budgets.
- Check `clay workflows runs list` on any workflow you are about to change for runs you did not start. The person may have edited or run it in the web app. If they say they changed something there, read the live draft (`clay workflows graph get <workflowId> --mode full`) and compare it with your copy in the spec before touching it.

## 2. Build the draft

Build the smallest workflow that does the job in the spec. The usual shape for anything that spends credits:

1. **What starts it.** While building and testing, a segment of records or a manual start. Segment and webhook triggers need a paid Clay plan.
2. **Check before you spend.** Each paid step runs only on records whose **own** stamp is empty or older than its window. The simplest way is a segment on that stamp (date field: `Empty` OR `NotWithinLast` N `day`), named for what it describes, such as "Email not enriched in 30 days". Use a real date field; date filters do not work on text.
3. **Check again inside the workflow.** Right before each paid step, a free code step reads that step's stamp from the record and compares it with today; fresh means skip. (Ran 10 Dec 2026.) The segment is the first guard and this is the second: Clay has no rule against a record leaving and rejoining a segment, so without it a record can be paid for twice.
4. **The paid step.** One workflow per kind of record (people, companies). Inside it, each paid purchase has its own stamp and its own check from step 3. A purchase that depends on another goes after it: for example profile first, and the email lookup only if the job changed, the email is missing or the "Email enriched" stamp is old. An email lookup is a waterfall, cheapest provider first, ending in a validity check; a provider that finds nothing costs no data credits.
5. **Write back.** Save the results to the Audiences record, and stamp that step's date field with the current time from the machine (`date -u`), **even when the lookup found nothing**. A paid refresh overwrites the old value; say which fields will be replaced. Writing to Audiences and plain code steps were free when tested.

Rules while building:

- Name the workflow so they will recognise it in Clay. Put the date in the description.
- **Hard rule: describe every step.** Give every node, the trigger included, a `description` of one or two short lines in plain words: what it does for the record, then its cost ("Costs 0.5 credits") or "Free". Example: "Tries 7 email providers, cheapest first, until one finds an email that passes a validity check. At most 3.2 credits." No field IDs, node types or jargon. Set it when you create the node (or with `clay workflows nodes update <workflowId> <nodeId> --input '{"description":"..."}'`), and read them all back with `clay workflows graph get <workflowId> --mode full` before you show the draft. A missing description is a build error.
- **Label the stages.** Clay workflows have no sticky notes. Instead, group the steps of each stage with `clay workflows groups create <workflowId> --node-ids <ids> --name "<n>. <what this stage does> (<cost>)"`, so the canvas reads like a table of contents. Triggers can't be grouped.
- For AI steps, use a current model. Retired model names are rejected in workflows; `clay-auto` was accepted when tested. Say which model you chose.
- **For AI steps, read which connection Clay attached.** Clay fills in an AI connection by itself when the step is created, and it picked a teammate's personal key in the practice run. Read `authAccountId` with `clay workflows nodes get`, tell the person, and set the connection named in `context/clay-workspace.md` (`clay workflows nodes update <wf> <node> --input '{"authAccountId":"..."}'`). The CLI shows only the ID, so ask them to confirm the name in the web app once and write it down.
- **A new AI agent step searches the web by default** (`agentInternetSearchEnabled: true`). If the job is to read text you hand it, switch that off.
- **The same paid steps in a second workflow?** Don't build them twice: see "Reuse: workflow functions" below.
- **A saved Claygent is shared.** Attach an existing one with its `claygentId` rather than writing the same prompt twice. Editing it changes every workflow that uses it at once, with no publish (CLAUDE.md rule 3): list those workflows and get a yes first.
- **Keep a copy of every code step in the spec.** Clay's snapshots do not hold code-step code, waterfall settings or stage groups, so restoring a snapshot may not bring them back.
- A code step's output cannot be "text or nothing": leave a missing value out of what the step returns, and out of its required list.
- A paid refresh can bring worse or differently written data than the record had (a surname cut to "M.", a full name with repeats, "New York, New York" turned into "New York, NY"). Build names from first + last, keep a good value over a worse one, and put decision fields through the clean-up step.
- Keep email sending out of a first workflow. If the spec needs a sequence, build and test everything else first.
- **Free clean-up step before every write** (rule 8 in CLAUDE.md): put each decision field (country, domain, LinkedIn URL, email, employee count as a number) into its one format, using the format in `context/data-fields.md`. Call it a "free clean-up step" when you talk to them. Test it with `clay workflows code test` on messy inputs first.
- **Read paths from a real run.** Before trusting a mapping from a waterfall or action output, check the path in one test run's step output (`clay workflows runs get <runId> --nodes --verbose`). A waterfall's value is at `$.result.output`, not `$.output` as its schema suggests.
- After building, run `clay workflows graph validate <workflowId>` and fix what it reports.
- Nothing is published at this point. Say so.

## 3. Show the draft before testing

Give the plain summary: what starts it, each step in order, what each step costs or that it is free, and what gets written where. If it helps, show the picture from `clay workflows diagram <workflowId>`.

Ask: "Does this match what you wanted?" Fix it before testing if not.

## 4. Test small

Use the `test-before-live` skill. In short: named rows only, never `--all`, warn before anything that spends or writes.

## 5. Report the cost

Use the `credits` skill. After the test, give them:

- credits and actions per run
- which step spent them
- the new balance
- the estimate for a full run: cost per record × the number of records in the segment (get the count with `clay audiences records search-count`)

Say clearly that an estimate is not a ceiling: a workflow that branches or fans out can cost more.

## 6. Go live small

Only if they ask for it, and only after they have confirmed the summary.

1. Check for attached email sequences. Publishing can launch a draft sequence. If there is one, tell them before they decide. If none is meant to start, add `--no-launch-sequences` to the publish.
2. Agree the first live batch: a small segment or a handful of records, not the whole audience. A trigger's segment cannot be swapped later, so to start small, narrow the segment's own rule for now: save the full rule to `logs/segment-backups/<segmentId>-<date>.json` first, and restore it on their yes.
3. Say exactly what publishing will do, including what it will **not** do:
   - which trigger becomes active, on which segment, about how many records, at about what cost;
   - **records already in the segment do not run when you publish from here.** Clay's docs say the web app's publish screen offers "Run workflow after publishing", which runs the segment's current members and shows a record count and a credit estimate first (Docs, not run). It is off unless someone picks it. If they publish in the web app themselves, tell them what that option does before they tick it. From here, run them on purpose, a few named records at a time: `clay workflows runs test <workflowId> --audience-segment <segmentId> --record-ids <ids> --live` (or `--limit <n>`, up to 10), with the cost said first;
   - **a record that joins later does not run at once.** Clay says "typically within 15 minutes"; in the practice run it took 22 minutes after a rule change and 51 minutes after a record was changed from the CLI. Say "up to an hour", and check `clay workflows runs list` before calling it broken;
   - changing the segment's rule starts a run for every record that newly matches. Say the count and cost before any rule change on a live trigger's segment.
4. Wait for a clear yes to publishing. Then `clay workflows publish <workflowId> --name "v<n> - <what changed>" --notes "<what changed and why>"`, update the first line of the workflow description to "v<n>, <date>: <what changed>", and log the version in `logs/build-log.md`.
5. Watch the first runs with `clay workflows runs list <workflowId>` and `clay workflows runs get <runId> --wait`. Report what happened and what it cost. Show the segment count dropping as records are stamped and leave: that is the proof it works.
6. Check one record in Audiences: the value is written and that step's date stamp is set.
7. Run one record a second time, or check the segment count again. A record that was just enriched should now be skipped. If it is not, stop and fix the stamp check before going any bigger.

If they want to widen it afterwards, give a fresh estimate first.

Do not switch on "also run when a record in the segment changes" for a workflow that writes to its own segment's records: every write would start another run.

Once a workflow with a "stamp is empty" segment is live, **every new record in Audiences joins that segment and gets enriched**. Write this in `context/clay-workspace.md` under "Live and automatic", and pause its triggers before any import (see Imports below).

## 7. Log it

- `logs/build-log.md`: what was built, the workflow ID and link, draft or live, the version if published.
- `logs/credit-ledger.md`: one line per run or batch that spent credits.
- The spec: update the status and the Clay IDs.
- `context/clay-workspace.md`: any new segments (with their kind: home, work queue or catch-all) or fields.
- If the build created records or a segment: run the check in the `record-homes` skill. Every record must still be in at least one segment (rule 9).
- `logs/what-broke.md`: anything that failed, including Clay refusing something because of the plan.

Finish with the plain summary again, now including what the test showed, and one suggested next step.

## Imports: always a named workflow

When they want a list in Audiences (a CSV, a pasted list, search results), the import is a small workflow, not a direct write. It is the only way the import leaves a trace they can find later: that is traceability, a paper trail for your data: being able to answer "where did this record come from, and when?" months from now.

1. Name it `Data Import <date> - <what>`, for example `Data Import 10 Dec 2026 - Test Records`. Keep it after it runs: its runs are the import's history.
2. Start: a CSV upload trigger with their file linked. Read back the headers it found.
   Before the first row runs: list the automatic triggers (`clay workflows triggers list --scope live`). A live workflow on a "stamp is empty" segment will pay to enrich every imported record. Recommend pausing all of its triggers during the import, on their yes, and say what turning it back on will cost (see the `find-records` skill, step 5).
3. If the list has companies: a Write to Audiences step for the company first, matched on domain. Skip the company step for personal email domains (gmail.com, yahoo.com and the like); they are not companies.
4. Then a Write to Audiences step for the person, matched on email or LinkedIn URL, linked to the company from step 3 (`associations|accountId` = that step's `entityId`).
5. Every field is written only if empty (`write_if_empty`). An import never overwrites what a record already has.
6. Check the estimate (`clay workflows estimate-credits`), show the summary, run the top row or two first (`--limit`), read them back, then run the rest on their yes.
7. Afterwards: counts before and after (merged versus created), and create a segment of "Workflows contains this import" (name it after the import, such as "My First Import"). This is required: it is the imported records' home (rule 9), and it lets them see exactly what came in. If the import wrote companies as well as people, make one for each. Then update the two "Unattributed" segments and run the check in the `record-homes` skill. If more records were created than you expected, look for duplicates before running anything else.
8. After the first run, read each Write to Audiences step's field mapping back again. Downstream of a search, Clay adds its own mappings the first time the step is set up, set to overwrite (the `find-records` skill, step 6).

Tell them two things: a CSV trigger counts as live as soon as it exists, but it only runs when asked; and running the file again starts every row again.

## Reuse: workflow functions

A workflow function is a workflow that other workflows can call: it takes inputs, does its steps, and hands back outputs. Say it that way. An ordinary workflow cannot be called by another one. The rule behind it is "don't repeat yourself": a paid lookup that lives in one place is fixed once, priced once and guarded by one stamp check. (Ran 11 Dec 2026 on one Enterprise workspace; workflow functions were a beta. The exact commands are in the `clay-reference` notes under "Functions".)

1. **When to propose one.** Before adding paid steps to a workflow, look at the other workflows in `specs/` and `context/clay-workspace.md`. If the same paid steps are already in one (an email lookup is the usual case), or a function already does the job, say so and propose one function that both call. It is their decision: copying the steps is fine for a dog house. Write the choice in the spec.
2. **Write the contract in the spec first:** the inputs, the outputs, and every status it can return, each in plain words (for example `found`, `found_on_record`, `not_found`, `invalid_linkedin_url`, `not_in_audiences`). A function always answers with a status, including when it did nothing.
3. **The function does its own stamp check and its own write-back.** Inside it: the free clean-up of the input, the Audiences lookup, the free check of that lookup's own date stamp, the paid step only if needed, then the write to the record and the stamp, even when nothing was found. A caller never repeats these. If the input is not a record in Audiences, return a status and spend nothing: the stamp needs a record to live on, or every call pays again. Where two branches meet, a merge step gives one set of outputs.
4. **Making it: build it, test it, then pull it out.** (Ran 11 Dec 2026.)
   - Build and test the steps inside an ordinary workflow first. Then group them (`clay workflows groups create <wf> --node-ids <ids> --name "<what it does>"`) and run `clay workflows groups publish-as-function <wf> <groupId> --name "..." --description "..."`. In one command Clay copies the steps into a new function, **already published**, and puts one call step in their place. It works out the inputs (what the group read from outside) and the outputs (what later steps read from inside) and repoints the later steps. The group must be connected and have no validation errors.
   - Because it publishes at once, it needs their yes first (rule 3). It did not ask for approval when run, but the help says it may answer `approval_required`.
   - Afterwards: read both graphs back (`clay workflows graph get --mode full` on the function and on the workflow), check the function's inputs and outputs (`clay workflows get-outputs`), add the descriptions Clay leaves blank (the new call step, the function's start step), and run the workflow again on the same named input. The answer must match the run before.
   - The source workflow's draft changed. If it is live, its live version still has the old steps until you publish it again, with their yes.
   - For an empty function: the web app, Functions → New → Create from scratch → Workflow function (not under Workflows). `clay workflows create` has no function type.
5. **Test it on named inputs before any real workflow depends on it** (the `test-before-live` skill): one that should cost nothing, one bad input, one paid, then the paid one again. The repeat must be free. If it is not, fix the stamp check or the write-back before going further.
6. **It must be published before a workflow can call it.** Clay refuses the call until then. Rule 3 still applies in full: their yes to that specific publish, `--name "v<n> - <what changed>"` and `--notes`. Tell them publishing a function starts nothing; it runs only when something calls it.
7. **Calling it.** Add the call step to the other workflow as a draft and give it a description like any step, with the cost of the steps inside ("Free if the email was checked in the last 30 days, otherwise up to 3.2 credits"). Calling adds no cost of its own.
8. **Reading runs.** Each call makes the function's **own run**, with every step in it. The caller's run shows one step with only the answer, and nothing links the two but the time. To see what happened or what it cost, read the function's runs (`clay workflows runs list <functionWorkflowId>`), not the caller's. Credits show on both runs and are charged once: check the balance, and write one ledger line (the `credits` skill, "When a function is called"). The same holds when a Clay table calls the function (Ran 11 Dec 2026: 20 rows, 20 function runs).
9. **Editing a function later.** Edits stay in its draft until it is published again. Whether the workflows that call it then pick up the new version by themselves has not been tested, so before that publish list the callers, say all of them may change, and afterwards run one caller on a named row to see.
10. **Log it.** The function, its ID, its contract and which workflows call it go in `context/clay-workspace.md`, the spec and `logs/build-log.md`, so the next build finds it.

Table functions (Clay's older kind, built from table columns in the web app) can be called from a workflow too, but you cannot build one from here.

## Changing a workflow later

- Edits stay in the draft until published again. Runs already in flight keep the version they started with.
- Clay keeps snapshots of a workflow's history (`clay workflows snapshots`). Before a risky change, say that the previous version can be restored, except code-step code, waterfall settings and stage groups, which snapshots do not hold: those come from your copy in the spec. A snapshot is taken before each edit, so the newest edit is never in the list; read the current draft with `graph get`.
- Dragging a step out of a stage group in the web app changes nothing about what the workflow does. Put it back with `clay workflows groups add-nodes`.
- Re-test changed steps on named rows before publishing again.
