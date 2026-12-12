---
name: setup
description: First-run setup of the Clay Builder Kit. Use when context/company.md says "Setup not finished", when the person says hello for the first time, or when they ask to set up, reconnect or re-check their Clay connection.
---

# Setup

The goal: in a few minutes the person is connected to Clay, you know who they are, you have a map of the fields in their Clay, and nothing has been spent. Go one step at a time. After each step, say in one line what happened, then move on. Do not dump the whole list on them.

Open with a short welcome: what this kit is (their Clay builder), what setup will do (connect, a few questions, a look at their fields, one balance check), and that it spends no credits.

## Step 1. Can you reach Clay?

Run `clay whoami`.

- **It works.** Tell them the workspace name and the account it is signed in as. Ask: "Is this the workspace you want to build in?" If no, run `clay workspaces list`, show the names, and switch with `clay workspaces switch <id>` once they pick. If the one they want is not listed, they need `clay login` again for that workspace.
- **`clay` is not found.** The Clay plugin or its CLI is not installed. Go to step 2.
- **An auth error (exit code 3).** Installed but not signed in. Go to step 2, sign-in part.

## Step 2. Install and sign in (only if step 1 failed)

Explain in two sentences: Clay gives your agent two things, a plugin that teaches it Clay and a program called `clay` that it uses to do the work.

1. Install the plugin yourself, from the shell. Say what you are about to do, then run:
   - `claude plugin marketplace add clay-run/agent-plugins`
   - `claude plugin install clay@clay-plugins`
   (Ran 10 Dec 2026: both worked from the shell, no restart needed.) Only if that fails, ask them to type the same thing as slash commands in Claude Code: `/plugin marketplace add clay-run/agent-plugins`, then `/plugin install clay@clay-plugins`.
2. If the plugin's skills are not visible afterwards, ask them to quit Claude Code, open it again in this folder and say hello.
3. Run Clay's own setup skill from the plugin (it installs the `clay` program, and is named `clay:cli-setup` or `clay:setup`). Follow it as written. The plugin ships an install script that puts `clay` in `~/.local/bin` in a few seconds.
4. Run `clay whoami`. A sign-in from an earlier install can still be stored, in which case it just works. If not, sign in: run `clay login`. Tell them first: "Your browser is about to open. Sign in to Clay and approve." It waits up to 5 minutes.
5. Run `clay whoami` again and go back to step 1.

Things that go wrong here:

- "Editor access required": their Clay role is Viewer or Sales Rep. They need an admin to make them an Editor. Stop setup and say so.
- Windows without WSL: Clay's tool does not run there. Say so plainly and point them to Clay's install guide.
- `clay` installed but still "not found": the terminal's path is stale. Use the full path the installer printed (usually `~/.local/bin/clay`).
- An old `clay` from Clay's earlier npm package (`@claypi/cli`) may be on the machine. It is Clay's own, just old. Use the new one.

Log anything that went wrong in `logs/what-broke.md`.

## Step 3. Is the Clay tool up to date?

Run `clay --version` and `clay update --check`.

- If an update is available, say so in one line and ask whether to update now (`clay update`). An old CLI can be missing commands this kit uses. If the message includes a "what's new" link, offer to summarise it.
- If the CLI says the plugin manages it, tell them to update the Clay plugin in Claude Code instead.

Write the version to `context/clay-workspace.md`.

## Step 4. Who are they?

**First ask whether they already have something written**: "Do you have a doc that describes your ideal customer or your buyer personas? If so, paste it here or tell me the file name." If they do, save it untouched as `context/source-<short-name>.md`, write the first pass of `context/company.md` from it, and then ask only what the doc does not answer. With a doc this step takes a few minutes instead of fifteen.

Otherwise ask these one at a time, conversationally. Skip any they already answered.

1. What's your name, and what do you do?
2. What is your company called, and what does it sell? One or two sentences is enough.
3. Who do you sell to? (The kind of company, and the kind of person there.)
4. Is there anyone you must never contact? (Customers, competitors, partners.) And where does that list live: in your CRM, a spreadsheet, your head? Write the answer down. A list I cannot see is a list I cannot check, so name the companies or domains you can, and note where the rest is.
5. How comfortable are you with Clay, and with terminals and code? There is no wrong answer; it tells me how much to explain.

Write a first pass to `context/company.md`. Leave what you don't know blank; do not invent details. Change the status line to "Setup done on <date>. First pass: ask me to help you write the full company context."

Tell them the full version comes later: "When you're ready, say: help me write our company context."

## Step 5. Company context in Clay

