# Clay notes

- **Last checked: 2026-12-10**
- CLI version when checked: 1.9.0 (the latest published that day was 1.29.0, so some help text below may be behind)
- "Ran" lines were run in one workspace on the Enterprise plan, on dummy records. Other plans may behave differently.

## How the CLI behaves

- Help: every command prints JSON on success. Errors are `{ "error": { "code", "message" } }` with a non-zero exit code.
- Help: exit codes. 1 general (includes `quota_exceeded`, `plan_upgrade_required`, `upgrade_required` meaning the CLI is too old). 2 `validation_error`. 3 auth problems. 4 `rate_limited`. 5 network. 6 `not_found`.
- Help: `plan_upgrade_required` means the workspace plan lacks the feature. Do not retry; an admin must upgrade. Not triggered hands-on.
- Docs: some commands that delete, send or run at scale return `approval_required`; a person approves them.
- Docs: Viewer and Sales Rep roles cannot sign in to the CLI ("Editor access required").

## Commands

Top-level commands seen in `clay --help`: whoami, approvals, budgets, campaigns, claygents, credits, knowledge-hub, login, logout, onboard, routines, schedules, searches, signals, audiences, ad-syncs, functions, tables, folders, workbooks, workspaces, workflows, webhooks, users, api-keys, app-accounts, feedback, support, update.

### Commands the kit uses

| For | Command | Status |
|---|---|---|
| Who and where | `clay whoami`, `clay workspaces list/current/switch` | Ran |
| Update | `clay update --check`, `clay update` | Ran (`--check`) |
| Balance | `clay credits balance` → `balance`, `actionExecutionBalance` | Ran |
| Budgets | `clay budgets list` (list only) | Ran: returned an empty list |
| Company context | `clay knowledge-hub business-context get` (read only) | Ran: `not_found`, "Knowledge Hub is not available in this workspace" |
| Fields | `clay audiences fields list/create/update/delete --entity-type people\|companies` | Ran: list, create (date type). Others Help |
| System fields | `clay audiences fields list --include-system` shows Clay's own `created_at`, `updated_at`, `origin_source_id`, `sources`, `workflows` | Help |
| Segments | `clay audiences create/list/get/update/archive` with a `--filter` | Ran: create with a date filter |
| Records | `clay audiences records get/search-ids/search-count` | Ran: get, search-count |
| Workflows | `clay workflows create/get/update/publish/delete`, `graph get/validate`, `nodes`, `triggers`, `diagram`, `snapshots`, `versions list` | Ran: building a draft, `versions list`. Publish not run |
| Test data | `clay workflows test-data list/seed/add/run/delete` | Ran: run |
| Runs | `clay workflows runs test/get/list/steps` | Ran: test, get |
| Cost by step | `clay workflows analysis aggregate --workflow <id> --input '{"groupBy":["node"]}'` | Ran |
| Tables | `clay tables list`, `clay tables columns get <tableId>` | Ran |

## Audiences

