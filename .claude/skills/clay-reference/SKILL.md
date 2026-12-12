---
name: clay-reference
description: Dated notes on what the Clay CLI can and cannot do, and the routine for refreshing them. Use when unsure whether Clay or the CLI supports something, when a Clay command fails unexpectedly, when the notes are more than 30 days old, or when the person asks to update the kit's knowledge of Clay.
---

# Clay reference

Clay ships changes often. `notes.md` in this folder is what was true on the date at its top. Three sources, in order of trust:

1. **What the CLI does right now.** `clay <command> --help` and real output. This always wins.
2. **Clay's plugin skills and documentation.** Current, but the skills have been out of date before.
3. **`notes.md`.** Tested facts and gotchas, dated. Useful for what the help does not say: what it costs, what bites, what silently does not work.

When the notes and the CLI disagree, believe the CLI, tell the person, and fix the notes.

## Using the notes

Read `notes.md` before building something of a kind you have not built in this session. Each line is marked:

- **Ran**: run hands-on on the date shown, in one workspace on the Enterprise plan. Other plans may differ.
- **Help**: stated in the CLI's own help text. Not run.
- **Docs**: stated in Clay's documentation. Not run.

Never present a **Help** or **Docs** line to the person as something that was tested.

## Before saying "Clay can't do that"

The notes and one help page are not the whole picture. Twice in the practice run the agent said the CLI could not do something it could. Before you say it:

1. List what already exists: `clay functions list`, `clay workflows actions search "<name>"`.
2. Read the help of every sub-command of the area, not only the obvious one. For workflows that includes `clay workflows groups --help`.
3. Search Clay's plugin skills for the feature's name.
4. Read Clay's docs for the feature and, when it touches workflows, https://university.clay.com/docs/workflows too.

Then say what you found and where you looked. If it has to be done in the web app, find the exact place in Clay's docs before sending the person there.

## The refresh routine

Offer this when the "Last checked" date is more than 30 days old, or when they ask. It spends no credits. Do it only on a yes.

1. `clay --version` and `clay update --check`. If an update exists, offer to install it first. If the message links to release notes, read them.
2. Read the top-level `clay --help` and compare the command list with the "Commands" section of the notes. Note commands that are new or gone.
3. For each command the kit relies on (listed in the notes under "Commands the kit uses"), read its `--help` and compare it with what the notes say: flags, limits, error codes.
4. Re-check the "Cannot do" list. For each item, look at whether a command for it now exists. Do not run anything that creates, deletes or spends in order to find out.
5. If the web is available, read Clay's changelog (https://www.clay.com/changelog) for entries since the last-checked date.
6. **Show the person what changed before writing anything**: a short list of what is new, what was removed, and what no longer matches the notes. Say which changes affect how you work for them.
7. On their yes, update `notes.md`: change the "Last checked" date and CLI version, edit the lines that changed, and mark each new line **Help** or **Docs**. Leave **Ran** lines alone unless the CLI now clearly contradicts them; in that case keep the line, and add what you saw and the date.
8. Add an entry to `logs/build-log.md`: "Refreshed Clay notes", with the list of changes.

You update `notes.md` only. Do not rewrite `CLAUDE.md` or the other skills on your own. If a change in Clay means a rule or a skill should change, tell the person what you would change and why, and let them decide. New versions of the kit also come from the course, and are installed only with the `update-kit` skill, which keeps the lines you added to `notes.md`.
