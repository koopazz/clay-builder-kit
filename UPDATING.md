# Updating the kit

A new version of the kit replaces **only the kit's own files**: the instructions (`CLAUDE.md`), the skills, the samples and the spec template. Everything you and your agent have written stays exactly as it is: your company context, your Clay workspace notes, your fields, your preferences, your logs and your specs.

## How to update

1. Download the new version and leave it where it lands (for example in Downloads). **Do not unzip it over your kit folder, and do not replace your folder with it.**
2. Open Claude Code in your kit folder, as always.
3. Say: **"Update the kit. The new version is in my Downloads folder."**

Your agent shows you what will change before it changes anything, keeps a backup of every file it replaces in a folder called `.kit-backups`, and tells you what is new.

## If your kit is version 1.2 or older

Your agent does not know the update steps yet. Say this instead, word for word:

> Update the kit. The new version is in my Downloads folder. Unzip it into a temporary folder outside this one, then read `.claude/skills/update-kit/SKILL.md` inside the new copy and follow it exactly. Do not copy anything over my folder any other way.

## What is yours and never changes

| Yours | The kit's (replaced by an update) |
|---|---|
| `context/` (company, Clay workspace, fields, preferences) | `CLAUDE.md` |
| `logs/` | `.claude/skills/` (the kit's own skills) |
| `specs/` (every spec except the blank template) | `specs/_template.md`, `samples/` |
| Skills you added yourself, your local settings | `README.md`, `START-HERE.md`, `CHANGELOG.md`, `UPDATING.md` |

One file is shared: your agent's notes about Clay (`.claude/skills/clay-reference/notes.md`). An update adds the kit's new notes to it and keeps everything your agent learned in your workspace.

Want your agent to work differently? Tell it, and it writes that in `context/preferences.md`, which an update never touches. Don't edit `CLAUDE.md` yourself: the next update would replace it.
