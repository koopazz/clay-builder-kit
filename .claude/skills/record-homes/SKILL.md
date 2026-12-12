---
name: record-homes
description: Make sure every person and every company in Audiences belongs to at least one segment, with a catch-all segment for the ones nobody can place. Use at setup, at the start of every session, after any import, search save or test that created records, before archiving a segment or changing a segment's rule, before deleting a field a segment filters on, and when the person asks where a record belongs or why a record is "unattributed".
---

# Every record has a home

The rule (rule 9 in `CLAUDE.md`): **no person and no company sits in Audiences outside every segment.** A record in no segment is invisible. Nobody chose it, nothing explains it, and it still gets counted, enriched by a careless "everyone" run, or synced somewhere by mistake.

Say it to the person like this: "Every record in your Clay should be on at least one named list, so you can always say why it is there. Anything I can't place goes on a list called Unattributed, so it is never lost and we can deal with it."

Everything in this skill is free: creating a segment and counting cost no credits and no actions. This skill was written on 12 December 2026 and has not been through a practice run yet. Read `clay audiences create --help` and `clay audiences records search-count --help` before the first use, and write what you learn in the notes.

## Three kinds of segment

A segment in Clay is a rule, not a list: a record is "in" it for as long as it matches. So only some segments can be a home.

| Kind | What it is | Examples | Counts as a home? |
|---|---|---|---|
| **Home** | Says what a record is or where it came from. A record stays in it. | The segment made after an import ("Workflows contains Data Import 10 Dec 2026 - Test Records"), "Tier 1 companies", "Customers", "Do not contact" | Yes |
| **Work queue** | Says what still has to be done. A record leaves when the work is done. | "Email not enriched in 30 days", a rolling "job posting in the last 30 days" segment, a throwaway test segment | No |
| **Catch-all** | Everything no home segment matches. | "Unattributed people", "Unattributed companies" | Yes, as the last resort |

A work queue does not count because the moment the record is stamped it leaves, and would then be in nothing. Write each segment's kind in the Segments table in `context/clay-workspace.md`.

## The two catch-all segments

There is exactly one per record type, named **"Unattributed people"** and **"Unattributed companies"** (if the person prefers another name, use theirs and write it in `context/clay-workspace.md`).

- Their rule is "matches none of the home segments": the opposite of every home rule, joined with AND. Clay has no "is not in segment X" filter: a filter looks at fields, never at another segment (Docs: Clay's plugin, `audiences/filters.md`, read 12 Dec 2026). So build the rule from the same fields the home rules use, with the opposite operators, and save only shapes the segment editor supports (Clay's `frontend-ast-filters.md`). Watch blanks: "is not X" may or may not match a record where the field is empty, so read a few records back.
- With no home segments yet, the rule matches everyone. That is correct: nothing has been placed yet.
- Give each a description in Clay: "Records that belong to no other segment. Kept by the Clay Builder Kit. Do not attach a workflow or a signal to this."
- **Never put a trigger, a signal or a sync on a catch-all.** Its rule changes every time a home segment changes, and a rule change starts a run for every record that newly matches.
- **Whenever a home segment is created, changed or archived, update both catch-all rules in the same piece of work.** Save the old rule to `logs/segment-backups/<segmentId>-<date>.json` first.

## The check

Run it for people, then for companies. It is three counts (`clay audiences records search-count`):

1. Everything: the total number of records.
2. Placed: one ad-hoc count. Read each home segment's saved rule and the catch-all's (`clay audiences get`), put them as the items of one group joined with OR, and count that with `--filter`. No "not" is needed for this.
3. The catch-all by itself.

- **Total equals placed:** every record has a home. Say nothing, unless the catch-all count changed since last time.
- **Total is bigger than placed:** some records are in no segment at all, so the catch-all's rule has a gap (usually blanks, or a home segment that changed without the catch-all being updated). Fix the catch-all's rule, count again, and log it in `logs/what-broke.md`. Do not build until the two numbers match.
- **The catch-all grew:** say so in one or two lines, with the number and one or two examples, and look for the cause: records made by hand in the web app, by Clay's own agents or a chat app, by a workflow that creates a company while saving a person, by a test, or because a home segment was archived or its rule was changed.

Write the date and the three numbers in `context/clay-workspace.md` under "Every record has a home".

## When to run it

- **Setup:** create the two catch-alls on the person's yes, and run the check once (the `setup` skill, step 8).
- **Start of every session:** run the check. Silent when it passes and nothing changed.
- **After anything that creates records** (an import, a search save, a workflow that writes new records, a test): give the new records a home before the work is called finished, update the catch-alls, run the check.
- **Before archiving a home segment or changing its rule:** count the records that are in that segment and in no other home. Tell the person: "N people will become unattributed." Get a yes, then update the catch-alls.
- **Before deleting a field a home segment filters on** (rule 8): deleting the field strips it from the rule, which can turn a home into "everyone" or into nothing. Fix the segments first.

## Giving new records a home

- **An import or a search save:** the import's own segment, "Workflows contains this import", named after the import. This is required, not offered. Create it as soon as the first row has run.
- **A workflow that creates records as a side effect** (saving a person creates their company): name the home for those records in the spec before building. Often it is the same import segment for the linked record type; a people segment does not hold companies, so companies need a companies segment.
- **A test:** records the test created that will stay get a home like any others. Records waiting to be deleted in the web app sit in the catch-all until they are gone; list them so the person knows why the number moved.

## Emptying the catch-all

A record in "Unattributed" follows the rule, but it is a question waiting for an answer. Do not let it grow quietly.

1. Show the count and one or two examples (not a long list of names).
2. Ask what they are. Offer the likely answers: an old import from before the kit, a teammate's list, test leftovers, records to delete.
3. For each group they recognise, make a home segment with a rule that describes it (source, the workflow that brought it in, a company domain, a date created), on their yes. Then update the catch-alls and run the check.
4. For records they want gone: the CLI cannot delete records. Follow the clean-up steps in the `test-before-live` skill, step 6.
5. What they cannot place stays in the catch-all. That is what it is for.

Never move records into a home by guessing what they are, and never widen a home segment's rule just to empty the catch-all: a home that holds things it does not describe is worse than an honest "unattributed".

## Never

- Never count a work queue as a home.
- Never archive or delete a catch-all segment.
- Never attach a trigger, a signal or a sync to a catch-all.
- Never finish an import, a search save or a record-creating test without running the check.

## Write it down

- `context/clay-workspace.md`: every segment with its kind, and the date and numbers of the last check.
- `logs/build-log.md`: every catch-all rule change, with the reason.
- `logs/segment-backups/`: the old rule, before any change.
- `.claude/skills/clay-reference/notes.md`: how the filter really behaves (negation, blanks, segment membership) the first time you run this.
