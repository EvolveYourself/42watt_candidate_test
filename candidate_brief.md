# The 42watt Data Exercise

### For the Analytics Engineer and Data Developer role (junior to mid)

Thank you for taking the time to do this. It is the centre of how we hire for this role. We have built it to feel like a real first week on our data team, not a puzzle with a single clever answer. We care far more about how you think than about whether your numbers match ours to the last euro. Please read this page before you begin.

## Who we are

42watt helps homeowners in Germany make their houses far more efficient, and we take them the whole way. A homeowner comes to us once, and we handle the job end to end. We look at the building and write an individual renovation plan, called a Sanierungsfahrplan, or iSFP. We help the owner claim the government subsidies, the BAFA and KfW programmes, that pay for a large part of the work. And we see the work through, putting in the measures that actually move the numbers — heat pumps, solar PV, battery storage, wallboxes and more — through a vetted network of local installation partners, the Handwerker we tender each project out to. Our name says it plainly. Our goal for a renovated home is to bring its energy use down toward 42 kWh/m²·a.

A few motions sit at the centre of the business, and three of them you will meet in the data. We sell, turning leads into signed customers. We deliver, assessing each building, tracking its renovation, and getting the work installed through our partner network. And we fund, getting our customers' subsidy applications approved. Funding matters, but it is one part of a larger journey, not the whole of it.

## Why this exercise exists

Our data grew quickly, and it grew messy, the way it does in most young companies. Today the truth about our business lives in an old Zoho CRM and a sprawl of Google Sheets that people keep by hand. Different teams typed things differently. The same customer turns up more than once. Dates and money are written a dozen ways. The sheets do not join cleanly to each other, or to the CRM.

We are now moving to a modern, well built stack around dbt. We need someone who can take the raw exports, turn them into a clean and well documented layer, and answer real questions on top of it. This exercise is a small version of exactly that job.

## What you are given

You will receive a Docker image with a working dbt project and three raw source tables, already loaded as dbt seeds.

The first is `zoho_crm_leads_export`, a raw export from our Zoho CRM. It holds every lead and where it sits in the sales pipeline. There are about ninety of them. The second is `properties_tracker_ops`, a Google Sheet our delivery team keeps by hand. It holds the buildings we are working on, with their energy data and project status, about sixty in all. The third is `funding_tracker`, a Google Sheet our funding team keeps by hand. It holds every subsidy application and its outcome, about thirty.

A few things to know before you start.

Every column arrives as text. We did that on purpose. It is how raw exports really arrive, and it leaves every decision about how to read and type a field to you. Do not treat the raw types as a sign that a column is clean.

Two of the three tables use German column names and German values, words like Heizung, Wohnfläche m2, and bewilligt. That is our real working world. You do not need to speak German, but you will need to handle it. There is a short glossary at the foot of this page.

The data is invented. There are no real customers. But it carries the same kinds of problems our real data carries.

## Your task

In one sentence: explore, clean, model, answer.

First, explore the three sources, and form a view of what is in them and what is wrong with them. Second, clean and standardise the data you need, so it can be trusted and joined, making the judgement calls we want to see. Third, model the data in dbt into a clear, queryable shape that a teammate could read and build on, with sensible grain and naming. Fourth, answer the two core questions below from your modeled layer.

We work in a layered dbt project. For an exercise this short, a staging layer of one cleaned and typed model per source, plus a small marts layer for your answers, is plenty. Add an intermediate layer only if it earns its place.

This is a three hour exercise, so treat it as triage, not a finished build. You will not have time to clean every column or chase every oddity, and we do not expect you to. Part of what we are watching is what you choose to do first. Clean what your answers depend on, write down what you would come back to, and keep moving.

## What to send back

Please send a git repository, or a zip, that holds four things.

1. Your dbt project, with models in sensible layers, sources and seeds declared, models named clearly, and SQL we can read.
2. A few dbt tests that matter, such as uniqueness on your customer key, not null on keys, and accepted values on a field you have normalised. We are not looking for exhaustive coverage in three hours. We are looking for the few tests that prove the cleaning you relied on actually holds.
3. Light documentation. A short description on your key models and columns is enough.
4. The queries behind your answers, as a model, an analysis file, or SQL in your writeup.

