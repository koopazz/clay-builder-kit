# Changelog

What changed in each version of the Clay Builder Kit. Newest first.

## 1.1 (10 December 2026): the core, proven

The whole core was run end to end in one Clay workspace (Enterprise plan): setup, company context, a first import, segments, credits, two paid enrichment workflows taken live, a table rebuilt as a workflow, a shared Claygent, a market search and a job posting signal. Everything learned is now in the rules, the skills and the Clay notes.

Covered and proven: setup, company context, Audiences (imports, segments, fields), credits, workflows (build, test, publish, go live small), table rebuilds, Claygent, finding companies and people, job posting signals.

Not yet covered (coming in later versions): Functions, Classify, Clay MCP, Clay's own agent, CRM sync, sequences, ad syncs.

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