- Ran: custom date fields can be created on people and on companies. 0 credits. Use plural `people` / `companies`; singular is rejected (Help).
- Help: field data types are text, number, email, url, date, boolean. A name already in use gets a suffix such as "(2)", so read the returned name. A workspace has a limit on fields per data type.
- Ran: a workflow code step produced the current UTC time as ISO text, and an `upsert-audiences-record` step wrote it into the date field on a person. `clay audiences records get` read it back.
- Ran (10 Dec 2026): a workflow writing to a company record (`upsert-audiences-record`, `entityType` ACCOUNT, matched on domain). The step returns the record id as `$.result.entityId`.
- Ran: a segment with "date stamp is empty OR not within the last 30 days" works for both halves (10 Dec 2026: a stamp dated 1 Oct matched, a stamp dated today did not). A date in the FUTURE counts as "not within the last 30 days", so a wrongly future-dated stamp keeps the record in the segment: take the time from the machine.
- Kit design (10 Dec 2026): one date stamp per separate paid lookup, named "<what> enriched" ("Email enriched", "Firmographics enriched"), tracked in `context/data-fields.md`. A single record-level "Last enriched" was dropped because it cannot tell which data is fresh.
- Help: `clay audiences fields create` has no description flag; `clay audiences fields update <fieldId> --entity-type <people|companies> --description "..."` sets one (Ran 10 Dec 2026). `fields list` returns id, name, description, dataType, createdAt, updatedAt, isDefaultField, isSystemField, but not who created a field or which workflow writes it. `clay audiences fields segments <fieldId>` lists the segments that filter on a field.
- Help: a segment holds only a name, description and filter; the CLI has no per-segment column settings. `fields update --hidden true|false` and `--order` hide or reorder a field in "Audiences views" (not yet run; appears to be workspace-wide, not per segment).
- Help: date filter operators are `WithinLast`, `NotWithinLast`, `WithinNext`, `NotWithinNext` (with a number and `timeUnit` of day, week or month), `Before`, `After`, `Empty`, `NotEmpty`. They work only on fields whose data type is date. The filter format is documented in `clay audiences create --help`.
- Help: `clay audiences records search-count` counts a segment or an ad-hoc filter without paging through it.
- Help: Clay keeps system fields on each record, including where it came from and which workflows touched it. Coverage varies; check before relying on them. Do not write to system fields.
- **The CLI cannot delete Audiences records** (Ran: no delete command found). They are deleted in Clay's web app.
- **Audiences record values cannot be typed in or cleared by hand in the web app** (Tanay, 10 Dec 2026). Values change only through workflows, imports or the CLI (`clay audiences records write`). Never offer a web-app record edit as a step or a test; to make a record join or leave a segment, change it from the CLI or a workflow.
- **Ran (10 Dec 2026): importing a CSV from the CLI works, with no web app.** Two ways:
  - The kit's way: an import workflow. `clay workflows triggers create <wf> --input '{"triggerType":"csv_upload"}'`, then `clay workflows triggers csv upload <triggerId> --file <csv>` (each header becomes an input; headers with spaces are read as `$["Company domain"]`), then Write to Audiences steps, then `clay workflows triggers csv run <triggerId>` (one run per row; `--limit n` takes the top n rows). A CSV trigger is live as soon as it exists (no publish), always runs the current draft, and is not idempotent: every `csv run` starts all rows again. 5 rows ran in under a minute, 0 data credits, 0 actions.
  - Direct: `clay audiences records write --batch` (up to 100 records a call, `writeMode: write_if_empty`). Also 0 credits. Leaves no trace a person can find; one-off fixes only.
- Ran: to link a person to a company inside a workflow, set `associations|accountId` on the people write step to the company write step's `$.result.entityId`. This option does not show in `nodes get`; find it with `clay workflows actions schema b1ab3d5d-b0db-4b30-9251-3f32d8b103c1 upsert-audiences-record --resolve-dynamic --include-options --inputs '{"entityType":"CONTACT"}'`. Field write mode per field: `recordFields|writeMode|<fieldId>` = `write_if_empty`.
- Ran: records are matched, not duplicated. People merged on LinkedIn URL even when the stored URL had a tracking query string (`?lipi=...`); companies merged on domain. `write_if_empty` left every existing value as it was.
- **Ran: where an import shows on a record.** The "Source" in the web app keeps only the first source. The record's Activity does NOT show an import: Activity lists workflow runs started from Audiences (a segment or a manual run on records), not runs that write into Audiences. What does change is the system field `workflows` (shown as "Workflows"): it gains the id of every workflow that wrote the record. A segment filter `workflows` `Contain` `<workflowId>` (CONTACT, `contact_entity_field_values.field.workflows`) selected exactly the 5 imported people.
- Ran: segments created from the CLI (`clay audiences create`) with a rule on a linked company's field (ACCOUNT `domain` inside a people segment) and on `workflows`. A segment is a rule, not a list: the company-domain segment also caught 2 people who were never in the import.
- Docs: the Launch plan imports from Clay's database and CSV only; CRM and warehouse sync starts on Growth. Records are matched across sources on professional profile URL and email.
- Docs: reading data already in Audiences is free.

