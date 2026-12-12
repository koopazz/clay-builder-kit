---
name: find-records
description: Find net-new companies, people, job postings or lookalikes with Clay's search, and bring search results into Audiences. Use when the person wants to find new companies, people, hiring companies, job postings or lookalikes, build or widen a list of their market, or save search results into Audiences.
---

# Find records

Written 10 December 2026 and proven the same day in the practice run: three search runs (30 records in), 0 credits. Job-posting searches, job lists and lookalikes were not run; those lines are marked "from help". Clay's plugin skills (`searches`, `searches-advanced`) and `clay searches --help` are the live reference for the query grammar.

The order never changes: check Audiences, write the query, show it, switch off what fires on new records, save small through a named workflow, report the cost. Clay's own order is the same: Audiences first, then Search.

## 1. Check Audiences first

Before searching, look at what they already hold.

- Count what matches the same rules in Audiences (`clay audiences records search-count` with a filter). Reading Audiences is free.
- Say it in one line: "You already have 14 companies that fit. I'll look for new ones."
- If what they asked for is already there, stop and say so. Nothing to search.

## 2. Write the query from their company context

Read `context/company.md`: the ICP (industry, size, where), the personas, the buying signal, "Not a fit" and the do-not-contact rules.

- Companies: `select from companies where …` with their size, location and industry.
- A hiring signal is one company search with a job filter, for example `jobs.exists(job_still_open = true and job_title is_similar_to ("GTM Engineer") and job_description contains "Clay")`. It returns the hiring companies, not the postings. (From help; not run.)
- People: only inside companies they have approved. Scope with `clay.filter_to_companies(...)`, cap per company with `limit N by clay_company_id`, and match titles with `job_title is_similar_to (...)`. Take personas in the order company.md gives. (From help. Ran instead: a people query filtered on the company's size, industry and country, and a search step scoped to one company with `company.domain = "{{company_domain}}"`.)
- **Filter the person's own country** (`location_country in (...)`), not only the company's headquarters. A US company search returned people based in India and the UK.
- **Exclude customers, partners and do-not-contact companies by domain, in every query.** The first search in the practice run returned the Head of Marketing at the user's own partner. If `context/company.md` does not list those domains, ask for them before the first search. Until their CRM's do-not-contact list is somewhere you can read, this list is the only protection.
- A fuzzy title match (`is_similar_to "Head of Growth"`) pulled in an intern. Exclude junior seniorities (`not seniority in ("Intern / In Training")`; the value is spelled exactly like that) and read the titles in the preview.
- Apply "Not a fit" in the query itself (excluded titles, excluded company types, excluded regions). What cannot be filtered goes into a check after the search; say which.
- Search results are only as good as Clay's data: a 5,000-person company passed an "at most 2,500 employees" filter because its two size fields disagreed, and a media company was filed under software. That is why step 3 shows examples.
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

New records arrive with every "<what> enriched" stamp empty. Any segment built as "stamp is empty or old" (the kit's own freshness segments) takes them in at once, and any live workflow triggered by that segment starts paying for them. Found in the practice run (10 Dec 2026): five searched people would have set off a profile lookup and an email waterfall each, with nobody asking.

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
- Afterwards, create a segment of "Workflows contains this import" (one for companies, one for people if both were saved). It is the saved records' home (rule 9), and it shows exactly what came in. Then update the "Unattributed" segments and run the check in the `record-homes` skill.

### The route

The search lives inside the import workflow itself: preview the query and count in the terminal (`clay searches query-mode create`, free), then put the same query in the workflow. All three routes below ran on 10 Dec 2026.

- **A. Search as the trigger ("Find companies" / "Find people"). The default.** `clay workflows triggers create <workflowId> --input '{"triggerType":"action_source_scheduled","dataSource":{"kind":"cpj_criteria","entityType":"companies"|"people","dslQuery":"<query>"}}'`. One run per record found. Then a free clean-up step and Write to Audiences.
  - It **always runs the published version**, so it cannot be tested as a draft: publishing and running it is the first real run. Say that before they decide, and keep the result limit at 5 for the first run. Run it by hand with `clay workflows runs test <workflowId> --trigger <triggerId>`.
  - In Clay's web app the trigger opens as ordinary filters with a live preview and a count, both free. Tell them they can open it and change a filter; read their change back with `clay workflows triggers get` and say what it did to the count. Their edit and your query are the same thing.
  - **The result limit is the dose per run, of new records.** A run takes up to N records it has not found before; a second run takes the next N. So a schedule ("Run type: Scheduled" in the web app) keeps adding new matches. Do not set a schedule without a yes; manual is the default.
  - A saved search cannot be made or attached from the CLI. The workflow is the saved search. They can also save one by hand in the web app.
- **B. Search as a step mid-workflow.** `clay workflows nodes create <workflowId> --input '{"nodeType":"data_source","name":"…","dataSource":{…}}'`. Its query can use a value from an earlier step (`inputSchema` maps it, the query uses `"{{company_domain}}"`). Output `$.records`, a list the next steps repeat over. Use it to find people at a company another step or a signal handed you. It can be draft-tested. 1 action per run, 0 data credits.
- **C. Fallback.** Run the search in the terminal, save the results as a CSV, and import it with the CSV-trigger Data Import workflow (the `build-workflow` skill).

### What bites, and what to do

- **Clay adds its own field mappings.** The first time a Write to Audiences step is set up after a search, Clay adds "search writeback defaults" that overwrite. They did not show when the step was read back straight after building; they showed after the first run. On the people branch they copied the person's city and country onto the company. So: after the first run, read every Write to Audiences mapping again, remove what you did not put there, set everything to fill-empty, and check a company record's country against its headquarters.
- **Match companies on Clay's company ID or domain.** A person's search result can have no company ID (the value came back as `\N`), and the company write then fails and the person is not saved. The clean-up step passes the ID only when it is a positive whole number, and passes the domain (`matched_experience.company.domain`) as the second key.
- **Duplicates.** Clay stored one person's LinkedIn URL in a different form than the search returned, and the next run created that person twice. After every run compare "new records" with the result limit; more than expected means duplicates. Clay stores LinkedIn URLs without "www.".
- Some companies were already in Audiences, uncounted, left by older searches. They were matched, not duplicated; say "N were already here" rather than "N new".

Follow `build-workflow` for the rest: describe every step, test on the top row or two, show the summary, run the rest on a yes.

## 7. Tell the cost, before and after

Use the `credits` skill. In the practice run a search inside a workflow, and writing its results to Audiences, cost 0 data credits and 0 actions across 30 runs (one Enterprise workspace; a search step mid-workflow cost 1 action). Still read the balance before and after:

- Before: the balance, the search-limit use, and "this was free when tested; I'll confirm with the balance after".
- Lookalikes and job lists have listed prices (from help, not run); multiply by the number of seeds or companies.
- The real cost of an import is what fires afterwards (step 5).
- After: what it really cost, which step, the new balance, a line in `logs/credit-ledger.md`.

## Never

- Never save search results while a live workflow would enrich them automatically, unless they chose that with an estimate in front of them.

- Never contact anyone. Finding records is not outreach. No sequence, no email, no sync to an outreach tool.
- Never save people outside approved companies, or anyone on the do-not-contact list or matching "Not a fit".
- Never save a big first batch "to save time". The CLI cannot delete Audiences records.

## Write it down

- The spec in `specs/`: the query, the count, the slice size, what was excluded and why.
- `logs/build-log.md`: the import workflow, its ID and what it saved.
- `context/clay-workspace.md`: the plan's search limit if you learned it, the new segment and its kind (home), and the numbers from the `record-homes` check.
- `.claude/skills/clay-reference/notes.md`: anything Clay did differently from this skill.
