# Iowa Liquor Sales: Channel Strategy, 2016-2025

An exploratory SQL project on how liquor sales in Iowa shifted between store channels, and why dollars per liter rose. It also records the workflow: how each result raised the next question, and how review changed the conclusions.

**Status:** This is a SQL project. Findings on dollars per liter and liters are **under review** (see the note under Key findings); findings on dollar sales, channel shares and 750ml tiers are not affected. A Tableau dashboard plan is parked on the `tableau` branch and is not part of this version.

## Question

The starting point was deliberately open: slice the data by channel until something interesting appears. Three questions came out of that:

1. Did dollars per liter rise because of higher prices or a different product mix?
2. Which channels grew by adding stores, and which grew like-for-like (LFL)?
3. How is Hy-Vee, the largest name in the grocery channel, performing?

## Data source

- Table: `bigquery-public-data.iowa_liquor_sales.sales` (BigQuery public dataset)
- Window: 2016-01-01 to 2025-12-31

**The data records store orders from the state wholesaler, not consumer purchases.** Prices are what stores pay, not shelf prices. All dollars are nominal.

## Workflow

### Who did what

- **The author** set and steered the questions, challenged early readings, ran every query in the BigQuery console and exported the results.
- **Claude Code** helped write queries 02-09. Queries 02-08 were tested on synthetic data in DuckDB before each BigQuery run; 09, a simple store list, was only syntax-checked. Its working environment had no BigQuery project.
- **A separate Claude Code reviewer agent** checked claims against the exported CSVs. It had no BigQuery access, so it could not rerun queries on the source data.

Four agent roles were defined: [analyst](.claude/agents/analyst.md), [reviewer](.claude/agents/reviewer.md), [designer](.claude/agents/designer.md) and [writer](.claude/agents/writer.md). In practice, queries 02-09 were written in the main Claude Code session, not by the analyst agent.

The loop for queries 02-08 was: question, SQL, synthetic test, BigQuery run by the author, CSV export. Review followed in two rounds, plus a check of the figures that changed when query 08 was rerun.

### How each question led to the next query

| Step | Question | Work | What came back | What it led to |
|---|---|---|---|---|
| 1 | What stands out by channel? | Two exploratory queries, 01a and 01b | Sales rose much faster than liters; grocery lost share; convenience grew | The first reading was "growth came mostly from dollars per liter" |
| 2 | Was that inflation or a move to pricier products, and how much of each? (raised by the author) | [02](sql/02_price_vs_mix.sql): year-over-year Tornqvist price index | Same-item price explained about a quarter of the rise over the full period | Mix mattered more, but the query could not say what kind of mix |
| 3 | Is Hy-Vee gaining or losing? (raised by the author) | [03](sql/03_hyvee_like_for_like.sql): LFL by store group | Hy-Vee's share of sales fell | Several explanations looked plausible |
| 4 | Do the explanations hold? | [Review round 1](reviews/2026-12-26_queries_02_03.md) | Arithmetic passed; three explanations were rejected | Direct tests in queries 04-07 |
| 5 | Did stores move to pricier products? | [04](sql/04_premium_tiers.sql): fixed 2019 price tiers. [05](sql/05_new_vs_dropped_items.sql): new vs dropped items | A move out of the cheapest tier, mostly into the middle | A more specific claim than "premiumization" |
| 6 | Does one very large store distort Hy-Vee? Is the data sound? | [06](sql/06_hyvee_lfl_checks.sql): Hy-Vee without store #3 BDI. [07](sql/07_data_checks.sql): duplicates, renames, year-end | Hy-Vee's LFL decline was larger without that store; no duplicate invoice line IDs | Both Hy-Vee versions are reported |
| 7 | Did channels grow through new stores or LFL? | [08](sql/08_channel_like_for_like.sql): documented channel rules, one channel per store, plus LFL | Replaced the first channel table | [Review round 2](reviews/2026-12-27_queries_04_08.md) |
| 8 | Do the channel rules work on every store? | [09](sql/09_store_names.sql): all 3,080 store names | 71 stores now named Maverik were unclassified, along with smaller chains | Rules fixed, 08 rerun, figures updated and [reviewed again](reviews/2026-12-27_query_08_rerun.md) |

