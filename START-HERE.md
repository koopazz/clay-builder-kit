# Start here

This folder is your Clay builder. It is a set of instructions for Claude Code. You say what you want in plain sentences, and your agent builds it in Clay, tests it, and tells you what it cost.

## Before you start

You need three things. The kit does not set these up for you.

1. **Claude Code** installed and working, on a paid Claude plan.
2. **A Clay workspace** where your role is Editor or Admin.
3. **A Mac or Linux computer.** On Windows, Clay's tool works only through WSL (a way to run Linux inside Windows).

## The three moves

1. Unzip this folder somewhere you will find it again, such as Documents.
2. Open Claude Code inside the folder. In a terminal: `cd` into the folder, then type `claude`.
3. Type **hello**.

Your agent takes it from there. The first time, it will:

- check it can reach Clay, and help you install Clay's plugin and sign in if it can't
- ask who you are and what your company sells
- ask which Clay plan you are on
- show you a couple of fields it wants to add to your Audiences, and wait for your yes
- read your credit balance, so you see it work without spending anything

Setup spends no credits.

## After setup, try these

- "Help me write our company context. Ask me what you need."
- "Import the sample list into Audiences." A 5-person sample in `samples/` to get familiar with Audiences and its fields. I build a small import workflow for it ("Data Import <date> - Test Records"), so you can always see where your records came from. Or use your own small list (about 5 people and 5 companies). You'll delete it afterwards.
- "What's my credit balance?"
- "Build me a workflow that …" (it will ask you about five questions first)
- "Rebuild my table called … as a workflow draft. Don't publish it."
- "What did we build so far, and what has it cost?"

## What your agent will always do

1. Ask about five questions before it builds. You can skip them. It will warn you, then decide for you and write down what it decided.
2. Look at what you already have before paying for data.
3. Build a draft. Nothing is live until you say so.
4. Test on a few rows you named. Tests in Clay cost real credits and write real records, so they stay small.
5. Show you the draft and the cost.
6. Go live small, and only on your yes.
7. Write down what it built, what it cost and what went wrong.

## Where to look

- `context/company.md`: what your agent knows about your company. Read it and fix anything wrong.
- `logs/credit-ledger.md`: every run that spent credits.
- `logs/build-log.md`: everything that was built.
- `specs/`: the plan behind each build.
- `samples/`: the sample list for your first import.

You can open and edit any of these files. They are plain text.

## If something goes wrong

Tell your agent what you saw, in your own words. It keeps a list of what broke and how it was fixed in `logs/what-broke.md`.