## Workflows

- Ran: a draft can be run without publishing. `clay workflows versions list` stayed empty afterwards.
- **Ran: a test run costs the same credits as a real run** (0.1 data credit and 1 action per run for a draft with one AI step).
- **Ran: a test run really writes records.**
- **Ran, and it bit us:** a manual trigger came with 3 sample rows Clay generated itself. `clay workflows test-data run --all` ran those too, and the workflow's Audiences write created 3 made-up people. List the rows first; run named rows with `--rows`; never `--all`.
- Help: test-data rows have an `origin`. `ai` means Clay generated the row. Each trigger's dataset holds up to 50 rows. A partial failure still exits 0; check `failedRows`.
- Help: `clay workflows runs test <id> --audience-segment <segmentId> --limit <1-10>` or `--record-ids` runs chosen Audiences records. `--live` runs the published version.
- Ran: in a workflow AI step, `gpt-4o-mini` and `gpt-5.4-nano` were rejected ("This model is deprecated and can no longer be selected"). `clay-auto` was accepted.
- Help: `clay workflows create` takes `--budget-id`. Run `clay budgets list` first; omit the flag only when the list is empty or budgets are not enabled.
- Help: publishing makes the current draft live for its non-paused triggers. Later edits stay in the draft until published again.
- Docs: publishing a workflow can also launch draft email sequences attached to it. Clay's website describes a `--no-launch-sequences` flag; CLI 1.9.0 rejected it. Check `clay workflows publish --help` and check for attached sequences before every publish.
- Docs: segment and webhook triggers need a paid plan. Free and Trial allow 100 runs per workflow.
- Docs: a new workflow has no spend cap by default. Workflow credit limits and shared budgets are Enterprise features set by an admin.
- Docs: writing to Audiences, code steps and rule-based branches cost nothing; enrichments and AI steps do.
- Docs: each run keeps the version it started with. A manual test and a real trigger can map inputs differently, so check one real triggered run.
- Not yet run: publishing, a segment trigger firing by itself, a paid enrichment step (only an AI step was run), a repeat run being skipped by the freshness check.

## Credits

- Ran: per-run cost is `dataCreditsUsed` and `actionCreditsUsed` in `clay workflows runs get <runId>`.
- Ran: per-step cost comes from `clay workflows analysis aggregate` grouped by node. `clay workflows runs steps` shows no credits.
- Ran: the balance before and after matched the per-run figures.
- Help: run analysis must be enabled for the workspace, or the analysis commands return `auth_forbidden`.
- Ran: the CLI does not show the plan name anywhere. Ask the person.
- Docs: an estimate is not a ceiling; branching and fan-out can cost more. Clay's own skill says to ask before spending 10% or more of the balance and to test about 10 records before any run over 100.
- Docs: enabling auto top-up while already below the threshold buys credits immediately. The kit never touches top-ups.

## Tables

- Ran: `clay tables columns get <tableId>` returns every column's full settings: formulas, action key and package, the full AI prompt, model, output schema, connected-account ID and run conditions.
- Help: the tables commands may need the "public observability API", which the help says is available on Enterprise plans. Not tested on other plans.
- Docs: the CLI cannot create or edit tables. Rows are not migrated into workflows.
- Ran: rebuilding a 12-column table (1 AI column) as a workflow draft worked, with these gaps: the old model was rejected; the "Find People" source showed only a name and record count; the AI column's connected account was not set on the new step; formula columns became trigger inputs and only those the prompt used were carried.

## Cannot do (as of the last check)