Run `clay knowledge-hub business-context get`.

- **It returns context.** Show a short summary and ask whether it is still right. Copy what's useful into `context/company.md`.
- **`not_found` or "not available in this workspace".** Normal in some workspaces, even when the web app has its own context page (Settings → AI context, seen 10 Dec 2026): the CLI could not read that page. Tell them: the kit keeps your company context in this folder, which is what I read. I'll give you text to paste into Clay's own context page once we've written it.

Where Knowledge Hub is available, `clay knowledge-hub business-context propose` can open a suggestion for an admin to accept (from the CLI's help; not run). Otherwise the CLI cannot write company context. Record what happened in `context/clay-workspace.md`.

## Step 6. Which plan?

Ask: "Which Clay plan are you on? If you're not sure, say so." The CLI does not show the plan name, so you have to ask. Also ask whether they are a workspace admin.

Write both to `context/clay-workspace.md`. If they don't know, write "not sure" and carry on; you will learn from any plan error Clay returns later.

## Step 7. Map their fields

Explain in plain words: "Each time I pay to look something up, like an email or a company's headcount, I'll stamp the date on the record in a field named after what I bought, such as 'Email enriched'. Next time I check that date first and skip anything fresh, so you never pay twice for the same thing. I'll create those fields when we build the first thing that needs them, not now. Today I'll just look at what's already there."

1. Run `clay audiences fields list --entity-type people` and the same for `companies`. Creating nothing, spending nothing.
2. Fill in `context/data-fields.md`: leave Clay's own default and system fields (`isDefaultField` or `isSystemField` true) out, and list every custom field under "Other fields" with what you can tell from its name and type. Mark anything you are unsure of "purpose not known yet".
3. If any existing date field looks like a freshness stamp ("Last enriched", "Enriched at", "Checked on"), ask what it stamps. If it matches one paid lookup, note it in the stamp table and reuse it later; if it is one stamp for everything, say it can't tell which data is fresh and that you'll make one stamp per lookup instead.
4. Tell them in one line how many custom fields they have, and that from now on you'll create fields for them: "If you ever make one yourself in Clay, that's fine, I'll spot it next session and ask what it's for."

## Step 8. Give every record a home

Explain in plain words: "One rule I keep: every person and every company in your Clay is on at least one named list, which Clay calls a segment, so you can always say why a record is there. Anything I can't place goes on a list called Unattributed. I'd like to create those two lists now, one for people and one for companies. It is free and changes none of your records."

On their yes, follow the `record-homes` skill:

1. List the segments that already exist (`clay audiences list`). For each, work out from its rule whether it is a home (says what a record is or where it came from) or a work queue (records leave when work is done). If you can't tell, ask. Write them in the Segments table in `context/clay-workspace.md` with their kind.
2. Create "Unattributed people" and "Unattributed companies", each matching every record that no home segment matches, with a description in Clay.
3. Run the check for people and for companies, and write the numbers in `context/clay-workspace.md`.
4. Tell them the two counts in one line: "1,240 of your people and 310 of your companies are not on any list yet. That is normal at the start. We can sort them into real lists whenever you like." Do not sort them now unless they ask.

If they say no, write that down with the date in `context/clay-workspace.md`, say in one sentence that records can then sit where nobody sees them, and ask again before the first import.

## Step 9. One read-only command

Run `clay credits balance`. Tell them the two numbers in plain words: data credits (pay for data and AI) and actions (count the steps that run). Then run `clay budgets list` quietly. Budgets are an Enterprise feature: mention them only if the list holds one. An empty list or "not enabled" needs no comment.

If other people use this workspace, say one more line: "The balance belongs to everyone in the workspace. I track what I spend for you in a ledger; if the balance drops by more than that, someone else spent it, and Clay's Usage page shows who."

Write the balance, date and budgets to `context/clay-workspace.md`. Start `logs/credit-ledger.md` with one line: today's date and the starting balance.

Ask: "Is there a number of credits you never want a single run to pass without me asking you first? If you're not sure, I'll use 10." Write it down.

## Step 10. Wrap up

Add a "Setup" entry to `logs/build-log.md`. Then tell them, briefly:

- You're connected to <workspace>, and I know the basics about <company>.
- I've mapped your fields in `context/data-fields.md`, and every record now has a home: <n> people and <n> companies are in "Unattributed" for now. Nothing was spent: your balance is still <balance>.
- Before I build anything, I'll ask you about five questions. You can skip them, but I'll tell you why you shouldn't.
- A good next step: "Help me write our company context."
