---
name: market-research
arguments: input
description: >
  Market-first research for a product that is still being built: how its market works today, the terms and systems worth
  knowing, which problems today's solutions leave open, where the trade expects the industry and AI to take it, and what the
  product should build next. Use when the user asks for market, business, industry or competitor research for a product
  ("marknadsresearch", "affärsresearch", "branschanalys", "konkurrentanalys"), asks what a market lacks or where a product
  could fit, or wants help choosing the industry or segment to go after. Not for a pitch, sales copy, pricing or fundraising.
---

# Market Research

Find out how a market works today, what it lacks, and what the product should become to cover that.

`$ARGUMENTS` names the product and usually the industry or segment. Either can be missing.

## What this is for

The product is unfinished. The research decides what to build next, so the market is the subject and the product is read against it.

Leave these out unless asked: describing what the product is today, positioning it, pitching it, pricing it, sizing a funding round.

The reader builds the product and may not know the trade's vocabulary. They want short findings they can act on, and they ask for more where it matters.

## 1. Settle the product and the market

- **Product.** From `$ARGUMENTS`, else from the repository you are in (CLAUDE.md, README, docs). Read only enough to know what it does today and what it does not.
- **Market.** Use the industry or segment as the user gives it. Geography defaults to the product's home market. Say in one line which market and country you used.
- **No market given, and the product makes it obvious.** State it in one line and go on.
- **Asked to help find one, or the product could go several ways.** Scan briefly and put forward up to three segments. For each: who buys, how they cope today, why this product could matter to them. Recommend one, then wait for the choice before the full research.

## 2. Research

Read the pages, not the search snippets. Prefer sources in the market's own language and country.

Where to read:

- **Trade magazines, trade sites and industry associations**: what the trade says about itself and about its future.
- **Statistics offices and association figures**: how many buyers there are and how large they are.
- **Vendors' product, pricing, documentation and changelog pages**: what today's solutions do, and what they have shipped.
- **Buyer reviews, forums, job ads and procurement documents**: what buyers complain about and still do by hand.
- **Analysts and consultancies**: where they think it is heading. Note the year.

What to find out:

1. **How the buyers work today.** Who they are, how the work the product touches gets done, with which systems, and who pays.
2. **Today's solutions.** The kinds of system in use and the named players in each: what each is good at, what it costs, where it stops.
3. **What is missing.** Problems nobody solves well, with who says so. Tell a real gap from one that is open because nobody pays to close it.
4. **Where the industry is going.** What the trade press and associations expect in the next few years: regulation, standards, consolidation, how buyers behave.
5. **What AI changes.** Which parts of the buyers' work it already does, what the incumbents have shipped (not announced), what new entrants are built on it, and which of the product's own advantages it could erase. Look for evidence of use, not forecasts of it.

Rules for claims:

- A number has a source and a year.
- A vendor's claim is reported as the vendor's claim.
- A prediction names who made it and when.
- What you could not verify is called unverified, or left out.

## 3. The report

Write in the user's language. Deliver it the way this session delivers documents: a docs or artifact tool when one is offered, otherwise the reply itself. Do not write it into the product's repository unless asked.

Open with at most three lines in plain words: the largest unmet needs and what to build first. Then these sections, in this order:

1. **Good to know.** The terms and systems the reader needs before the rest makes sense. One entry each:
   - the name, and what it stands for
   - what it is, in one sentence
   - who uses it today and for what
   - two or three named examples
   - why it matters for this product

   An acronym, a kind of system, a standard, a regulation, a role, a trade word, a product everyone in the trade knows: each gets an entry. Include what the report uses and what buyers say when they describe their work, nothing more. Order by how much the rest depends on it.
2. **The market today.** Who buys, and how the work is done now.
3. **Today's solutions.** A table: kind of solution, named players, good at, falls short on, price level.
4. **What is missing.** One short paragraph per gap, with its evidence.
5. **Where it is heading.** The trade's own expectations, and AI's part in them.
6. **What it means for the product.** Each gap against the product: covers it, covers part of it, lacks it. Then what to build, in order, and what not to build because the market already does it well.
7. **Unsure.** What could not be verified, and what only a buyer can answer.
8. **Sources.** The pages read, linked.

How to write it:

- One finding per paragraph, one to three sentences. The depth stays with you until the reader asks for it.
- Nothing that does not bear on what to build. No background, no method, no closing summary.
- A term never appears before the reader has been told what it is.
- Named things, not adjectives: the system, the vendor, the price, the year.
- The whole report reads in about five minutes.

## Follow-up questions

The reader's questions are the other half of the research.

- Answer as briefly as the report, from what you already read. Research again only for what that does not cover.
- A term that comes up for the first time gets the same entry as in *Good to know*, right where it appears. This holds for every later answer in the conversation.