Please also write a short README, about one page, and protect the time for it. Tell us how your project is built, and why. Tell us the data quality problems you found and how you decided to treat each one: what you fixed, what you dropped, what you flagged, and what you deliberately left alone. Give us your answers to the core questions, with your reasoning and your caveats. And tell us what you would do with more time.

One clean, well documented model that answers the two core questions carefully, with honest caveats and clear assumptions, is exactly what we want. Doing that well beats rushing through the stretch goals. We value depth and judgement over coverage.

## The questions

There are two core questions. Please put these first. Two stretch questions follow for later, if you have time, and they are genuinely optional. We will not mark you down for leaving them. For every question we care about the number, and about the thinking behind it: your assumptions, what you left out, and how sure we should be.

### Core

**Q1. Our sales pipeline, and the quality of our leads.** How healthy is the funnel? How many distinct leads do we really have, how do they move through the deal stages, and what share end as a won deal? Which lead sources give us the best results, and where would you warn us against reading too much into the numbers?

**Q2. Energy performance, and where the renovation opportunity lies.** This is the question closest to our mission. Our goal is to move buildings toward 42 kWh/m²·a. Using the building and energy data, how does energy performance change with the type of heating, and where would you point us for the biggest renovation opportunity? Tell it the way you would tell it to our leadership team, as a clear story rather than a table. One warning. The building details, the heating, the size, the year, the energy, appear in more than one source, and the sources do not always agree. Decide which you trust, say so plainly, and take care that you are comparing like with like.

### Stretch, only if time remains

**Q3. How our funding performs.** Across all subsidy applications, what is our approval rate, how much funding have we had approved in euros, and how long does a decision usually take from the day we submit? Treat these as numbers bound for a leadership dashboard.

**Q4. The one fix at the source.** If you could fix exactly one thing about how a team enters data today, the single change that would most improve the reliability of all this reporting, what would it be, and why that one? A few sentences is plenty.

## A few practical notes

**Time.** Please aim for two to three hours, with three hours as a hard ceiling. It is a budget, not a target to fill. If you finish the core questions well in less, that is fine. We would far rather read a focused piece of work than an exhausted one. If you run out of time, say so in your writeup, and tell us what you would have done next. That tells us something useful, and it costs you nothing.

**Tools.** Use whatever you normally use, including AI assistants and a search engine. We ask only that you understand and can defend everything you send, because we will talk it through together afterward.

**Questions.** If something truly blocks you, ask. Part of the exercise is using your judgement when things are unclear, so we will not answer everything in advance. We are not trying to trip you up.

**The debrief.** After you submit, we will spend about thirty minutes walking through your work together: the way you modeled the data, the calls you made on data quality, and your answers. Come ready to explain your reasoning.

Enjoy it. The data is a mess on purpose, and watching someone bring order to it tells us almost everything we want to know.

### A short German glossary

Heizung, or Heizungsart, is the heating system. A Wärmepumpe, sometimes shortened to WP, is a heat pump. Gas, or Erdgas, is gas, and Öl, or Heizöl, is oil. Fernwärme is district heating. Nachtspeicher is night storage electric heating. Pellets means wood pellet heating. Wohnfläche, given in m², is the living area, and Baujahr is the year the building was built. Verbrauch, given in kWh per m² per year, is consumption per square metre.

On the funding side, Beantragt and Bewilligt mean requested and approved. Eingereicht am and Entschieden am mean submitted on and decided on. A status of bewilligt or genehmigt means approved, Ablehnung means a rejection, Auszahlung means a payout, and in Bearbeitung means in progress.

On the sales side, the deal stages Neu, Qualifiziert, Angebot, Gewonnen or Abschluss, and Verloren mean New, Qualified, Proposal, Won, and Lost. The segments EFH, MFH, DHH, and WEG mean a single family house, a multi family house, a semi detached house, and a homeowners' association. A Berater is an advisor, and an Objekt is a property or building.
