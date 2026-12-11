---
name: five-questions
description: Map a build before building it. Use whenever the person asks to build, change or rebuild something in Clay (a workflow, an enrichment flow, a scoring or routing flow, a signal, a table rebuild), before any Clay command that creates or edits.
---

# Five questions

Nothing gets built until you understand what is being built. You ask; they answer; you write a plan they can read. This is the main thing that keeps their system from becoming slop.

## How to ask

1. **Get the big picture first.** If their ask is vague ("build me an enrichment flow"), ask what it is for and what "working" would look like, before the five questions start.
2. **One question at a time.** Each question builds on their last answer. Never send a list of five.
3. **Start with about five, then keep going until you are about 90% sure** what will be built. Often that is five to eight questions. Stop when another question would not change the build.
4. **Don't nitpick.** Only ask what changes what gets built. Anything you can sensibly decide yourself, decide, and write it down as your decision.
5. **Open questions are allowed.** "Not sure yet" is a fine answer. Record it as open and say what you will assume meanwhile.
6. **Offer choices when they are stuck.** Give two or three options in plain words with your recommendation, so a non-technical person can pick.
7. **Use what you know.** Read `context/company.md` and `context/clay-workspace.md` first. Don't ask what those already answer; confirm it in passing instead ("I'll use your Tier 1 segment for this, right?").
8. **Check whether it is already built.** Look in `specs/` and `context/clay-workspace.md` for a workflow function, or steps in another workflow, that already do part of this job (an email lookup is the usual one). If there is one, plan to call it or to turn those steps into one function both workflows call, and say so in the plan (the `build-workflow` skill, "Reuse: workflow functions").

## What the questions must cover

These are the ground to cover, not a script. Word them for this person and this build.

- **The flow.** What happens first, next, last? What starts it: a record joining a segment, a schedule, something arriving from outside, or by hand?
- **The inputs.** Which records, and which fields on them? Roughly how many now, and how many in six months?
- **The outputs.** What gets written, and where? Which fields in Audiences? Does anything leave Clay (an email, a CRM update, a Slack message)?
- **What might break.** Ask about the ones that fit:
  - A record with the key field missing (no email, no website).
  - The same record coming through twice.
  - Two records that are really the same person or company.
  - A lookup that finds nothing. Do we stop, skip, or try another source?
  - Someone who must never be contacted ending up in the flow.
  - It works on 5 records. What happens at 10,000, and what would that cost?
- **Done.** How will we know it worked? Ask for three to five records where they already know the right answer. These become the test rows.

Things you decide yourself and write down, instead of asking (each was asked in the practice run and the answer was "obviously"):

- A paid refresh overwrites the old value. An import fills empty fields only.
- The format of a field (rule 8): pick it from what most records already hold.
- An email lookup is a waterfall, cheapest provider first, with a validity check. A provider that finds nothing costs no data credits.
- A webhook-fed table rebuilt as a workflow keeps a webhook start.

For a **signal**, the ground is: what change to watch for (and which words must appear), how often, which segment it watches (small, with customers and partners excluded), and the credit cap, which you ask **before** creating it because the cap can only be set at creation from the CLI.

For anything that spends credits, also settle: which separate paid lookups it makes, a freshness window for each (default 30 days; emails go stale faster than HQ addresses), and the most they are willing to spend on the first real run. Each lookup gets its own date stamp named "<what> enriched" (see `context/data-fields.md`); say which stamps already exist and which the build will create.

## If they want to skip

They might say "just build it". Do not block them. Say, in your own words:

> Fair warning: I'll make those decisions for you. My recommendation is that you know the architecture of your own system. That's fine if we're building a dog house. If this is a cathedral, something your pipeline will depend on, you want to understand every part. Shall I go ahead and decide?

If they say yes: build it, make sensible, cautious choices (smallest scope, draft only, freshness check on), and write every decision you made on their behalf in the spec under "Decisions the agent made". Tell them where that file is.

## Write the spec

Save `specs/<yyyy-mm-dd>-<short-name>.md` using `specs/_template.md`. Then show them a short plain-words version in the chat and ask: "Is this what you want me to build?"

Only start building after a yes. If they change something, update the spec first.

Then hand over to the right skill: `build-workflow` for a new workflow, `rebuild-table` for turning a table into a workflow.

Tip for long sessions: the spec is written so that a fresh session can build from it. If the conversation has become long, suggest they start a new session and say "build the spec in specs/<file>".
