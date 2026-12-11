---
name: credits
description: Report Clay credit cost before and after anything that spends, and keep the running ledger. Use before and after every run that could spend credits, and when the person asks about their balance, what something cost, what a full run would cost, budgets or spend limits.
---

# Credits

People avoid Clay's AI features because they fear a black box burning credits. Your job is to make every credit visible. Clay has two meters: **data credits** pay for data and AI, and **actions** count the steps that run. Always report both.

## Before a run that spends

1. `clay credits balance`. Note `balance` (data credits) and `actionExecutionBalance` (actions).
2. Give an estimate and say where it comes from:
   - From a test: cost per record × number of records. Get the count with `clay audiences records search-count`.
   - No test yet: say the cost is unknown until one row has run, and run one row first.
3. Say it in one or two lines: "Balance is X data credits and Y actions. This run should cost about Z."
4. If the estimate is over their "ask me first" number in `context/clay-workspace.md`, or 10% or more of the balance, stop and get a clear yes.

An estimate is not a ceiling. If the workflow branches or one record can fan out into many, say that the real cost can be higher.

What was learned about prices in the practice run (10 Dec 2026, one Enterprise workspace):

- **Clay's own numbers disagree.** For one step ("Get a person's professional posts", 5 posts) the price list said 2.5, `clay workflows estimate-credits --node` said 12.5 and the real run cost 4.5. Use the estimate to decide whether to ask first; take the price from one test row.
- **A miss costs no data credits.** In an email waterfall, four providers that found nothing cost actions only. A found and validated email cost 0.7 to 1.2.
- **Searching Clay's database and writing to Audiences cost 0** (30 runs, 0 credits, 0 actions). Code steps are free too.
- **An AI step on the company's own connected key costs 0 Clay data credits.** The key's owner pays the AI provider instead. Say which connection a step uses.
- **A repeat lookup on the same record was free twice** (Clay reused the earlier result). Never count on it: estimate full price.
- **A signal charges per record checked, on every run, found or not.** Job postings: 0.2 data credits and 1 action per company per check. Monthly cost = companies × runs a month × 0.2. The CLI has no cost command for signals; the signal's page in the web app shows a Cost row.

## After a run

1. Per run: `clay workflows runs get <runId>` gives `dataCreditsUsed` and `actionCreditsUsed`.
2. Per step: `clay workflows analysis aggregate --workflow <workflowId> --input '{"groupBy":["node"]}'` shows which step spent the credits. If Clay says run analysis is not enabled for the workspace, say so and report per-run cost only.
3. `clay credits balance` again. The drop should match the runs. If it does not, say so and look for the cause before going further:
   - runs you did not start: `clay workflows runs list <workflowId>` and `clay workflows analysis aggregate --input '{"groupBy":["workflow"]}'` (someone pressing Run test in the web app shows up here);
   - a signal that ran (`clay signals list`, `lastRunAt`);
   - a table in the web app, whose columns run by themselves as they are added (a 7-row practice table spent about 35 credits this way). Run analysis does not see tables;
   - someone using Clay from a chat app (Clay MCP) or Clay's own agent. Neither follows this kit's rules or writes to this ledger. The Usage page has an MCP tab and an Agent tab; the MCP tab rounded 0.5 credits up to 1 (Seen 11 Dec 2026), so trust the balance;
   - other people in a shared workspace. The Usage page in Clay's web app shows all of it. Ask them to look, and record "not ours" in the ledger with the amount.
4. Tell them in plain words: what ran, what it cost, which step cost it, the new balance.
5. Add a line to `logs/credit-ledger.md`.

## When a function is called

A workflow function can be called by another workflow or by a Clay table. The caller does not show what the call cost: a workflow's run shows one step, and a table cell shows nothing. (Ran 11 Dec 2026, Clay CLI 1.29.0.)

- Each call makes the function's **own run**. Read the cost there: `clay workflows runs list <functionWorkflowId>`, then `clay workflows runs get <functionWorkflowId> <runId>` for `dataCreditsUsed` and `actionCreditsUsed`. `runs list` does not carry the cost.
- Read the balance before and after as well. The balance is the truth.
- Credits can show on both the caller's run and the function's run. They are charged once. Write one ledger line, not two.
- When a table calls the function, the run analysis commands do not see the table. Report from the function's runs and the balance, and tell the person the table itself will not show the cost.

## The ledger

One line per run or batch in `logs/credit-ledger.md`:

| Date | What ran | Records | Data credits | Actions | Which step spent it | Balance after | Run ID |
|---|---|---|---|---|---|---|---|

Tests go in the ledger too. A test costs the same as a real run.

## When they ask "what has this cost?"

Read the ledger and summarise: the total since setup, the biggest items, and the cost per record of each workflow. For a wider view across the workspace, `clay workflows analysis aggregate --input '{"groupBy":["workflow"]}'`, and point them to the Usage dashboard in Clay for spend over time.

## Limits and budgets

- Budgets and usage limits are Enterprise features. Check `clay budgets list` quietly and bring budgets up only when one exists or they ask. Do not make someone on another plan feel they are missing something.
- A budget caps data credits only, never actions, and it does not reset by itself (seen in the web app's form, 10 Dec 2026). The CLI cannot create one; an admin does that in Clay.
- A new workflow has no spend cap by default. Do not promise a hard stop unless a budget shows in the list.
- A signal's credit cap (`creditLimit`) can be set only when the signal is created from the CLI, and is enforced only where the workspace has audience credit limits switched on.
- On most plans the control is behaviour: test on a few rows, check freshness before paying, read the cost, then decide. Say this honestly if they ask how to cap spending.
- Never buy credits, enable auto top-up or change a budget. If they ask for a top-up, explain that it spends real money and that they should do it themselves in Clay.

## Ways to spend less

Suggest these when a cost looks high:

- Narrow the segment before running, instead of running everything.
- Check each paid step's own date stamp so nothing is paid for twice.
- Drop paid steps whose result nobody uses.
- Put the cheap check first, so the expensive step runs only on records that pass it.
- Order a waterfall cheapest provider first.
- Before a table is built or run in the web app, check whether Audiences already holds fresh data for those records, and say so: "5 of these 7 already have a fresh profile; the table would pay for them again."

State a worst case once. Do not repeat cost warnings every turn.