### Why the channel table was rebuilt

The SQL behind 01a was not kept, and 01a counted 74 more stores in 2025 than the later queries. Its channel rules could not be checked, so query 08 started again with one channel per store, based on the store's latest name.

The new rules were first tested against the 500 store names in 01b. That test caught liquor stores with "Stop" or "Quick" in their names, and stores in the town of Spirit Lake, landing in the wrong channel. Total sales and liters in 03, 06, 08 and 01a agree in every year. That shows no sales were lost or double counted, not that the channel rules are right.

### Why query 08 was run again

The first check covered only the 500 largest names. Query 09 then listed all 3,080 stores. It showed that 71 stores now named Maverik were unclassified. Kum & Go's owner [began renaming its Iowa stores to Maverik in 2025](https://www.cspdailynews.com/company-news/maverik-starts-rebranding-kum-go-locations-iowa-nebraska). Because a store's latest name sets its channel for every year, one missed rename lowered convenience in all ten years. With the rules fixed, the unclassified share fell from 7.0-9.4% of yearly sales to 3.2-5.2%, and the 2016 convenience share rose from 8.3% to 10.0%.

### How review changed the conclusions

| Early claim | Review outcome | What this project says now |
|---|---|---|
| Premiumization explains the rise in dollars per liter | Rejected: mix is a residual that includes new, dropped and relisted items | 750ml orders moved out of the cheapest tier, mostly into the middle, not into luxury |
| Hy-Vee caused about 60% of grocery's lost share | Rejected: Hy-Vee's part of the loss matched its size | Hy-Vee food stores and other grocers lost share at a similar rate |
| Hy-Vee's problem was not weaker LFL | Rejected | Hy-Vee food stores trailed non-Hy-Vee stores on LFL sales from 2021 to 2025 |
| Convenience growth was half expansion, half LFL | Rejected: LFL covers only part of the channel and favors larger, steadier stores | Store count more than doubled; since 2021, LFL liters fell. This is closer to the author's "growth through expansion" view |
| Premiumization stalled | Rejected | 750ml dollars per liter levelled off after 2023, but the cheapest tier's share kept slipping |
| Renamed stores explain the jump in "Other" in 01a | Partly supported: stores renamed during 2025 were probably counted twice. The 71 Maverik stores could account for about half of the 131-store jump | 01a is not used for findings |

## Key findings

**Overall.** From 2016 to 2025, sales rose 42% and liters rose 9%. Dollars per liter went from $14.75 to $19.15.

> **Under review:** minis (100ml or less) may be multi-packs recorded as one bottle from 2019 on. That would overstate dollars per liter and understate liters. It affects the figures above, the price vs mix split and its timing, and every liters figure by channel. Without minis, dollars per liter rose 21%, from $14.75 to $17.88. Query 11 tests this.

**Price vs mix**
- Same-item price accounted for about 25% of the 2016-2025 rise in dollars per liter. Shifts among continuing items and sizes accounted for 38%, and the net effect of items entering and leaving for 37%.
- Timing matters. Price accounted for 8% of the rise in 2019-2021 and 53% in 2021-2023. Only 2023 was clearly price-led.
- In 750ml bottles, the cheapest 2019-price tier fell from 49.6% to 29.0% of liters. Among items sold in 2019, it fell from 52.1% to 36.7%.

