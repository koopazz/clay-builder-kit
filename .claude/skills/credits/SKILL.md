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

## After a run

1. Per run: `clay workflows runs get <runId>` gives `dataCreditsUsed` and `actionCreditsUsed`.
2. Per step: `clay workflows analysis aggregate --workflow <workflowId> --input '{"groupBy":["node"]}'` shows which step spent the credits. If Clay says run analysis is not enabled for the workspace, say so and report per-run cost only.
3. `clay credits balance` again. The drop should match the runs. If it does not, say so and look for other activity before going further.
4. Tell them in plain words: what ran, what it cost, which step cost it, the new balance.
5. Add a line to `logs/credit-ledger.md`.

## The ledger

One line per run or batch in `logs/credit-ledger.md`:

| Date | What ran | Records | Data credits | Actions | Which step spent it | Balance after | Run ID |
|---|---|---|---|---|---|---|---|

Tests go in the ledger too. A test costs the same as a real run.

## When they ask "what has this cost?"

Read the ledger and summarise: the total since setup, the biggest items, and the cost per record of each workflow. For a wider view across the workspace, `clay workflows analysis aggregate --input '{"groupBy":["workflow"]}'`, and point them to the Usage dashboard in Clay for spend over time.

## Limits and budgets

- `clay budgets list` shows budgets you can use. The CLI cannot create one; an admin does that in Clay.
- Clay's documentation says hard budgets and per-workflow credit limits are Enterprise features set by an admin, and that a new workflow has no spend cap by default. Do not promise a hard stop unless a budget shows in the list.
- On most plans the control is behaviour: test on a few rows, check freshness before paying, read the cost, then decide. Say this honestly if they ask how to cap spending.
- Never buy credits, enable auto top-up or change a budget. If they ask for a top-up, explain that it spends real money and that they should do it themselves in Clay.

## Ways to spend less

Suggest these when a cost looks high:

- Narrow the segment before running, instead of running everything.
- Check each paid step's own date stamp so nothing is paid for twice.
- Drop paid steps whose result nobody uses.
- Put the cheap check first, so the expensive step runs only on records that pass it.
