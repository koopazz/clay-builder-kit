# Changelog

What changed in each version of the Clay Builder Kit. Newest first.

## 1.3 (12 December 2026): every record has a home, and safe updates

A new rule: every person and every company in Audiences belongs to at least one segment, always. Before this, nothing in the kit stopped a record from sitting outside every segment, where nobody sees it.

Not yet proven: this version was written without a practice run. How Clay's filter handles "matches none of these" (negation, blank values, referring to another segment) is marked "not run" in the notes, and the agent reads the CLI's help before the first use.

Also new: a safe way to update the kit. Before this, an agent asked to "get the latest version" could copy a fresh kit over the folder and wipe the person's company context, logs and specs.

Updating

- New skill `update-kit`, with a script (`update.sh`) and a list of the kit's own files (`kit-files.txt`). An update replaces only the kit's files, shows its plan first, backs up every replaced file to `.kit-backups/`, deletes nothing, and refuses to replace anything in `context/`, `logs/` or `specs/` (the blank spec template aside). The script was tested on a copy of 1.2 with made-up work in it: every file of the person's came through unchanged.
- `notes.md` is never replaced: the agent merges the kit's new notes into it and keeps every line learned in the person's workspace.
- New sections or columns in a template are added to the person's own file, by adding only, on their yes.
- `CLAUDE.md`: a new section "Updating the kit, and what is theirs". Unzipping over the folder, re-downloading it, and `git pull` / `reset` / `checkout` / `stash` / `clean` are never used to update.
- New file `context/preferences.md`: the person's preferences live here, not in `CLAUDE.md`, so an update cannot lose them. The agent reads it at the start of every session.
- New file `UPDATING.md` for the human, including the sentence to say to an agent on 1.2 or older, which does not know these rules yet.

Rules (`CLAUDE.md`)

