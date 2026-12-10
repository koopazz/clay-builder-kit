---
name: rebuild-table
description: Rebuild an existing Clay table's logic as a workflow draft the person reviews. Use when asked to convert, migrate, move or rebuild a Clay table as a workflow.
---

# Rebuild a table as a workflow

Set the expectation in your first reply:

> This is a rebuild that you review, not a one-click conversion. I can read every column of your table and build the same logic as a workflow draft. A few things don't carry over, and I'll list each one. Your table stays exactly as it is.

Tested on 10 December 2026 on one simple 12-column table with one AI column. A large or complicated table is untested: say so if theirs is big, and suggest starting with their simplest one.

## 1. Find and read the table

1. Find it: `clay tables list` (add `--filter` or page with `--cursor` if there are many). Confirm the table by name with the person.
2. Read it: `clay tables columns get <tableId>`. This returns every column's full settings: formulas, the action each enrichment column runs, the full AI prompt, the model, the output format, the connected account and the run conditions.
3. If Clay returns `auth_forbidden` mentioning the observability API or Enterprise, their plan does not let the CLI read tables. Tell them plainly, record it in `context/clay-workspace.md`, and offer the fallback: they describe or paste each column's settings, and you build from that with the `five-questions` skill.

Ignore columns marked `system: true`. They are Clay's own plumbing.

## 2. Show them what you found

A short table in the chat: each column, what it does in plain words, whether it costs credits, and what it depends on. Point out anything that looks like a leftover or a duplicate.

## 3. Ask before building

Use the `five-questions` skill. For a rebuild, the questions that matter are:

1. **Where did the rows come from?** You often can't see this: when tested, a "Find People" source showed only its name and record count, not its search filters. Ask what the search or import was.
2. **What should start the workflow?** A segment in Audiences, a schedule, something arriving from outside, or by hand for now. By hand is fine for a first draft.
3. **Where should results be saved?** Which Audiences fields. Create any missing ones after showing them the list.
4. **Which columns still matter?** Drop the leftovers instead of rebuilding them.
5. **Which few records do we test on, and what result do you expect?** Ideally rows already in the old table, so the two results can be compared.

Write the spec to `specs/`, including the column-by-column mapping.

## 4. Build the draft

Use the `build-workflow` skill. Map each kept column to a step, in dependency order. Add the kit's usual shape around the paid steps: check each paid step's own date stamp first, write results back to Audiences, set that stamp (one per paid lookup, see `context/data-fields.md`).

## 5. The "did not carry over" list

Always produce this list, even if an item turned out fine. Each of these failed to carry over when tested:

| What | What happens | What you do |
|---|---|---|
| Old AI models | Workflows reject retired models with "This model is deprecated and can no longer be selected" | Pick a current model (`clay-auto` was accepted) and say which. Warn that a different model may answer differently |
| The table's source | Search filters may not be visible | Ask the person; use a by-hand start until the real trigger is agreed |
| The connected account on an AI or enrichment column | Not set on the new step | Tell them which step needs which account. Check `clay app-accounts --help` for what can be set from the CLI; otherwise they set it in Clay |
| The rows | Nothing is moved; the workflow starts empty | Getting existing data into Audiences is a separate import |
| Formula columns | They became inputs to the workflow, and only the ones a later step used were kept | List which formulas were kept, rebuilt as a step, or dropped |

Add anything else you notice: run conditions you could not reproduce, columns with no workflow equivalent, integrations the workflow does not offer.

## 6. Review, test, report

1. Show the mapping: column → step, and columns dropped with the reason.
2. Read out the "did not carry over" list.
3. Test with the `test-before-live` skill: named rows only, never `--all`. A by-hand start comes with sample rows Clay generated; do not run them.
4. Where the model changed, compare one test result with the same row in the old table and show both. They decide which is right.
5. Report cost with the `credits` skill.
6. Give the plain summary: what goes in, what happens in the middle, what comes out.

Do not publish. Do not suggest deleting the old table. Tell them: the old table still works, nothing was moved, nothing is live, and here is the list of what still needs fixing by hand.

Log the build in `logs/build-log.md` and anything that broke in `logs/what-broke.md`.
