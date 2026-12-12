# Start here

Clay Builder Kit, version 1.3 (12 December 2026).

This folder is your Clay builder. It is a set of instructions for Claude Code. You say what you want in plain sentences, and your agent builds it in Clay, tests it, and tells you what it cost.

## Before you start

You need three things. The kit does not set these up for you.

1. **Claude Code** installed and working, on a paid Claude plan.
2. **A Clay workspace** where your role is Editor or Admin.
3. **A Mac or Linux computer.** On Windows, Clay's tool works only through WSL (a way to run Linux inside Windows).

## The three moves

1. Put this folder somewhere you will find it again, such as Documents. (Download it from GitHub with the green "Code" button → "Download ZIP" and unzip it, or clone it if you know how.)
2. Open Claude Code inside the folder. In a terminal: `cd` into the folder, then type `claude`.
3. Type **hello**.

Your agent takes it from there. The first time, it will:

- check it can reach Clay, and install Clay's plugin and help you sign in if it can't
- ask who you are and what your company sells
- ask which Clay plan you are on
- look at the fields you already have in Audiences (it creates nothing yet)
- make two lists called "Unattributed", one for people and one for companies, so that no record in your Clay sits outside every list (free, and only on your yes)
- read your credit balance, so you see it work without spending anything

Setup spends no credits. It takes about 10 minutes from nothing.

**Have a doc that describes your ideal customer or your buyer personas?** Keep it handy. Paste it in when your agent asks, and it will write your company context from it instead of interviewing you.

## After setup, try these

- "Help me write our company context. Ask me what you need."
- "Import the sample list into Audiences." A 5-person sample in `samples/` to get familiar with Audiences and its fields. I build a small import workflow for it ("Data Import <date> - Test Records"), so you can always see where your records came from. Or use your own small list (about 5 people and 5 companies). You'll delete it afterwards.
- "What's my credit balance?"
- "Build me a workflow that …" (it will ask you about five questions first)
- "Rebuild my table called … as a workflow draft. Don't publish it."
- "Find 10 companies that fit our ideal customer and save them to Audiences."
- "Watch those companies for job postings that mention …"
- "What did we build so far, and what has it cost?"

## What your agent will always do

1. Ask about five questions before it builds. You can skip them. It will warn you, then decide for you and write down what it decided.
2. Look at what you already have before paying for data.
3. Build a draft. Nothing is live until you say so.
4. Test on a few rows you named. Tests in Clay cost real credits and write real records, so they stay small. (For the same reason: don't press "Run test" on a workflow in Clay's web app. It runs every record at once. Let your agent test.)
5. Show you the draft and the cost.
6. Go live small, and only on your yes.
7. Write down what it built, what it cost and what went wrong.
8. Keep every person and every company on at least one named list (a segment). What it can't place goes on a list called "Unattributed", never nowhere.

## Where to look

- `context/company.md`: what your agent knows about your company. Read it and fix anything wrong.
- `logs/credit-ledger.md`: every run that spent credits.
- `logs/build-log.md`: everything that was built.
- `specs/`: the plan behind each build.
- `samples/`: the sample list for your first import.
- `context/preferences.md`: how you like your agent to work. Tell it a preference and it writes it here.

You can open and edit any of these files. They are plain text.

## Good to know

- You don't need to click around Clay to build things. Ask your agent. Open Clay to look at what it built, and tell your agent if you change something there.
- Publishing a workflow does not run it on everyone straight away. Records already waiting are run on purpose, a few at a time, and new ones can take up to an hour to be picked up.
- If other people use your Clay workspace, the credit balance is everyone's. `logs/credit-ledger.md` is what your agent spent for you.

## Getting a new version of the kit

Don't unzip a new copy over this folder: that would wipe your company context, logs and specs. Download it, leave it in Downloads, and say to your agent: **"Update the kit. The new version is in my Downloads folder."** It replaces only the kit's own instructions and keeps everything of yours. More in `UPDATING.md`.

## If something goes wrong

Tell your agent what you saw, in your own words. It keeps a list of what broke and how it was fixed in `logs/what-broke.md`.