- Write company context into Clay. `get` is the only Knowledge Hub command.
- Show the plan name.
- Create or change a budget.
- Delete Audiences records.
- Create or edit tables.
- Docs: build custom functions (they are built in Clay's web app and run from the CLI).

## Features with no hands-on notes yet

- **Ran (10 Dec 2026): Claygents are shared, one saved Claygent used by many workflow steps (DRY: don't repeat yourself).** `clay claygents` has only list, get and delete; edit a Claygent through any workflow step that uses it: `clay workflows nodes update <wf> <node> --input '{"agentPrompt": "..."}'`. One edit from workflow 1 made version 2 → 3, and a second workflow attached to the same Claygent (agentVersion "current") showed the new prompt at once. **An edit goes live everywhere, even from a draft, with no publish step** (the web app's Version history showed the old version as Current for a few minutes, then the new one; `clay claygents get` showed the new version at once): test in the Claygent builder first, and tell the person which workflows use it before editing. Create: `nodes update` with agentName + agentPrompt (`nodes insert` with kind agent ignored them); attach an existing one: `nodes insert` with kind agent + claygentId. New agent steps default to web search ON (`agentInternetSearchEnabled`) and Clay auto-picks an AI connection (it chose a teammate's personal OpenAI key): read `authAccountId` and set the company's (`nodes update {"authAccountId": ...}`). The CLI cannot list OpenAI connections by name.

- **Searches (added 10 Dec 2026, from Clay CLI 1.29.0 help; not yet run, being run in dry-run step 11). Skill: `find-records`.**
  - Help: `clay searches query-mode create/run` searches Clay's own database: `select from people|companies where …`. Grammar: `clay searches query-mode reference`.
  - Help: companies by open jobs: `jobs.exists(job_still_open = true and job_title is_similar_to ("GTM Engineer") and job_description contains "Clay")` returns the hiring companies. People scoped to companies with `clay.filter_to_companies(...)`, capped per company with `limit N by clay_company_id`, titles with `job_title is_similar_to (...)`.
  - Help: one-row-per-posting job lists, lookalikes and local businesses are workflow steps, not search entities: "Find active job openings" (Clay 0.5 credits per company; TheirStack, Forager 0.2), "Find company lookalikes" / "Find people lookalikes" (Clay, 1 credit each), "Find businesses (SMB)" (Openmart, 0.5).
  - Help: search result limits by plan: Free 50/request, 50/search, 100 per 30 days; Trial 50/request, 10,000 for the trial; Flex 500/request, 50,000 per 30 days; other paid self-serve 500/request, 1,000,000 per 30 days; Legacy paid 1,000,000 per year; Enterprise 500/request, 10,000,000 per 30 days.
  - Read from Clay (read-only, 10 Dec 2026; creating one from the CLI is being proven in dry-run step 11): a workflow can hold the search itself. As a trigger ("Find leads"): `triggerType` `action_source_scheduled` with `dataSource` `{"kind":"cpj_criteria","entityType":"companies"|"people","dslQuery":"<query>"}`, one run per record found; per Clay's plugin docs it always runs the published version (no draft test). As a step ("Find companies" / "Find people" under People & Companies): nodeType `data_source` with the same `dataSource`; output `$.records` (array, usable as a repeat source; company items: clay_company_id, name, size, type, domain, country, industry, location, description, linkedin_url, annual_revenue). `clay workflows nodes insert` does not list `data_source`; `clay workflows nodes create <wf> --input '{"nodeType":"data_source",...}'` is the expected route.
  - Web app (Tanay's screenshot, 10 Dec 2026): "Find leads → Search directly" offers People, Companies, Jobs, Local businesses, Company lookalikes.
  - Unverified: what a search costs in credits (Clay's global-agent doc: 4 to 12 credits to build and run one); whether a CLI-drafted search can be opened and edited in the web app ("Edit search" / view).

Claygents, Classify, Functions, Signals, webhooks, sequences and campaigns, searches, ad syncs, Clay MCP, Clay's global agent. For these, rely on `clay <command> --help` and Clay's plugin skills, go extra small on the first test, and write what you learn here.
