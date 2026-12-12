---
name: update-kit
description: Update the Clay Builder Kit to a newer version without touching the person's own work. Use whenever the person asks to update, upgrade, refresh, re-download, reinstall or "get the latest version of" the kit, hands you a new ZIP or folder of the kit, or asks what version they are on. Never update the kit any other way.
---

# Update the kit

This folder holds two kinds of files. An update may only ever touch the first kind.

| | Whose | What | In an update |
|---|---|---|---|
| **The kit** | The kit's | `CLAUDE.md`, `README.md`, `START-HERE.md`, `CHANGELOG.md`, the skills in `.claude/skills/`, `samples/`, `specs/_template.md` | Replaced. The old copy is backed up first. |
| **Their work** | The person's | Everything in `context/` (company, workspace, fields, preferences, any `source-*.md`), everything in `logs/` (including `segment-backups/`), every spec in `specs/`, `CLAUDE.local.md`, `.claude/settings*.json`, skills they added themselves, and anything else not on the kit's list | **Never replaced, never edited by the update, never deleted.** |
| **The Clay notes** | Both | `.claude/skills/clay-reference/notes.md`: the kit ships it, and you add what you learn in their workspace | Never replaced. Merged by hand, keeping every line of theirs. |

The exact list is `kit-files.txt` in this folder. Anything not on it is not touched.

Say it to the person like this: "I'll replace only the kit's own instructions. Your company context, your logs, your specs and your preferences stay exactly as they are, and I keep a backup of every file I replace."

## Never

These are the ways an update destroys someone's work. Do none of them, even if asked to "just grab the latest":

- Never unzip, copy or drag a new copy of the kit **over** this folder.
- Never delete this folder and download it again.
- Never run `git pull`, `git merge`, `git reset`, `git checkout`, `git restore`, `git stash` or `git clean` here to update. Their work is in files git also tracks, and each of those can overwrite or remove it.
- Never copy a file by hand from the new copy into `context/`, `logs/` or `specs/`.
- Never "fix" a difference in one of their files by replacing it with the kit's empty template.

If they want a truly fresh start, that is a different request: say plainly what would be lost, and get a yes to exactly that.

## Steps

### 1. Get the new copy, outside this folder

The kit's repository is private, so most people get a new version as a ZIP from the course.

- If they have a ZIP or a folder: ask where it is (usually Downloads). Unzip it into a temporary folder **outside** this one, for example `mktemp -d`.
- If they have access to the repository: `git clone --depth 1 <the kit's repository> "$(mktemp -d)/kit"`.
- If neither: tell them where new versions come from (the course) and stop. Do not guess a download link.

Check it is the kit and read its version: the first lines of its `CLAUDE.md`. If it is the same version as this folder, or older, say so and stop.

### 2. Show the plan (changes nothing)

Run the new copy's own script from inside this folder:

`bash <new-copy>/.claude/skills/update-kit/update.sh`

Without `--apply` it only prints the plan. Read it. Tell the person in a few lines: from which version to which, how many kit files will be replaced or added, and that their own files are untouched. Read the new `CHANGELOG.md` entries between the two versions and say in plain words what will be different for them.

If the plan shows a line marked `REFUSED`, or `replace` on anything inside `context/`, `logs/` or `specs/` other than `specs/_template.md`, stop: something is wrong with the new copy. Say so and do not apply.

If the new copy has no `update.sh` (it is older than 1.3), it is not an update. Stop.

### 3. Apply, on their yes

`bash <new-copy>/.claude/skills/update-kit/update.sh --apply`

It backs up every file it replaces to `.kit-backups/<time>/replaced/`, and puts new copies it will not install by itself in `.kit-backups/<time>/incoming/`.

### 4. Merge the Clay notes by hand

If the plan said `MERGE` for `notes.md`: compare this folder's `notes.md` with `.kit-backups/<time>/incoming/.claude/skills/clay-reference/notes.md`.

- Keep every line that is in theirs and not in the new copy. Those are things learned in their workspace.
- Add the lines and sections that are new in the kit's copy.
- Where both say something different about the same thing, keep both, each with its date. What was run in their workspace wins over the kit's line for them.
- Keep the later of the two "Last checked" dates only if a refresh was really done on that date here; otherwise keep theirs.

### 5. Bring their own files up to the new shape, by adding only

A new version can add a section or a column to a template (for example, 1.3 added a "Kind" column and an "Every record has a home" section to `context/clay-workspace.md`). Their files are not replaced, so they do not have it yet.

- The changelog's "Files" list says which templates changed. The new templates are in `.kit-backups/<time>/incoming/`.
- For each, compare the headings and table columns with their file. Show the person what you would add, and on their yes add the missing section or column to **their** file. Fill it from what you know; leave blank what you don't.
- Only add. Never remove, reorder or reword what is already in their file.

### 6. Do what the new version asks for

Some versions need a one-time step in Clay (1.3: create the two "Unattributed" segments, the `record-homes` skill). The changelog says so. Offer it; follow the usual rules.

### 7. Check, log, and reload

- Check their work is intact: `context/company.md` still holds their company and does not say "Setup not finished"; the ledger and build log still have their lines; their specs are still there. If anything looks wrong, restore it from `.kit-backups/` before anything else and write it in `logs/what-broke.md`.
- Add an entry to `logs/build-log.md`: "Updated the kit from <old> to <new>", with what you merged and added.
- Tell them: what version they are on now, what changed for them, where the backup is, and that they should **quit Claude Code and open it again in this folder** so the new instructions are loaded. Until then you are still working from the old ones.
- Delete the temporary new copy. Keep `.kit-backups/`; only delete old backups when they ask.

## If they changed a kit file themselves

`CLAUDE.md` and the kit's skills are replaced on every update, so nothing personal should live there. If they (or you) edited one, the old copy is in `.kit-backups/<time>/replaced/`. Find what they added and move it to where it survives: a preference to `context/preferences.md`, a fact about their workspace to `context/clay-workspace.md`, something learned about Clay to `notes.md`. Tell them where it went.

From now on: when they tell you a preference ("always…", "never…", "call it…"), write it in `context/preferences.md`, never in `CLAUDE.md` or a skill.

## Updating from 1.2 or earlier

Those versions have no `update-kit` skill, so their agent does not know these rules. The steps are the same, because the script always runs from the new copy. `UPDATING.md` at the top of the kit says this for the human.