**Channels**
- Grocery fell from 41.3% to 34.6% of sales. Hy-Vee food stores are about 70% of the channel and account for about two-thirds of the lost points, so they lost share at a similar rate to other grocers.
- Convenience and gas rose from 10.0% to 17.9% of sales. Stores +107%, sales +154%, sales per store +23%. Chained LFL sales rose 56.8% and LFL liters 6.9%, but LFL covers only 65-78% of channel sales.
- Since 2021, convenience and gas stores rose 17% while total liters were about flat (-0.9%). LFL liters fell 9.4%, with declines in 2022 (-5.1%) and 2025 (-6.1%).
- Drug: liters -63%, sales -44%, while stores went from 95 to 86. Hy-Vee drugstores are counted in Grocery.
- In 2025, LFL sales and liters fell in every channel. November 2025 was unusually low (see Limitations).

**Hy-Vee, 2021-2025**
- LFL sales fell 9.5% at Hy-Vee food stores, or 12.1% without store #3 BDI, against 5.4% at all non-Hy-Vee stores.
- The gap arose in 2022-2023. In 2024-2025 Hy-Vee did slightly better.

## Limitations

- **Orders, not consumption.** Orders can move for reasons other than consumer demand.
- **Descriptive only.** The results show what changed, not what caused it.
- **Inflation.** Results are nominal. TODO: compare same-item price with an official CPI series. No CPI figure is given because an official source has not been checked.
- **Delivery apps.** Iowa allowed [third-party alcohol delivery from July 1, 2021](https://revenue.iowa.gov/bulletin/2021-07-01/third-party-delivery-alcoholic-beverages). Store orders do not show how the consumer bought, so this data cannot measure the effect. Two delivery-only sellers, GoPuff and DashMart, appear by name; their orders total about $0.8 million over the period.
- **Channel rules.** Channels come from keywords in each store's latest name, not its format at the time. The rules were tested on all 3,080 store names, but some stores remain unclassified because their names do not show a format. The largest is Another Round in DeWitt ($28.9 million). Some look like convenience stores, so convenience is probably still slightly understated. Unclassified stores are 3.2-5.2% of sales, higher in later years.
- **Hy-Vee grouping.** Query 03 groups Hy-Vee stores by a different name rule from query 08. One large West Des Moines store ($22 million) is Wine & Spirits in 03 and Grocery in 08.
- **Store counts.** These are store numbers that ordered during the year. A site that changed owner may appear under two numbers.
- **LFL.** LFL stores ordered in all 12 months of both years. The set changes each year and excludes closing stores, so chained LFL is not a fixed panel.
- **Price tiers.** Query 04 covers 750ml bottles only. Tiers hold equal numbers of items, not equal volume.
- **Minis.** Bottles of 100ml or less may be multi-packs recorded as one bottle. This would understate liters and overstate dollars per liter, mainly from 2019.
- **New items.** An item is an item number plus bottle size, so a relisted product counts as new. Entry counts only in an item's first year.
- **2025 data.** Orders run through December 31 with no obvious year-end gap, but completeness is unverified. November liters were 11.8% below November 2024.

## How to reproduce

1. Open the BigQuery console with a Google Cloud project selected.
2. Run each file in `sql/`, from `02` to `11`. Check the estimated bytes before each run.
3. Export each result as CSV to `results/`, using the same file name as the query.
4. Check that total sales and liters by year agree across 03, 06, 08 and 10.

Results may differ if the public table has been updated. TODO: record the date the queries were run.

Not reproducible: `01a_channel_by_year.csv` and `01b_top_stores.csv`. Their SQL was not kept. They remain only as exploratory inputs, and no finding relies on them. The synthetic test scripts are not included either.

## Repository map

| Path | Contents |
|---|---|
| [`sql/`](sql/) | Queries 02-10, one question per file. 09 is a store-name list for testing the channel rules. 10 covers bottle sizes. 11, a check on how minis are recorded, has not been run yet |
| [`results/`](results/) | CSV exports from BigQuery |
| [`reviews/`](reviews/) | Condensed review notes; the later file replaces the earlier one where they differ |
| [`.claude/agents/`](.claude/agents/) | Agent role definitions |
| [`SKILL.md`](SKILL.md) | Reusable version of this workflow |
