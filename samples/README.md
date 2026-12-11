# Sample list

A small, known list for your first import into Clay Audiences (the agent brings it in through a workflow named "Data Import <date> - Test Records", so the import stays visible afterwards): 5 people from Bootprint's team and the Bootprint company. Importing it is how you get familiar with Audiences, segments and the data fields before you bring in anything of your own.

- `bootprint-team-people.csv`: 5 people (name, title, LinkedIn URL, country, company, company domain). No emails.
- `bootprint-company.csv`: 1 company.

Prefer your own list? Use a small one you own: about 5 people and 5 companies.

When you're done exploring, delete these records from Audiences. The agent cannot delete records; you do it in Clay's web app. Open each record and delete it, or ask your agent for a segment that matches only the sample people and use that segment's menu → "Delete records in segment". Careful with that menu: it deletes the people the segment's rule matches, not the segment, so check the count first. Either way it is good practice, and a reminder to keep test data small.

## Classify practice set (lesson C1)

- `classify-companies.csv`: 20 made-up companies (fake `.example` domains) with a description each, and a "Classify input" column (name + description) ready to map into a Classify step or the "Classify - Recruiting or staffing firm" workflow function. Several are traps for keyword filters: SaaS companies that say "we're always looking for great talent", applicant tracking and HR software, a "tech-enabled" staffing agency.
- `classify-companies-answer-key.csv`: the expected answer for each (staffing_firm / hr_software / other_company), why, and which trap it is. Keep it out of the table; compare afterwards. A keyword filter on `recruit|staffing|talent|hiring|placement|candidate` throws out 8 of the 13 companies that are NOT recruiters.
- Better still, do it with your own data: take a small list of leads or companies you already know, remove the qualification column, write down your rules, run Classify, and compare.
- Classify is free during Clay's alpha, "through Jan 31" (announced 30 Nov 2026) with a usage limit per workspace. After that it will cost something; check before a large run.
- Made-up companies: keep them in a table. Don't write them into Audiences (the agent cannot delete records).