- New rule 9, "Every record has a home". A home is a segment a record stays in (an import's segment, a tier, "Customers"). A work queue such as "Email not enriched in 30 days" is not a home, because records leave it. Two catch-all segments, "Unattributed people" and "Unattributed companies", hold whatever no home matches.
- The check is three free counts per record type: the total must equal the number of records matching any home or the catch-all.
- Start of every session: the agent runs the check, and says nothing when it passes.
- An import's "Workflows contains this import" segment is now required, not offered.
- Before archiving a segment, changing a home segment's rule or deleting a field a segment filters on, the agent counts the records that would lose their only home and says so.
- A catch-all never has a trigger, a signal or a sync on it, and is never archived.

Skills

- New skill `record-homes`: the three kinds of segment, the catch-alls, the check, when to run it, and how to empty "Unattributed" without guessing.
- `setup`: new step 8 creates the two catch-all segments on a yes and runs the first check. The balance check is now step 9 and the wrap-up step 10.
- `build-workflow`, `find-records`: the import segment is required; the catch-alls are updated and the check is run after every import or search save.
- `test-before-live`: records a test created need a home too.
- `clay-reference/notes.md`: a "not run" line for the catch-all segments.

Files

- `context/clay-workspace.md`: the Segments table has a Kind column (home, work queue, catch-all), and a new section "Every record has a home" holds the catch-all IDs and the numbers of each check.
- `specs/_template.md`: a line for the home segment of any records a build creates.
- `START-HERE.md`: the setup list and "What your agent will always do" mention it.

## 1.2 (11 December 2026): workflow functions, Classify, and Clay's other doors

The practice run was finished on 11 December 2026 in the same workspace (Enterprise plan, Clay CLI 1.29.0): a workflow function built, published and called; a Classify step built and run as a gate; Clay MCP tried from a chat app; Clay's own agents looked at.

Covered and proven: everything in 1.1, plus workflow functions and Classify.

Notes only: Clay MCP (Clay inside ChatGPT or Claude) and Clay's own agents (the global agent and Sculptor). The global agent was not switched on in the practice workspace, so its notes come from Clay's documentation and are marked that way.

Not yet covered: CRM sync, sequences, ad syncs.

Rules (`CLAUDE.md`)

- Rule 1: before planning, the agent checks whether a workflow function or another workflow already does part of the job. "Don't repeat yourself."
- Rule 3: publishing from the agent does not run the records already waiting. Clay's web app has a "Run workflow after publishing" option that does; it is off unless picked.
- Rule 7: a recorded decision carries its scope (what it was about, and when), so it is not applied to something else later.
- New: look before saying "the CLI can't". The agent lists what exists, reads the help of every sub-command, searches Clay's plugin skills and reads Clay's workflows docs first.
- New: Clay's own agents and chat apps do not follow the kit's rules. If the person used one, the agent reads the balance, looks at what changed and logs it.

Skills

- `build-workflow`: new section "Reuse: workflow functions". When the same paid steps would sit in two workflows, the agent proposes one workflow function, with its inputs, outputs and statuses written in the spec. It builds and tests the steps in an ordinary workflow, then turns them into a function with one command (`clay workflows groups publish-as-function`, ran 11 December 2026). The function does its own date-stamp check and write-back, is tested on named inputs (the repeat call must be free), and must be published before anything can call it. Step 6 now mentions the web app's "Run workflow after publishing" option.
- `credits`: new section "When a function is called". A workflow or a table that calls a function does not show what the call cost. The agent reads the function's own runs and the balance, and writes one ledger line. Chat-app and Clay-agent spend added to the places unexplained spend can come from.
- `five-questions`: the "is it already built?" check.
- `clay-reference`: a short routine to follow before saying "Clay can't do that".
- `clay-reference/notes.md`: new sections for Functions, Classify, and Clay MCP and Clay's own agents. New lines: counting a saved segment, blank steps after `nodes insert`, a table calling a workflow function, `clay tables list` not sorted by date, workflows cannot be filed in folders from the CLI.

Classify, in short: a gate, not a score. Free rules first, Classify for what rules get wrong, the uncertain ones to a person. It gives a category, a confidence and a probability for every category, and no reason. It is free during Clay's alpha ("through Jan 31") and will cost something afterwards.

Files

- `samples/classify-companies.csv` and `samples/classify-companies-answer-key.csv`: 20 made-up companies to practise Classify on, with the expected answers.
- `specs/_template.md`: a section for a workflow function's contract (inputs, outputs, statuses, callers), and a line for paid steps done by calling a function.

Still open

- Duplicate people when Clay stores a different LinkedIn URL than a search returned: the kit detects them after an import; it cannot prevent them.
- A repeat lookup on the same record was free in our tests. The kit still estimates it at full price.
- Clay CLI 1.31.1 is out; these notes were checked on 1.29.0.

## 1.1 (10 December 2026): the core, proven

The whole core was run end to end in one Clay workspace (Enterprise plan): setup, company context, a first import, segments, credits, two paid enrichment workflows taken live, a table rebuilt as a workflow, a shared Claygent, a market search and a job posting signal. Everything learned is now in the rules, the skills and the Clay notes.

Covered and proven: setup, company context, Audiences (imports, segments, fields), credits, workflows (build, test, publish, go live small), table rebuilds, Claygent, finding companies and people, job posting signals.

Not yet covered in 1.1 (workflow functions and Classify arrived in 1.2): Functions, Classify, Clay MCP, Clay's own agent, CRM sync, sequences, ad syncs.

Rules (`CLAUDE.md`)

- One date stamp for each thing paid for separately, with its own window; the stamp is checked by the segment and again inside the workflow.
- Rule 8, "Know every field": a field map in `context/data-fields.md`, one format per field the system decides with, a free clean-up step before every write.
- Every import is a named "Data Import" workflow, so every record can be traced to where it came from. Live enrichment is paused before an import.
- Every workflow step has a plain description and sits in a labelled stage. Every published version has a name and notes.
- Publishing does not run records already waiting, and new ones can take up to an hour.
- The web app's Run test button runs every record; the agent tests on named rows.
- A paid refresh overwrites; an import only fills empty fields. A lookup that finds nothing is not charged data credits.
- Every search excludes customers and partners. Duplicates are checked after every import.
- Signals: created paused, capped at creation, one of each type per set of companies.
- A shared Claygent has no draft: the agent lists what an edit will change first.
- The agent names the AI connection every AI step uses.
- At the start of a session the agent compares the credit balance with its ledger.
- The agent never sends the person to the web app for something it can do itself.

Skills

- New: `find-records` (search Clay for companies and people, save a small slice through a named import).
- `setup`: the agent installs Clay's plugin itself; takes an existing customer-profile doc instead of interviewing; maps fields instead of creating them; mentions budgets only when one exists.
- `build-workflow`: the in-workflow stamp check, waterfalls, AI connections, a copy of every code step in the spec, what publishing does and does not do, starting small on a live trigger, the import recipe.
- `test-before-live`: check every written field against the step's output after the first row; signal tests; bulk clean-up through a segment.
- `credits`: real prices seen, why Clay's own estimate can be wrong, where unexplained spend comes from.
- `rebuild-table`: reads the table's rows as well as its settings; keeps the table's own start (a webhook stays a webhook); checks Audiences before re-buying what a column buys.
- `clay-reference/notes.md`: rewritten from the practice run on Clay CLI 1.29.0, with new sections for searches, signals, Claygents, publishing and triggers.

Files

- New: `context/data-fields.md`, `samples/`, `CHANGELOG.md`, and "Do not contact" and "Live and automatic" sections in `context/clay-workspace.md`.

## 1.0 (10 December 2026)

First build: the rules, seven skills (setup, five-questions, build-workflow, test-before-live, credits, rebuild-table, clay-reference), the spec template and three empty logs.
