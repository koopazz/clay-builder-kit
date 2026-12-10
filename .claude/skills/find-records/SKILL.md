---
name: find-records
description: Find net-new companies, people, job postings or lookalikes with Clay's search, and bring search results into Audiences. Use when the person wants to find new companies, people, hiring companies, job postings or lookalikes, build or widen a list of their market, or save search results into Audiences.
---

# Find records

Written 10 December 2026 for kit v1.1. Parts of it are still being proven in the dry run (step 11); those parts are marked. Clay's plugin skills (`searches`, `searches-advanced`) and `clay searches --help` are the live reference for the query grammar.

The order never changes: check Audiences, write the query, show it, switch off what fires on new records, save small through a named workflow, report the cost. Clay's own order is the same: Audiences first, then Search.

## 1. Check Audiences first

Before searching, look at what they already hold.

- Count what matches the same rules in Audiences (`clay audiences records search-count` with a filter). Reading Audiences is free.
- Say it in one line: "You already have 14 companies that fit. I'll look for new ones."
- If what they asked for is already there, stop and say so. Nothing to search.

## 2. Write the query from their company context

Read `context/company.md`: the ICP (industry, size, where), the personas, the buying signal, "Not a fit" and the do-not-contact rules.

- Companies: `select from companies where …` with their size, location and industry.
- A hiring signal is one company search with a job filter, for example `jobs.exists(job_still_open = true and job_title is_similar_to ("GTM Engineer") and job_description contains "Clay")`. It returns the hiring companies, not the postings.
- People: only inside companies they have approved. Scope with `clay.filter_to_companies(...)`, cap per company with `limit N by clay_company_id`, and match titles with `job_title is_similar_to (...)`. Take personas in the order company.md gives.
- Apply "Not a fit" in the query itself (excluded titles, excluded company types, excluded regions). What cannot be filtered goes into a check after the search; say which.
- One posting per row (a job list) is a workflow step, "Find active job openings" (Clay 0.5 credits per company). Lookalikes are workflow steps too: "Find company lookalikes" / "Find people lookalikes" (Clay, 1 credit each), from a seed they name.
- Run `clay searches query-mode reference` and `clay searches --help` before writing a query in a new session. The grammar is Clay's, not ours.

## 3. Show before you save

Before anything is saved, show them three things:

1. **The query in plain words.** "US and Canada, 50 to 2,500 people, B2B software, with an open GTM Engineer or RevOps job that mentions Clay. No agencies or recruiters."
2. **The count.** Too many: narrow it. Zero: one filter is too strict; say which you suspect.
3. **Two examples.** Name, size, where, and for a hiring search the posting. Ask them to open one posting and check it. No long lists of people's names in the chat.

Ask: "Does this look like your market?" Fix the query until they say yes.

## 4. Check the search limit

Search results are capped by plan, separately from credits (Clay CLI help, 10 Dec 2026): Free 50 per request and 100 per 30 days; Trial 50 per request and 10,000 for the trial; Flex 500 per request and 50,000 per 30 days; other paid self-serve 500 per request and 1,000,000 per 30 days; Legacy paid 1,000,000 per year; Enterprise 500 per request and 10,000,000 per 30 days. The cap is shared with the API and MCP.

Ask their plan if `context/clay-workspace.md` doesn't say (the CLI does not show it). Say what this search will use of the cap. If Clay returns a quota error, stop and tell them plainly; do not retry.

## 5. Switch off what fires on new records, before anything lands

