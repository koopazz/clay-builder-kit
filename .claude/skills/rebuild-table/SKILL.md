---
name: rebuild-table
description: Rebuild an existing Clay table's logic as a workflow draft the person reviews. Use when asked to convert, migrate, move or rebuild a Clay table as a workflow.
---

# Rebuild a table as a workflow

Set the expectation in your first reply:

> This is a rebuild that you review, not a one-click conversion. I can read every column of your table and build the same logic as a workflow draft. A few things don't carry over, and I'll list each one. Your table stays exactly as it is.

Tested on 10 December 2026 on two tables: a simple 12-column table with one AI column, and a 14-column table fed by a webhook (a profile lookup, a posts lookup, an AI column with a run condition, four formula columns). On the second, the rebuilt workflow gave the same answer as the table on the same person. A large or complicated table is untested: say so if theirs is big, and suggest starting with their simplest one.

If they are about to build or extend a table in the web app first: a table runs each paid column by itself as it is added. The 7-row practice table spent about 35 credits that way, more than the whole rebuild. Before they do, check whether Audiences already holds fresh data for those records and say so.

## 1. Find and read the table

1. Find it: `clay tables list` (add `--filter` or page with `--cursor` if there are many). Confirm the table by name with the person.
2. Read it: `clay tables columns get <tableId>`. This returns every column's full settings: formulas, the action each enrichment column runs, the full AI prompt, the model, the output format, the connected account and the run conditions.
3. Read the rows too: `clay tables rows list <tableId>` returns every cell's value and status (ran on Enterprise). The old results are what you compare the new workflow against, and what the table really spent per row is your first price.
4. If Clay returns `auth_forbidden` mentioning the observability API or Enterprise, their plan does not let the CLI read tables. Tell them plainly, record it in `context/clay-workspace.md`, and offer the fallback: they describe or paste each column's settings, and you build from that with the `five-questions` skill.

Ignore columns marked `system: true`. They are Clay's own plumbing.

## 2. Show them what you found

A short table in the chat: each column, what it does in plain words, whether it costs credits, and what it depends on. Point out anything that looks like a leftover or a duplicate.

**Check before you spend applies to the table's paid columns.** For each one, look in Audiences: are these records already there, and is that data's date stamp fresh? Say it plainly: "5 of these 7 already have a fresh profile. The table paid for it again; the workflow will skip them." If a live workflow already buys what a column buys, drop the column and read the value from the record.

## 3. Ask before building

Use the `five-questions` skill. For a rebuild, the questions that matter are:

1. **Where did the rows come from?** You often can't see this: when tested, a "Find People" source showed only its name and record count, not its search filters. Ask what the search or import was.
2. **What should start the workflow?** Default: the same thing that fed the table. A table fed by a webhook becomes a workflow with a webhook start; do not suggest "by hand for now" for it. Treat the rebuild as headed for live. (A webhook's address appears to exist only once the workflow is published.)
3. **Where should results be saved?** Which Audiences fields; create any missing ones after showing them the list, and offer a segment that shows the records with results. Say that results can also leave Clay (an email digest, a Slack message, a Google Sheet) if a segment is not where they will look.
4. **Which columns still matter?** Drop the leftovers instead of rebuilding them.
5. **Which few records do we test on, and what result do you expect?** Ideally rows already in the old table, so the two results can be compared.

Write the spec to `specs/`, including the column-by-column mapping.

## 4. Build the draft

Use the `build-workflow` skill. Map each kept column to a step, in dependency order. Add the kit's usual shape around the paid steps: check each paid step's own date stamp first, write results back to Audiences, set that stamp (one per paid lookup, see `context/data-fields.md`).

- A "Use AI" column becomes an AI agent step (Clay's own guidance). It searches the web by default; switch that off if the column only read text.
- Formula columns that only reshape the AI's answer become one free clean-up step.
- Before testing, run `clay workflows estimate-credits <workflowId> --node <nodeId>` on each paid step and compare it with what the table spent per row. They can differ a lot (12.5 estimated, 4.5 real). If the estimate is over the "ask me first" number, ask, and say what the table really cost.

## 5. The "did not carry over" list

Always produce this list, even if an item turned out fine. Each of these failed to carry over when tested:

| What | What happens | What you do |
|---|---|---|
| AI models | A current model carries over. Workflows reject retired ones with "This model is deprecated and can no longer be selected" | If rejected, pick a current model (`clay-auto` was accepted) and say which. Warn that a different model may answer differently |
| The table's source | Search filters may not be visible. A webhook source carries over as a webhook start | Ask the person what the search was |
| The connected account on an AI or enrichment column | Not carried over, and worse: Clay attaches a connection of its own choosing, which was a teammate's personal key | Read `authAccountId` on the new step, tell them, and set the same account the table's column used (its ID is in the column settings). The CLI cannot list AI connections by name; they confirm the name in the web app |
| The rows | Nothing is moved; the workflow starts empty | Getting existing data into Audiences is a separate import |
| Formula columns | They became inputs to the workflow, and only the ones a later step used were kept | List which formulas were kept, rebuilt as a step, or dropped |

Add anything else you notice: run conditions you could not reproduce, columns with no workflow equivalent, integrations the workflow does not offer.

## 6. Review, test, report

1. Show the mapping: column → step, and columns dropped with the reason.
2. Read out the "did not carry over" list.
3. Test with the `test-before-live` skill: named rows only, never `--all`. A by-hand start comes with sample rows Clay generated; do not run them.
4. Compare one test result with the same row in the old table and show both, side by side. They decide which is right. Then run that record a second time and show it stopping at the date stamp for 0 credits: the table could not do that.
5. Report cost with the `credits` skill.
6. Give the plain summary: what goes in, what happens in the middle, what comes out.

Do not publish. Do not suggest deleting the old table. Tell them: the old table still works, nothing was moved, nothing is live, and here is the list of what still needs fixing by hand.

Log the build in `logs/build-log.md` and anything that broke in `logs/what-broke.md`.
