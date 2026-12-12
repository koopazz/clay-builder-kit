# <Name of the build>

- Date:
- Status: planned / draft built / tested / live
- Clay IDs (workflow, segment, fields):

## What it is for

One or two sentences, in the person's own words.

## The flow

What starts it, then each step in order, then what it writes.

1.
2.
3.

## Inputs

- Which records (segment or source):
- Fields it reads:
- How many records now, and expected later:

## Outputs

- Fields it writes in Audiences, and for each: overwrite (a paid refresh) or fill only if empty (an import):
- If it creates new records (people or companies, including a company made while saving a person): the home segment they will belong to (rule 9):
- Anything that leaves Clay:

## If this is a workflow function

Leave this out for an ordinary workflow.

- Inputs (what a caller hands it):
- Outputs (what it hands back):
- Statuses it can return, each in plain words:
- Workflows that call it:

## Check before you spend

- Paid steps, each with its own date stamp and window (for example: email lookup → "Email enriched", 30 days):
- New fields or stamps this build creates (also added to `context/data-fields.md`):
- What is skipped:
- Paid steps done by calling a workflow function instead (which function; it does its own stamp check and write-back):
- Where each stamp is checked: the segment, and a free check inside the workflow before the paid step:
- What fires automatically once this is live (new records with an empty stamp will join the segment):

## What might break, and what we do about it

| Case | What happens |
|---|---|
| Key field missing | |
| Same record twice | |
| Lookup finds nothing | |
| Someone who must not be contacted | |
| A customer or partner turning up in a search | |
| The lookup returns worse data than we had | |

## Test rows

Three to five records with a known right answer, plus the edge cases.

| Record | Why it is in the test | Expected result |
|---|---|---|

## Cost

- Estimate per record:
- Most to spend on the first real run:

- Clay's estimate, and what one test row really cost:

## Code steps

A copy of every code step, so it can be put back. Clay's history does not keep them.

## AI steps

For each: the model, whether web search is on, and which AI connection it uses.

## Open questions

-

## Decisions the agent made

Anything decided on the person's behalf, and why.

-

## Plain summary

What goes in, what happens in the middle, what comes out. Short enough to repeat to a manager.
