# Clay notes

- **Last checked: 2026-12-10**
- CLI version when checked: 1.29.0 (Clay plugin 2.44.0). A few lines were first run on 1.9.0 earlier the same day; where 1.29.0 differed, the line says so.
- "Ran" lines were run on 10 December 2026 in one workspace on the Enterprise plan, in a full practice run of the kit. Lines and sections dated 11 December 2026 were run that day in the same workspace on the same CLI version. Other plans may behave differently.
- Each line is marked **Ran**, **Help** (the CLI's help text, not run), **Docs** (Clay's documentation, not run) or **Seen** (seen in Clay's web app by the person, not by the agent).

## How the CLI behaves

- Help: every command prints JSON on success. Errors are `{ "error": { "code", "message" } }` with a non-zero exit code.
- Help: exit codes. 1 general (includes `quota_exceeded`, `plan_upgrade_required`, `upgrade_required` meaning the CLI is too old). 2 `validation_error`. 3 auth problems. 4 `rate_limited`. 5 network. 6 `not_found`.
- Help: `plan_upgrade_required` means the workspace plan lacks the feature. Do not retry; an admin must upgrade. Not triggered hands-on.
- Docs: some commands that delete, send or run at scale return `approval_required`; a person approves them.
- Docs: Viewer and Sales Rep roles cannot sign in to the CLI ("Editor access required").
- Ran: the Clay plugin installs from the shell (`claude plugin marketplace add clay-run/agent-plugins`, `claude plugin install clay@clay-plugins`), and its install script puts `clay` in `~/.local/bin`. A sign-in from an earlier install was still stored, so `clay whoami` worked with no new `clay login`.
- Ran: entity types are plural: `people`, `companies`, `deals`. `person` gives `validation_error`.

## Commands

Top-level commands seen in `clay --help`: whoami, approvals, budgets, campaigns, claygents, credits, knowledge-hub, login, logout, onboard, routines, schedules, searches, signals, audiences, ad-syncs, functions, tables, folders, workbooks, workspaces, workflows, webhooks, users, api-keys, app-accounts, feedback, support, update.

### Commands the kit uses

| For | Command | Status |
|---|---|---|
| Who and where | `clay whoami`, `clay workspaces list/current/switch` | Ran |
| Update | `clay update --check`, `clay update` | Ran |
| Balance | `clay credits balance` → `balance`, `actionExecutionBalance` | Ran |
| Budgets | `clay budgets list` (list only) | Ran: returned an empty list |
| Company context | `clay knowledge-hub business-context get`; also `propose` and `suggestions list/get/accept/reject` | Ran `get`: `not_found`, "Knowledge Hub is not available in this workspace". Others Help |
| Fields | `clay audiences fields list/create/update/delete/segments/list-values --entity-type people\|companies` | Ran: list, create, update `--description`, delete, segments. `list-values` Help |
| Segments | `clay audiences create/list/get/update/archive` with a `--filter` | Ran |
| Records | `clay audiences records get/search-ids/search-count/write` | Ran |
| Record history | `clay audiences activities list --entity-type people --entity-ids …` | Ran |
| Workflows | `clay workflows create/get/update/publish/delete`, `graph get/validate`, `nodes`, `triggers`, `groups`, `diagram`, `snapshots`, `versions list`, `estimate-credits`, `code test` | Ran, including publish |
| Test data | `clay workflows test-data list/seed/add/run/delete` | Ran: run |
| Runs | `clay workflows runs test/get/list/steps` | Ran |
| Cost by step | `clay workflows analysis aggregate --workflow <id> --input '{"groupBy":["node"]}'` | Ran |
| Tables | `clay tables list`, `clay tables columns get <tableId>`, `clay tables rows list <tableId>` | Ran (Enterprise) |
| Searches | `clay searches query-mode reference/create/run` | Ran |
| Signals | `clay signals create/list/get/update/pause/resume/delete`, `clay audiences signals list/summary` | Ran |
| Claygents | `clay claygents list/get/delete` | Ran: list, get |

## Audiences

### Fields

- Ran: custom fields can be created on people and on companies. 0 credits.
- Help: field data types are text, number, email, url, date, boolean. A name already in use gets a suffix such as "(2)", so read the returned name. A workspace has a limit on fields per data type.
- Ran: `fields create` has no description flag; `fields update <fieldId> --entity-type <people|companies> --description "..."` sets one. `fields list` returns id, name, description, dataType, createdAt, updatedAt, isDefaultField, isSystemField, but not who created a field or which workflow writes it. `fields segments <fieldId>` lists the segments that filter on a field.
- **Ran: `fields delete` is a soft delete that also rewrites every saved segment filtering on the field, with those clauses removed.** A freshness segment would be left with no rule and match everyone, still under its old name. Check `fields segments` first and fix or archive those segments. It returned `{"ok": true}` with no approval step, and refuses default and system fields.
- Ran: a deleted field's values stay on the records (still returned by `records get`), and its name is free to use again at once.
- Help: `fields update --hidden true|false` and `--order` hide or reorder a field in "Audiences views" (not run; appears to be workspace-wide). A segment holds only a name, a description and a filter; the CLI has no per-segment column settings.
- Ran: Clay's default people fields include Name, First name and Last name separately. A profile lookup's full `name` is unreliable (repeated or middle names, trailing spaces) and its last name can be an initial ("M."). Build Name from first + last, and keep the stored surname when the new one is an initial.

### Segments

- Ran: a segment with "date stamp is empty OR not within the last 30 days" works for both halves (a stamp dated 1 Oct matched, a stamp dated today did not). A date in the FUTURE counts as "not within the last 30 days", so a wrongly future-dated stamp keeps the record in the segment: take the time from the machine (`date -u`).
- Ran: a segment filter on a custom field needs the full data path: `["contact_entity_field_values","field","<fieldId>"]` for people, `["account_entity_field_values","field","<fieldId>"]` for companies. A bare `["<fieldId>"]` is rejected with "No supported audience segment field matches this key and data path."
- Help: date filter operators are `WithinLast`, `NotWithinLast`, `WithinNext`, `NotWithinNext` (with a number and `timeUnit` of day, week or month), `Before`, `After`, `Empty`, `NotEmpty`. They work only on date fields. The filter format is in `clay audiences create --help`.
- Ran: `clay audiences records search-count` counts a segment or an ad-hoc `--filter` without paging through it. For a saved segment: `clay audiences records search-count --audience-id <audseg_...> --entity-type <people|companies>` (Ran 11 Dec 2026). `clay audiences get` returns no count, and there is no `--segment-id` option. Count before saving a segment, and read the count back after.
- Ran: segments can filter on a linked company's field inside a people segment (company domain), on the `workflows` system field, and on signal events (see Signals). A segment is a rule, not a list: a company-domain segment also caught 2 people who were never imported.
- **Seen: a filter added in the web app is not saved until "Save filters" is clicked** (a blue dot marks unsaved changes). The CLI, workflows and exports use the saved rule. If the person's screen and your read-back disagree, this is the first thing to check.
- Seen: a segment's "View history" in the web app is a change log of the segment's rule (created, renamed, filters changed, by whom, with a "Use these filters" button to go back). It does not show which records came or went.
- Seen: a segment's menu in the web app has "Archive records in segment" and "Delete records in segment". These act on the RECORDS the rule matches, not on the segment. It is the only bulk delete. Not run; whether archive can be undone is unknown.
- Ran: deleting a segment removes no records.
- Not run (written 12 Dec 2026): the "Unattributed people" and "Unattributed companies" catch-all segments of rule 9. Docs (Clay's plugin, `audiences/filters.md`, read 12 Dec 2026): a filter cannot refer to another segment, and `--audience-id` cannot be combined with `--filter`; a group joins its items with And or Or, so "in any of these segments" is one count of the segments' rules joined with Or; an ad-hoc search accepts more filter shapes than a saved segment does. Unknown until tried: which "is not" operators the segment editor saves, and whether "is not X" matches a record where the field is blank. Read `clay audiences create --help`, try it on a few records, and replace this line with what happened.

### Records

- **The CLI cannot delete Audiences records** (Ran: no delete command on 1.29.0; `search-ids` has an `--archived` flag). In the web app they are deleted one at a time from the record, or in bulk through a segment's menu (above).
- **Seen: record values cannot be typed in or cleared by hand in the web app.** Values change only through workflows, imports or the CLI. Never offer a web-app record edit as a step or a test.
- Ran: `clay audiences records write --batch` writes up to 100 records a call (`writeMode: write_if_empty` per field, `accountId` to link a person to a company). 0 credits. It returns `queued`; records showed about 8 seconds later. It leaves no trace a person can find: one-off fixes only.
- Ran: records are matched, not duplicated. People merged on LinkedIn URL even when the stored URL carried a tracking query string; companies merged on domain. `write_if_empty` left every existing value as it was.
- Ran: Clay stores LinkedIn URLs without "www." even when written with it. **Ran: a LinkedIn URL is not a fully stable match key.** Clay stored one person's URL with a different slug than the search returned, and the next run created a duplicate. Open problem; compare counts after every import.
- **Ran: where an import shows on a record.** "Source" in the web app keeps only the first source. The record's Activity does NOT show an import: Activity lists workflow runs started from Audiences (a segment or a manual run on records), not runs that write into Audiences. What does change is the system field `workflows`: it gains the id of every workflow that wrote the record. A segment filter `workflows` `Contain` `<workflowId>` (CONTACT, data path `contact_entity_field_values.field.workflows`) selected exactly the imported people. This is why every import is a named workflow.
- Ran: `clay audiences activities list` reads a record's Activity: run status, workflow, the failing step.
- Ran: system fields `origin_source_id`, `origin_source_type` and `workflows` hold the id of the workflow or table that created or wrote a record. Do not write to system fields.
- Ran: companies made from personal email domains (google.com, yahoo.com, a mistyped domain) were sitting in the workspace from older imports, and seven records shared one company's domain. Look for junk and duplicate companies before pointing a paid workflow or a signal at "all companies".
- Docs: the Launch plan imports from Clay's database and CSV only; CRM and warehouse sync starts on Growth. Reading data already in Audiences is free.

### Imports

- **Ran: importing a CSV from the CLI works, with no web app.** `clay workflows triggers create <wf> --input '{"triggerType":"csv_upload"}'`, then `clay workflows triggers csv upload <triggerId> --file <csv>` (each header becomes an input; headers with spaces are read as `$["Company domain"]`), then Write to Audiences steps, then `clay workflows triggers csv run <triggerId>` (one run per row; `--limit n` takes the top n rows). A CSV trigger is live as soon as it exists (no publish), always runs the current draft, and is not idempotent: every `csv run` starts all rows again. 5 rows ran in under a minute, 0 data credits, 0 actions.
- Ran: to link a person to a company inside a workflow, set `associations|accountId` on the people write step to the company write step's `$.result.entityId`. This option does not show in `nodes get`; find it with `clay workflows actions schema b1ab3d5d-b0db-4b30-9251-3f32d8b103c1 upsert-audiences-record --resolve-dynamic --include-options --inputs '{"entityType":"CONTACT"}'`. Field write mode per field: `recordFields|writeMode|<fieldId>` = `write_if_empty`.
- Ran: a Write to Audiences step reports a field under "upsertedFields" even when `write_if_empty` kept the old value. Read the record, not the step's list.
- Ran: Audiences write inputs are declared as text, so writing a number gives a harmless `inputref_type_mismatch` warning.
- **Ran: new records arrive with every date stamp empty, so they join every "stamp is empty or old" segment at once, and a live workflow on that segment pays for each one.** Pause those triggers before an import: `clay workflows triggers update <triggerId> --input '{"status":"paused"}'`.

## Workflows

### Building

- Ran: every step takes a `description`; stage groups are made with `clay workflows groups create <wf> --node-ids <ids> --name "…"` and `groups add-nodes`. Triggers cannot be grouped. Groups are labels only.
- Ran (11 Dec 2026): `clay workflows nodes insert` with a utility or action step creates a **blank** step: the name, description, code, schemas and mappings you pass are ignored. Set them afterwards with `nodes update`, and read the step back. (A Classify step is the exception: see Classify.)
- Ran: a free code step can read a date stamp from the trigger and compare it with today (tested with `clay workflows code test`). This is the in-workflow freshness check.
- Ran: a code step's output schema rejects nullable types (`["string","null"]`). Leave optional keys out of the returned value and out of "required".
- **Ran: read output paths from a real run.** A waterfall's value is at `$.result.output`, though its schema lists `output` at the top level. A wrong path wrote nothing and the stamp was still set.
- Ran: `clay workflows nodes update` with `outgoingEdges` on a trigger was silently ignored; setting `incomingEdges` on the next step worked.
- Ran: `lookup-in-audiences` reads a record by `__entity_id__` with chosen fields. A Repeat (list mode) over a list output works on code and Write to Audiences steps (`$.results`); a list-mode step cannot be tested alone with `--inputs`, use `--source-run`.
- Ran: in a workflow AI step, retired models were rejected ("This model is deprecated and can no longer be selected"); `clay-auto` and a current named model were accepted.
- **Ran: Clay attaches an AI connection by itself when an AI step is created** (it chose a teammate's personal OpenAI key). Read `authAccountId` with `nodes get` and set the right one with `nodes update`. `clay app-accounts list` could not list AI connections by name. An AI step on a connected key cost 0 Clay data credits.
- Ran: a new agent step has web search ON (`agentInternetSearchEnabled: true`).
- Ran: an email waterfall (7 providers, cheapest first, plus a validity check): providers that found nothing cost 0 data credits; a catch-all domain's guessed address was rejected by validation and the next provider's answer accepted. 0.7 to 1.2 data credits per valid email; the per-provider split is not in the run output.
- Ran: a paid refresh that overwrites can change how a value is written ("United States" → "US", "New York, New York" → "New York, NY"). A segment filtering on the old form would silently drop refreshed records. Hence one format per decision field (rule 8).

### Testing and running

- Ran: a draft can be run without publishing.
- **Ran: a test run costs the same credits as a real run, and really writes records.**
- **Ran, and it bit us:** a manual trigger came with 3 sample rows Clay generated itself. `clay workflows test-data run --all` ran those too and created 3 made-up people. List the rows first; run named rows with `--rows`; never `--all`.
- Help: test-data rows have an `origin`; `ai` means Clay generated the row. Each trigger's dataset holds up to 50 rows. A partial failure still exits 0; check `failedRows`.
- Ran: `clay workflows runs test <id> --audience-segment <segmentId> --record-ids <ids>` (or `--limit <1-10>`) runs chosen Audiences records. `--live` runs the published version. `runs test --trigger <id>` returns only `{ok:true}`; the runs show in `runs list` a couple of seconds later. `runs test --inputs '<payload>'` runs a draft on a payload you supply.
- **Ran: the web app's "Run test" button on a segment-triggered draft ran every record in the segment at once** (10 people, real credits, real writes, two companies created), with no row picker. A second press ran the same 10 again even though the segment was then empty.
- **Ran: a repeat lookup on the same record was served from a cache at 0 data credits** (twice, within minutes). The first lookup is charged, and so is any step with a new input (wiping one email cost 1.2 on the next test). "Tests are free" is true only for re-runs. Estimate full price.
- Ran: `clay workflows estimate-credits --node` priced one step at 12.5 ("isEstimate": false) when the price list said 2.5 and the real run cost 4.5.
- Ran: the CLI does not say who or what started a run.

### Publishing and triggers

- Ran: `clay workflows publish <wf> --name "v1 - …" --notes "…" --no-launch-sequences` returned published version 1. Drafts have no version numbers; every edit saves a snapshot; versions exist only on publish. The help says publish by default launches the workflow's draft sequences and can return `approval_required`.
- **Ran: publishing does not run records already in the segment.** A company that was a member at publish never ran. Docs: when publishing in the web app, "Run workflow after publishing" runs the segment's current members, with a record count and a credit estimate shown first. It is opt-in. The CLI has no such option. From the CLI, run current members on purpose with `runs test … --live`.
- **Ran: a record that joins a live trigger's segment runs late.** Docs say "typically within 15 minutes". Seen: about 22 minutes after a segment rule change, about 51 minutes after a record was changed from the CLI.
- Ran: changing a segment's rule starts the trigger for every record that newly matches.
- Ran: a trigger's segment cannot be changed ("create a new trigger instead"). To start small, narrow the segment's rule and keep a backup of the full one.
- Docs: no cooldown, "once per record" or re-entry setting exists for segment triggers (`skipWhileRunsActive` and batch processing are for scheduled triggers). Assume every rejoin runs again. The date stamp, checked inside the workflow, is the only guard.
- Docs: a segment trigger can optionally also run each time a record already in the segment changes. Do not use it on a workflow that writes to its own segment's records.
- Ran: triggers are paused with `clay workflows triggers update <triggerId> --input '{"status":"paused"}'`; `clay workflows triggers list --scope live` lists the automatic ones.
- Ran: `clay workflows delete <workflowId>` exists.
- Docs: segment and webhook triggers need a paid plan. Free and Trial allow 100 runs per workflow.
- Docs: each run keeps the version it started with. A manual test and a real trigger can map inputs differently, so check one real triggered run.
- Ran: a webhook trigger on a draft showed no address; it appears to come with publish (not confirmed).

### History

- Ran: `clay workflows snapshots list/get`. A snapshot is taken before each edit, so the newest edit is never in the list; read the current draft with `graph get` / `nodes get` (a different JSON shape; there is no built-in diff).
- **Ran: snapshots do not hold code-step code, waterfall settings or group membership.** Keep a copy of every code step in the spec. Whether a restore resets code is unverified.

## Credits

- Ran: per-run cost is `dataCreditsUsed` and `actionCreditsUsed` in `clay workflows runs get <runId>`; per-step cost comes from `clay workflows analysis aggregate` grouped by node (`runs steps` shows no credits). The balance before and after matched the per-run figures.
- Help: run analysis must be enabled for the workspace, or the analysis commands return `auth_forbidden`. It covers workflows only: tables, signals and other people's work do not show.
- Ran: in a shared workspace the balance moved by 80 credits that no kit run explained; another user had spent it. The web app's Usage page shows all spend.
- Ran: a table built in the web app ran its paid columns by itself as they were added: about 5 credits a row, 35 for 7 rows.
- Ran: prices seen (Enterprise, 10 Dec 2026): person profile lookup 0.5 + 1 action; company firmographics 0.5 + 1 action; valid email by waterfall 0.7 to 1.2; a person's last 5 posts 4.5; job posting signal 0.2 + 1 action per company per check; search and Write to Audiences 0.
- Ran: the CLI does not show the plan name anywhere. Ask the person.
- Seen: the budget form in the web app: a budget caps data credits only ("Actions are not capped by budgets"), does not reset automatically, and is shared with chosen people. Budgets and workflow or workbook usage limits are Enterprise features. `clay workflows create` takes `--budget-id`.
- Docs: an estimate is not a ceiling; branching and fan-out can cost more. Clay's own skill says to ask before spending 10% or more of the balance and to test about 10 records before any run over 100.
- Docs: enabling auto top-up while already below the threshold buys credits immediately. The kit never touches top-ups.

## Tables

- Ran: `clay tables columns get <tableId>` returns every column's full settings: formulas, action key and package, the full AI prompt, model, output schema, connected-account ID and run conditions.
- Ran (Enterprise): `clay tables rows list <tableId>` returns every row with each cell's value and status. Read-only.
- Ran (11 Dec 2026): `clay tables list` is not sorted by date. To find a table the person just made, ask for its name or its link.
- Ran (11 Dec 2026): a Clay table can call a published workflow function. 20 rows made 20 function runs, about 1 second each. The table does not show what the calls cost; read the function's runs (see Functions).
- Help: the tables commands may need the "public observability API", which the help says is available on Enterprise plans. Not tested on other plans.
- Docs: the CLI cannot create or edit tables. Rows are not migrated into workflows.
- Ran: two rebuilds as workflow drafts. A 12-column table (1 AI column): the old model was rejected; the "Find People" source showed only a name and record count; formula columns became trigger inputs. A 14-column webhook table: the model carried; the webhook start carried; the Use AI column became an agent step with web search on; Clay attached the wrong AI connection; four formula columns became one free clean-up step; the same person got the same answer in table and workflow.

## Claygents

- **Ran: Claygents are shared: one saved Claygent used by many workflow steps (DRY: don't repeat yourself).** `clay claygents` has only list, get and delete. Edit one through any workflow step that uses it: `clay workflows nodes update <wf> <node> --input '{"agentPrompt": "..."}'`. One edit made version 2 → 3, and a second workflow on the same Claygent (agentVersion "current") showed the new prompt at once.
- **Ran: an edit goes live everywhere, even from a draft, with no publish.** The web app's version history showed the old version as Current for a few minutes, then the new one. `clay claygents get` showed the new version at once, so do not use it to tell what is live in the web app's sense. Only draft workflows were using the Claygent when this ran; a published workflow following Current was not tested. Test in the Claygent builder first, and tell the person which workflows use it before editing.
- Ran: create with `nodes update` giving agentName + agentPrompt (`nodes insert` with kind agent ignored them); attach an existing one with `nodes insert` kind agent + `claygentId`.

## Searches

- Ran: `clay searches query-mode create/run` searches Clay's own database: `select from people|companies where …`. Grammar: `clay searches query-mode reference`. `create` validates a query for free. 0 data credits, 0 actions; it counts against a separate search-result limit.
- Ran: a name alone finds the wrong person. Name plus `experiences.any(company_name contains "…")` found the right ones. Clay shortens some surnames ("Ria O.").
- **Ran: a workflow can hold the search.** As a trigger: `clay workflows triggers create <wf> --input '{"triggerType":"action_source_scheduled","dataSource":{"kind":"cpj_criteria","entityType":"companies"|"people","dslQuery":"<query>"}}'`. One run per record; always runs the PUBLISHED version. People results carry clay_profile_id, name, url, latest_experience_title and company, clay_company_id, location, and `matched_experience.company.domain` / `linkedin_url` (not listed in the trigger's output schema). As a step: `nodes create` with `nodeType` `data_source` and the same `dataSource`; its query can take `"{{value}}"` from an earlier step; output `$.records`; 1 action per run.
- **Seen + Ran: a CLI-built search trigger opens in the web app as ordinary filter chips** with a live preview and count ("5 of 5 (~10.2K found)"), result limits and "Run type: Manual / Scheduled". A filter the person adds there is returned by `clay workflows triggers get` at once, rewritten in the web app's own style.
- **Ran: the result limit is per run, of NEW records.** Limit 5: run 1 brought 5, run 2 brought 5 different ones. `--replay` re-runs old ones (Help).
- **Ran: Clay adds "search writeback defaults" to Write to Audiences steps after a search trigger**, with `always_write`: location_city on all, and on the person's company step the PERSON's city and country, which overwrote the company's. They appeared after the first run, not in the read-back after building. Editing them out held (defaults are added only on first configuration, per Clay's doc).
- Ran: a person's search result can have `clay_company_id` = `\N`; the company write then fails ("Clay Company ID must be a positive whole number").
- Ran: search data quality: a company's size bucket and estimated employee count can disagree; industries can be wrong. Seniority value is "Intern / In Training".
- Ran: 8 companies that a search "added" already existed as records from older workflows but were not counted before; they were matched.
- Help: companies by open jobs: `jobs.exists(job_still_open = true and job_title is_similar_to ("GTM Engineer") and job_description contains "Clay")` returns the hiring companies. People scoped to companies with `clay.filter_to_companies(...)`, capped with `limit N by clay_company_id`.
- Help: one-row-per-posting job lists, lookalikes and local businesses are workflow steps, not search entities: "Find active job openings" (Clay 0.5 credits per company; TheirStack, Forager 0.2), "Find company lookalikes" / "Find people lookalikes" (Clay, 1 credit each), "Find businesses (SMB)" (Openmart, 0.5).
- Help: search result limits by plan: Free 50/request, 50/search, 100 per 30 days; Trial 50/request, 10,000 for the trial; Flex 500/request, 50,000 per 30 days; other paid self-serve 500/request, 1,000,000 per 30 days; Legacy paid 1,000,000 per year; Enterprise 500/request, 10,000,000 per 30 days.
- The CLI has no saved-search commands. Seen: a search can be saved by hand in the web app, as a new search not attached to the workflow.

## Signals

All Ran on a job posting signal (`JobPost`) unless marked.

- `clay signals create` makes the signal Paused unless `--activate` is given. With `--activate` it ran 2 seconds after creation. After `clay signals resume` on a paused signal, nothing ran until the person clicked "Save and run" in the web app (the web app calls Active "Monitoring"). Read `lastRunAt` after resuming.
- Filters: `job_title_keywords`, `job_title_exclude_keywords`, `job_description_keywords`, `locations`, `locations_exclude`, `seniority`, `employment_type`, `max_num_days_since_posted`, `limit_per_company`, `has_recruiter` (stored as false by default; meaning unclear).
- **Cost: 0.2 data credits + 1 action per company checked, per run, whether or not anything is found.** Companies with no domain are skipped. 28 companies = 5.6 credits a run. The CLI has no cost command; the signal's page in the web app shows a Cost row (actions and credits a month).
- **`creditLimit` can be set at create time only**: `clay signals update` for a job posting signal accepts only `filters` and `segmentIds`. Help: the cap is enforced only where audience credit limits are enabled.
- Events show a few minutes after `lastRunAt`. An empty list right after a run does not mean nothing was found. `clay audiences signals list --segment-id … --since … --signal-types JobPost` (the `--signal-types` and `--since` flags are needed).
- One event per posting: title, normalised title, location, posted date, link, employment type, seniority, salary fields, recruiter, the company's id and domain. The same job in three cities is three events.
- **Events are stored on the company record as signal events, not in a field.** `records get` shows no signal fields, and `signal_summary` stayed empty.
- A segment can filter on events: a `signal_events` clause with `signal_JobPost_aggregate_occurrences WithinLast 30 day` and `signal_id = sig_…`. It is rolling: companies enter when the signal fires and leave after the window.
- **Seen: to SEE the postings, use the segment's Columns menu in the web app** ("Job posting (30d)": count, job title, link, location, employment type). No workflow or field is needed. The CLI cannot see these columns.
- **Seen: those columns are per signal TYPE, not per signal.** Two job posting signals on the same companies mix their events, and the columns show the newest. Deleting a signal keeps its events; the CLI cannot delete events. One signal of each type per set of companies; test on a throwaway segment.
- Match quality: one company record received another company's postings (Clay's link for it pointed at the wrong company). Two records for the same company were each checked and charged. Read a few events, and dedupe the segment, before trusting a signal.
- A workflow can start from a signal (`audience_signal` trigger): it receives the company record (`$.fields`) and the event (`$.signal`, with `data.jobPostData`). It cannot be started with `runs test --trigger`; feed a real event with `runs test --inputs`.
- The kit's date stamps do not fit a signal; its run history is the stamp.

## Company context

- Ran: `clay knowledge-hub business-context get` returned "Knowledge Hub is not available in this workspace", while the web app had a filled-in context page at Settings → AI context. Whether they are the same feature is not known. The kit's own `context/company.md` is what the agent reads.
- Help: `clay knowledge-hub business-context propose` opens a suggestion for an admin to review. Not run.

## Functions (11 December 2026, CLI 1.29.0)

- Docs: two kinds. A **table function** is built from table columns and runs in a hidden mini-table. A **workflow function** is a published workflow other workflows call with a Function step; "an ordinary workflow can't be called this way". Workflow functions were a beta (Clay changelog, week of 23 Nov 2026); on in the practice workspace.
- Ran: `clay functions list` lists table functions (`kind: table_function`); an unpublished workflow function does not appear in it or in `clay workflows actions search`.
- Ran: a workflow calls a table function with `clay workflows nodes insert <wf> --input '{"target":{"type":"after-node","nodeId":"<id>"},"step":{"kind":"function","functionId":"t_...","name":"..."}}'`.
- Ran: a workflow function is a workflow with a **manual trigger** (its `inputSchema` is the function's inputs, set with `clay workflows triggers update <triggerId> --input '{"inputSchema":...}'`) and declared outputs (`clay workflows set-outputs` / `get-outputs` / `upsert-outputs`, which refuse an ordinary workflow). `clay workflows get` shows `type: null`, like any workflow.
- Seen: create the empty shell in the web app with Functions → New → Create from scratch → Workflow function (not under Workflows).
- **Ran: `clay workflows groups publish-as-function <wf> <groupId> [--name --description]`** copies a group of steps into a new **published** function and replaces the group with one call step. Clay works out the inputs (what the group read from outside) and the outputs (what later steps read from inside) and repoints the later steps. No approval prompt; same answers before and after. It leaves the call step's and the function start step's descriptions blank: add them. The group must be one connected component with no validation errors. `clay workflows create` has no function type, so this is the CLI way to make a function.
- Ran: a published workflow function appears in `clay functions list` (`kind: workflow_function`) and in `clay workflows actions search` (`subworkflow:wf_...`); an unpublished one does not.
- Ran: every step inside a workflow function can be built from the CLI, including a **merge** step (`nodeType: merge`, `mergeInputMappingConfig` with `coalesce` candidates) that joins two branches into one set of outputs.
- Ran: calling it is a `subworkflow_call` step: `clay workflows nodes create <wf> --input '{"nodeType":"subworkflow_call","subworkflowId":"wf_...","inputMappingConfig":{...},"inputSchema":{...},"incomingEdges":[...]}'`. `nodes insert` refuses this type. The call step picks up the function's outputs by itself; the caller reads them at `$.result.<output>`.
- Ran: **a function must be published before anything can call it** ("has no published version. Publish it before calling it from a Workflow step"). Publishing a function starts nothing; it runs only when called.
- Ran: each call creates the function's **own run** (run id `wfr_` + 32 hex characters) with every step visible; the caller's run shows one step with the answer. No link between the two runs in the CLI. Credits show on both runs and are charged once.
- Ran: **Repeat on a function call** (once per item): create the call with `"listMode": true`, `"listEntriesRef": {"sourceNodeId": "<list step>", "path": "$.<list>"}` and each input mapped as `{"type": "item", "path": "$.<field>"}`. Each item gets its own function run. The caller's step shows only counts; read each item's answer with `clay workflows runs entries <wf> <runId> --node-id <callNode>`.
- Ran: `groups publish-as-function` needs at least two steps in the group.
- Ran: `clay workflows runs get <functionWorkflowId> <runId>` gives each function run's `dataCreditsUsed` and `actionCreditsUsed`; `runs list` does not carry cost. When a table or another workflow calls a function, this and the balance are the only places the cost shows.
- Ran: a native waterfall inside a workflow is itself a `subworkflow_call`.
- Ran: `lookup-in-audiences` with `fields|linkedin_url` and `fields|fieldsToFilterBy: ["linkedin_url"]` matches on Clay's normalized LinkedIn URL (a stored trailing slash or tracking query still matches). Output: `$.result.records[0].fields` (display names, such as "Email enriched") and `related_ids.account_ids`.
- Ran: "LinkedIn URL in → validated work email + status out" as a workflow function: 0 credits when the 30-day "Email enriched" stamp is fresh, 0.7 credits + 4 actions on a found email, 0 on the repeat.
- Docs: a custom function needs API access (CLI/API), MCP access and Claygent access switched on separately in its Details. A table function that is not switched on answers `not_found` to `clay routines get function:t_...`.

## Classify (11 December 2026, CLI 1.29.0)

Classify puts a record in exactly one of the categories you define. It reads what it is given; it does not research. Clay calls it an alpha: results "may not always be accurate" (Docs).

- Ran: built from the CLI with `clay workflows nodes insert`, a Use AI action with useCase "decision". Help: 2 to 255 categories and a minimum probability. Here `nodes insert` did save the settings, into the step's `tools[0].inputMappingConfig` (read back with `nodes get`). `nodes update` with inputMappingConfig is refused ("configure Clay actions through tools").
- Ran: the step reads `{{classify_input}}`, its parent's full output. Published as a workflow function, Clay made that one text input, so the caller sends one text (for example "Name. Description").
- **Ran: the full output** is `$.result.category`, `categoryId`, `confidence` (0 to 1), `probability` (of the chosen category), `probabilities` (every category), `usedUncertain` (true when no category reaches the minimum probability) and `refused`. The help names only `categoryId` and `usedUncertain`. There is **no justification text**: for an answer with a reason, use a Claygent.
- Docs: a result below the minimum still carries the top category's ID. Check `usedUncertain` and `refused` before acting on the category. Category IDs cannot be changed after saving.
- Ran: 20 made-up companies (`samples/classify-companies.csv`), three categories, minimum 0.7: 17 right, 0 wrong, 3 flagged uncertain. A keyword filter on the same list wrongly removed 8 good companies.
- Ran: the same 20 rows run three times gave the same label and the same probability every time (60 of 60). The run record does not say whether Clay re-scored or reused the answer.
- Ran: the input's format moves the probability (the same company: 0.91 sent as JSON, 0.78 as "Name. Description"). Pick one format and keep it.
- Ran: about 1 second a run, 0 data credits and 0 actions on 61 runs.
- **Classify is free only for now.** Clay's announcement (community, 30 Nov 2026): "Free during alpha through Jan 31, with usage limits per workspace" (no year given, so most likely 31 January 2027; the limit is not stated). Each run "uses 0 data credits and 0 action credits". Docs (plans and billing): "free for a limited time during alpha". No price for afterwards is published. Tell the person it is free *today*, and check the price before any large run after January.
- Do not name a model to the person. The step's stored inputs show a model name carried over from the Use AI action; Clay's help says Clay picks the model for Classify, and Clay's pages name none.
- Docs: a table column can use Classify directly (Add column → Use AI → Classify). Not run.
- How to use it: as a gate or a router, not a score. Free rules first (exact matches, keywords, size, country), Classify for what rules get wrong, and the uncertain ones to a person.
- Not run: writing a Classify result to an Audiences field.

## Clay MCP and Clay's own agents (11 December 2026)

Other ways into the same workspace. **None of them follow this kit's rules**: no check of Audiences before spending, no five questions, no ledger.

- Seen: **Clay MCP** puts Clay inside a chat app. In ChatGPT two apps show: "Clay" by Clay Labs Inc. (the one to connect; Clay Labs Inc. is Clay's company name) and "Clay for reps" (for salespeople; not covered by this kit). Docs: connect the one named Clay.
- Seen: the chat app reported about 230 Clay tools in the same groups as the CLI, so it can build and spend, not only read. Clay publishes no tool list.
- Ran: the same segment count from the chat app and from the CLI matched. The read cost 0 credits and 0 actions.
- Seen: asked for a company lookup, the chat app did **not** look in Audiences first (the company had been enriched the day before). It gave a price only because the prompt asked for one, and one extra word in the prompt ("funding") added a 6.4-credit step to its plan. Estimate 6.9 credits; charged 0.5 + 1 action. The lookup that found nothing cost nothing.
- Seen: the chat app could not see the real cost ("Clay did not return the actual billed cost"). The balance can. Settings → Usage → MCP shows chat-app spend, rounded (0.5 showed as 1); free reads leave no line there.
- Seen: a lookup through the chat app returned data to the chat and wrote nothing to Audiences.
- Seen: **Sculptor** and the **global agent** are different products. Sculptor (Beta) is Clay's older helper for tables. It built a free search and preview from one sentence, showed no approval card, said it could not estimate credits, ignored the company's exclusions, and offered to build a table.
- Docs (not run): the global agent is opened from "Agent" in the left menu → "New task". It may not be switched on in a workspace: if the panel says "Sculptor", it is not the global agent. In "Ask for approval" mode it asks before running or publishing a workflow and before creating or changing a signal, but **not** before searches or creating segments and fields. Its own work spends data credits (Clay's rough figure: 4 to 12 for a search). It cannot create or edit tables. Its spend shows under Usage → Agent.
- If the person used any of these: run `clay credits balance`, compare with the ledger, list what is new (segments, fields, workflows), and log it.

## Cannot do (as of the last check)

- Show the plan name.
- Create or change a budget.
- Delete or archive Audiences records, or delete signal events.
- Edit a Claygent directly (only through a workflow step that uses it), or list AI connections by name.
- Create, save or attach a saved search.
- Set a signal's credit cap after it is created, or show a signal's cost.
- Change a trigger's segment.
- Create or edit tables.
- Say who started a run.
- File a workflow in a folder: `clay folders move` takes only tables, workbooks and folders, and `workflows get` shows no folder (Ran 11 Dec 2026).
- Create an empty workflow function or a table function (web app). A workflow function with steps: `groups publish-as-function` (Functions).

## Features with no hands-on notes yet

Webhooks into a published workflow, sequences and campaigns, ad syncs, CRM sync, Clay's global agent (docs only, see above), lookalike and job-list steps, job-change and news signals. For these, rely on `clay <command> --help` and Clay's plugin skills, go extra small on the first test, and write what you learn here.