New records arrive with every "<what> enriched" stamp empty. Any segment built as "stamp is empty or old" (the kit's own freshness segments) takes them in at once, and any live workflow triggered by that segment starts paying for them. Found in the dry run (10 Dec 2026): five searched people would have set off a profile lookup and an email waterfall each, with nobody asking.

So, before the first save:

1. List every automatic trigger: `clay workflows triggers list --scope live`, and look for `audience_segment` triggers (and `--segment-id ALL`). Check signals watching Audiences too (`clay signals list`).
2. For each one, say in plain words what it would do to the new records and what it would cost: "Each new person joins 'Profile not enriched in 30 days' and gets a profile lookup (0.5) and an email search (up to 3.2)."
3. **Recommend switching those workflows off completely during the import**: pause every trigger on them, the manual one too (`clay workflows triggers update <triggerId> --input '{"status":"paused"}'`), then read the status back. Do it on their yes. Resuming needs their approval in Clay.
4. Write down what you paused in `logs/build-log.md` and `context/clay-workspace.md`, and remind them at the end of the session that it is off.
5. Turning them back on is a separate decision with its own estimate: everything the import added will be enriched at once. Ask whether those records need it at all (for example, an email search is wasted if they don't send email).

## 6. Save small, through a named workflow

- **The first save is small: about 10 companies.** People come after, and only inside the companies they approved.
- Save only through a named workflow, `Data Import <date> - <what>` (for example `Data Import 10 Dec 2026 - Hiring GTM Engineers`), that writes with Write to Audiences steps matched on domain, LinkedIn URL or email, fill-empty only. Keep it after it runs. Never `clay audiences records write` for search results.
- Records already in Audiences must be matched, not created twice. Count before and after, and say how many were new and how many merged.
- Afterwards, offer a segment of "Workflows contains this import", so they can see exactly what came in.

### The route

The search can live inside the workflow itself, which is the kit's way (Tanay, 10 Dec 2026): preview the query and count in the terminal (`clay searches`), then put the same query in the import workflow. Read from Clay on 10 Dec 2026; creating one from the CLI is being proven in dry-run step 11.

- **A. Search as the trigger ("Find leads").** Trigger type `action_source_scheduled` with `dataSource` `{"kind":"cpj_criteria","entityType":"companies"|"people","dslQuery":"<query>"}`. One run per record found. Per Clay's plugin docs it **always runs the published version**, so it cannot be tested as a draft: publishing it is the first real run. Say that before they decide.
- **B. Search as a step ("Find companies" / "Find people").** Node type `data_source` with the same `dataSource` block, after a manual or CSV trigger. Output `$.records`, a list the next steps repeat over (company items carry clay_company_id, name, size, domain, country, industry, linkedin_url and more). `clay workflows nodes insert` does not list it; try `clay workflows nodes create <wf> --input '{"nodeType":"data_source","name":"…","dataSource":{…}}'`.
- **C. Fallback.** Run the search in the terminal, save the results as a CSV, and import it with the CSV-trigger Data Import workflow (the `build-workflow` skill). Draft-testable.

Decided in dry run step 11 (10 Dec 2026): **A is the default.** Built from the CLI, it opens in Clay's web app as normal filters with a free live preview and count; the person can edit it there and you see the edit straight away (`clay workflows triggers get`). Each run takes up to the result limit of records it has not found before, so a re-run or a schedule adds only new ones. Searches and Write to Audiences cost 0 credits. A saved search cannot be made or attached from the CLI; the person can save one by hand in the web app.
After the first run, read every Write to Audiences mapping back: Clay adds its own "search writeback defaults" on first configuration, set to overwrite, and on a people branch they can copy the person's location onto the company. Remove them and set everything to fill-empty. For people, filter the person's own `location_country`, not only the company's HQ, and exclude customers and partners by domain.

Follow `build-workflow` for the rest: describe every step, test on the top row or two, show the summary, run the rest on a yes.

## 7. Tell the cost, before and after

Use the `credits` skill. The credit cost of a search is not confirmed (Clay's estimate for its own agent is 4 to 12 credits to build and run one), so:

- Before: the balance, the search-limit use, and "the credit cost of a search isn't known yet; I'll read the balance after".
- Lookalikes and job lists have listed prices; multiply by the number of seeds or companies.
- After: what it really cost, which step, the new balance, a line in `logs/credit-ledger.md`.

## Never

- Never save search results while a live workflow would enrich them automatically, unless they chose that with an estimate in front of them.

- Never contact anyone. Finding records is not outreach. No sequence, no email, no sync to an outreach tool.
- Never save people outside approved companies, or anyone on the do-not-contact list or matching "Not a fit".
- Never save a big first batch "to save time". The CLI cannot delete Audiences records.

## Write it down

- The spec in `specs/`: the query, the count, the slice size, what was excluded and why.
- `logs/build-log.md`: the import workflow, its ID and what it saved.
- `context/clay-workspace.md`: the plan's search limit if you learned it, and the new segment.
- `.claude/skills/clay-reference/notes.md`: anything Clay did differently from this skill.
