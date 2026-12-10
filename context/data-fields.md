# Data fields

The map of your data in Clay. Your agent keeps it up to date: it adds a row whenever it creates or starts using a field, and at the start of each session it compares this file with the fields that really exist in Clay.

You don't need to create fields yourself. Ask your agent. If you do make one by hand in Clay's web app, that's fine: your agent will notice it next session and ask what it's for.

## Date stamps: what we paid for, and when

One date field for each thing you pay for separately, named "<what> enriched". A stamp means "we paid to look this up on this date", even if nothing was found. Each paid step runs only when its own stamp is empty or older than its window.

| Stamp | On | Field ID | What paid step sets it | Fields that step fills | Window | Cost per record | Workflow(s) |
|---|---|---|---|---|---|---|---|

## Other fields the kit created or uses

| Field | On | Field ID | Type | What it holds | Filled by | Read by (segments, workflows) |
|---|---|---|---|---|---|---|

## Formats: one per decision field

Every field a segment filters on, a match uses or a CRM sync reads has one format. Workflows clean values into it with a free clean-up step before writing (rule 8). The agent picks it from what most records already have.

| Field | On | Format | Example |
|---|---|---|---|

None yet.

## Changes to the structure

Newest at the bottom. Every new, renamed or retired field, with the reason.

| Date | Change | Why |
|---|---|---|
