# Dashboard plan: Iowa liquor channel strategy, 2016-2025

One lead chart and four supporting charts on one page, for Tableau Public. You build it; this file gives every setting.
All claims use wording or numbers passed in `reviews/2026-12-26_queries_02_03.md` and `reviews/2026-12-27_queries_04_08.md`. Where they differ, the later file wins.

> **Hold the lead chart's second number, charts C and D, and the Hy-Vee callout.** Query 08 is being rerun with corrected channel rules, so their numbers, titles and checklist values will change. The lead line and charts A and B are not affected.

**Headline:** The average liter Iowa stores buy costs 30% more than in 2016, and convenience stores have nearly doubled their share of sales

**Subhead:** Same-item prices account for about a quarter of the rise. The rest is a change in which items and bottle sizes stores order.

Why not "buying pricier liquor, and more of it is going through convenience stores"? A shift toward smaller bottles also raises dollars per liter, so the data does not prove "pricier liquor". "More of it" could also be read as pricier liquor moving to convenience stores, which was not tested.

## 1. Canvas and wireframe

Fixed size: **1200 x 1500 px**. Read top to bottom, left to right within each row.

```
+----------------------------------------------------------------------+
| HEADLINE (two lines)                                                 |
| Subhead                                                              |
+-------------------------------------------------+--------------------+
| LEAD  Dollars per liter, 2016-2025 (line)       | $14.75 to $19.15   |
|                                   ____----- 19.15| per liter, +30%   |
|              _______-----                       +--------------------+
| 14.75 -------                                   | 8.3% to 15.7%      |
|                                                 | convenience share  |
+-------------------------------------------------+--------------------+
| WHAT MADE UP THE RISE                                                |
+----------------------------------+-----------------------------------+
| A  Price vs size and mix         | B  750ml liters by price tier     |
|    (stacked columns by year)     |    (bars, 2016 | 2025)            |
+----------------------------------+-----------------------------------+
| WHERE STORES' ORDERS GO                                              |
+----------------------------------+-----------------------------------+
| C  Share of sales by channel     | D  Convenience: stores vs liters  |
|    (bars, 2016 | 2025)           |    (two lines, 2016 = 100)        |
+----------------------------------+-----------------------------------+
| HY-VEE CALLOUT (text)                                                |
+----------------------------------------------------------------------+
| Notes and source                                                     |
+----------------------------------------------------------------------+
```

Use **floating** objects and type these positions in the Layout pane (pixels).

| Object | Type | x | y | w | h |
|---|---|---|---|---|---|
| Headline and subhead | Text | 40 | 20 | 1120 | 90 |
| Lead | Sheet | 40 | 110 | 800 | 300 |
| Big number 1 | Text | 860 | 120 | 300 | 135 |
| Big number 2 | Text | 860 | 265 | 300 | 135 |
| Section label 1 | Text | 40 | 420 | 1120 | 30 |
| Chart A | Sheet | 40 | 450 | 550 | 390 |
| Chart B | Sheet | 610 | 450 | 550 | 390 |
| Section label 2 | Text | 40 | 850 | 1120 | 30 |
| Chart C | Sheet | 40 | 880 | 550 | 390 |
| Chart D | Sheet | 610 | 880 | 550 | 390 |
| Hy-Vee callout | Text | 40 | 1280 | 1120 | 70 |
| Notes | Text | 40 | 1360 | 1120 | 130 |

## 2. Colors and type

| Use | Hex |
|---|---|
| Convenience & gas, everywhere it appears | `#D55E00` (orange) |
| Focus color in charts A and B (same-item price; cheapest tier) | `#0072B2` (blue) |
| Grocery, Liquor & tobacco, Club, Mass & dollar, Drug | `#9A9A9A` (gray) |
| Unclassified | `#C8C8C8` (light gray) |
| Other context: size and mix (A), other tiers (B) | `#BDBDBD` |
| Store-count line (D) | `#7F7F7F` |
| Lead line and all text | `#333333` |
| Background | `#FFFFFF` |

Orange and blue stay distinct under common types of color blindness. Names and values are also labeled, so color is never the only cue.

Font: Tableau Book or Arial. Headline 22 bold, subhead 13, chart titles 13 bold, subtitles and labels 10, big numbers 26 bold, notes 9.

## 3. Data sources

Connect each file separately. **Do not join, blend or relate them**: their rows mean different things.

| Data source | One row is | Used in | Pivot? |
|---|---|---|---|
| `08_channel_like_for_like.csv` | year and channel | Lead, C, D | No |
| `02_price_vs_mix.csv` | year, 2017-2025 (change from the year before) | A | **Yes**, three effect columns |
| `04_premium_tiers.csv` | year and price tier, 750ml only | B | No |

Things to know:
- Tableau shows friendly names: `sales_share_pct` becomes **Sales Share Pct**. Formulas below use those names. If yours shows different names, use yours.
- Columns ending in `_pct` are already percents (8.25 means 8.25%). Do not use Tableau's Percentage format, which would show 825%. Use the custom format `0.0"%"`.
- `lfl_*` columns are empty for 2016 because there is no prior year. No chart here uses them. If you add one, filter Year to 2017 onward.
- `price_tier` mixes numbers and text (`1`, `2`, `3`, `4`, `not sold in 2019`). It must be a **String** (Abc).
- Do not use `01a_channel_by_year.csv` or `01b_top_stores.csv`; the reviewer rejected both for publication.

## 4. Charts

### Lead: dollars per liter
- **Title:** Stores paid $19.15 per liter in 2025, up from $14.75 in 2016
- **Subtitle:** Average across all liquor ordered, nominal dollars. It levelled off after 2023.
- **File and columns:** `08_channel_like_for_like.csv`: `year`, `sales`, `liters`
- **Calculated field** `Avg Dollars per Liter`:
```
SUM([Sales]) / SUM([Liters])
```
- **Build:** Year (discrete) on Columns; `Avg Dollars per Liter` on Rows. Mark: Line, `#333333`, with markers.
- **Filters:** none. All seven channels must stay in.
- **Sort:** Year ascending.
- **Labels:** all points, format `$0.00`, above the line.
- **Axis:** fixed 0 to 22, then hide the header. Remove gridlines. Starting at zero keeps the rise in proportion.
- **Tooltip:** `<Year>: stores paid an average of <AGG(Avg Dollars per Liter)> per liter.`

Big number text objects:
- 1, in `#333333`: **$14.75 to $19.15** / Average paid per liter, 2016 to 2025 (+30%)
- 2, in `#D55E00`: **8.3% to 15.7%** / Convenience & gas share of sales, 2016 to 2025

### Chart A: price vs size and mix
- **Title:** Same-item price accounts for about a quarter of the rise
- **Subtitle:** Yearly change in dollars per liter: **same-item price** vs **bottle size and product mix**. Only 2023 is clearly price-led.
  Color the bold words to match the bars (blue `#0072B2`; use darker gray `#7F7F7F` for the second so it is readable). This replaces a legend.
- **File and columns:** `02_price_vs_mix.csv`: `year`, `same_item_price_effect`, `bottle_size_effect`, `product_mix_effect`
- **Pivot:** on the Data Source page, Ctrl-click (Cmd-click on Mac) the three effect columns, open the menu on one, choose **Pivot**. Rename `Pivot Field Names` to **Effect Name** and `Pivot Field Values` to **Effect Value**.
- **Calculated fields**

`Component`:
```
IF CONTAINS(LOWER([Effect Name]), "price") THEN "Same-item price"
ELSE "Bottle size and product mix"
END
```
`Effect Label` (hides labels too small to fit):
```
IF ABS(SUM([Effect Value])) >= 0.85 THEN SUM([Effect Value]) END
```
- **Build:** Year (discrete) on Columns; SUM(Effect Value) on Rows; `Component` on Color; `Effect Label` on Label. Mark: Bar.
- **Filters:** none.
- **Sort:** Year ascending. Drag the Color legend items so blue sits at the bottom of the stack.
- **Labels:** format `0.0`.
- **Axis:** automatic, includes zero. Title: "Approx. % change from prior year". Keep the zero line; 2025 price dips below it.
- **Tooltip:** `<Year>: <Component> accounted for <SUM(Effect Value)> points of the change in dollars per liter.`
- **Watch for:** after the pivot, `total_change`, `dollars_per_liter` and `matched_sales_pct` repeat three times per year. Never SUM them.
- **Wording:** say "accounted for", never "drove" or "caused". Do not call the gray part "premiumization".

### Chart B: 750ml liters by price tier
- **Title:** The cheapest tier fell from 49.6% to 29.0% of 750ml liters
- **Subtitle:** Items grouped by 2019 price. Among items sold in 2019, the cheapest tier fell from 52.1% to 36.7%, mostly toward the middle tiers, not the top.
- **File and columns:** `04_premium_tiers.csv`: `year`, `price_tier`, `liters_share_pct`, `dollars_per_liter`
- **Aliases** (right-click Price Tier, Aliases):

| Value in CSV | Show as |
|---|---|
| `1` | 1 Cheapest |
| `2` | 2 Lower middle |
| `3` | 3 Upper middle |
| `4` | 4 Most expensive |
| `not sold in 2019` | Not sold in 2019 |

- **Calculated field** `Cheapest Tier` (uses the CSV value, not the alias):
```
[Price Tier] = "1"
```
- **Build:** Year (discrete), then SUM(Liters Share Pct) on Columns; Price Tier on Rows; `Cheapest Tier` on Color (True `#0072B2`, False `#BDBDBD`). Mark: Bar.
- **Filters:** Year = 2016 and 2025.
- **Sort:** manual, in the alias table's order.
- **Labels:** SUM(Liters Share Pct), format `0.0"%"`, at bar end.
- **Axis:** fixed 0 to 60, then hide the axis. Hide the Price Tier field label.
- **Tooltip** (add SUM(Dollars Per Liter) to Tooltip): `<Price Tier>, <Year>: <SUM(Liters Share Pct)> of 750ml liters, average $<SUM(Dollars Per Liter)> per liter.`
- **Watch for:** tiers hold equal numbers of items, not equal volume. "Not sold in 2019" grew the most; it averages $33.24 per liter in 2025, close to the upper middle tier.

### Chart C: share of sales by channel
- **Title:** Convenience & gas rose from 8.3% to 15.7% of sales as grocery fell from 40.3% to 34.0%
- **Subtitle:** Share of all store orders, in dollars
- **File and columns:** `08_channel_like_for_like.csv`: `year`, `channel`, `sales_share_pct`, `sales`, `stores`
- **Build:** Year (discrete), then SUM(Sales Share Pct) on Columns; Channel on Rows; Channel on Color using the table in section 2. Mark: Bar. Hide the legend; the row names do that job.
- **Filters:** Year = 2016 and 2025.
- **Sort:** manual: Grocery, Liquor & tobacco, Convenience & gas, Club, Mass & dollar, Drug, Unclassified. This is 2025 order with Unclassified last.
- **Labels:** SUM(Sales Share Pct), format `0.0"%"`, at bar end.
- **Axis:** fixed 0 to 50, then hide.
- **Tooltip** (add SUM(Sales) and SUM(Stores)): `<Channel>, <Year>: <SUM(Sales Share Pct)> of sales, $<SUM(Sales)> from <SUM(Stores)> stores.`
- **Watch for:** 2016 and 2025 are endpoints. Convenience peaked at 15.93% in 2024 and was 15.71% in 2025, so do not write "still climbing". "As" in the title means at the same time; do not say sales moved from grocery to convenience.

### Chart D: convenience stores vs liters
- **Title:** Since 2021, convenience & gas has 15% more stores but flat liters
- **Subtitle:** Index, 2016 = 100. Stores went from 459 to 1,007. Liters peaked in 2024 and fell in 2025.
- **File and columns:** `08_channel_like_for_like.csv`: `year`, `channel`, `stores`, `liters`
- **Calculated fields**

`Stores Index`:
```
SUM([Stores]) / LOOKUP(SUM([Stores]), FIRST()) * 100
```
`Liters Index`:
```
SUM([Liters]) / LOOKUP(SUM([Liters]), FIRST()) * 100
```
- **Build:** Year (discrete) on Columns; Measure Values on Rows, holding only the two index fields; Measure Names on Color (`Liters Index` `#D55E00`, `Stores Index` `#7F7F7F`). Mark: Line. For both fields, choose **Compute Using > Table (across)**.
- **Filters:** Channel = `Convenience & gas`. Do not filter Year: the index needs 2016 as its first column.
- **Sort:** Year ascending.
- **Labels:** Measure Names and Measure Values on Label, format `0`. Label > Marks to Label > Line Ends, end of line only. Alias the names to "Stores" and "Liters".
- **Axis:** fixed 80 to 230, hide header, add a constant reference line at 100 labeled "2016 = 100".
- **Tooltip** (add SUM(Stores) and SUM(Liters)): `<Year>: <SUM(Stores)> stores ordered <SUM(Liters)> liters.`

### Hy-Vee callout (text object)
> **Hy-Vee:** Grocery's share of sales fell from 40.3% to 34.0%. Hy-Vee food stores, about 71% of the channel, lost share at the same rate as other grocers.

Light gray border, no fill. Do not compare Hy-Vee with H-E-B here; no H-E-B data was analyzed.

## 5. Notes (footer text)

> Sales are orders stores placed with the state wholesaler, not consumer purchases. Dollars are nominal (not adjusted for inflation). Channels are assigned by keyword from each store's latest name, so they may not match its format in earlier years; 7.0-9.4% of yearly sales could not be classified. Hy-Vee Wine & Spirits stores count as Liquor & tobacco. Price vs mix uses log changes, which add up across years (26.1 points in total, equal to +30%); new and relisted items count as mix. Price tiers cover 750ml bottles only and are set by 2019 price. November 2025 orders were unusually low (liters down 11.8% from November 2024), so read 2025 with care.
> Source: Iowa Liquor Sales, State of Iowa, via Google BigQuery public datasets. 2016-2025.

No like-for-like (LFL) figure appears, so no LFL definition is needed. If you add one, also add: "Like-for-like compares stores that ordered in all 12 months of both years; the set changes each year and excludes closing stores."

## 6. Build steps

**Connect**
1. Copy the three CSVs in section 3 from `results/` to a folder on your computer. Do not open and re-save them in Excel.
2. Install and open Tableau Public (the free desktop app). Under Connect, choose **Text file** and open `08_channel_like_for_like.csv`.
3. Check there are 70 rows and that Channel is Abc, the rest numbers.
4. Choose **Data > New Data Source** and add `02_price_vs_mix.csv` (9 rows). Do the pivot from chart A; it becomes 27 rows.
5. Add `04_premium_tiers.csv` the same way (49 rows). If Price Tier shows `#`, click the icon and choose String.
6. On a new sheet, for each data source, right-click Year and choose **Convert to Dimension**, then **Convert to Discrete** if offered. The pill should be blue and read "Year", not "SUM(Year)".

**Make the charts**

7. Make one sheet per chart, named `Lead`, `A Price vs mix`, `B Price tiers`, `C Channel share`, `D Convenience`. Click the right data source in the Data pane before starting each one.
8. For calculated fields, use **Analysis > Create Calculated Field** and paste the formula from section 4. The box should say "The calculation is valid".
9. Set up shelves, filters, sort and colors as listed. For exact colors, click Color > Edit Colors, double-click an item and type the hex code.
10. Set number formats: right-click the pill, Format, Pane, Numbers, Custom.
11. Fix or hide axes: right-click the axis, Edit Axis for the range; untick Show Header to hide.
12. Double-click each sheet title and enter the title and subtitle. Paste the tooltip text, replacing each `<field>` using the Insert menu.
13. Remove gridlines and borders: Format > Lines and Format > Borders.
14. **Check each sheet against section 7 before moving on.**

**Assemble**

15. Create a new dashboard. Set Size to **Fixed size**, 1200 x 1500.
16. Set objects to **Floating**. Add each sheet and text object, then type its position from section 1 in the Layout pane.
17. Set each sheet to **Fit > Entire View**. Delete legends and filter controls that Tableau adds.
18. Delete the Phone layout if one appears, so phones show the same page.
19. Zoom out to 50%. The headline, orange and blue should stand out first.

**Publish**

20. Choose **File > Save to Tableau Public** and sign in. The page and its data become public, which is fine here: the source is public.
21. Open the published page, repeat the checks in section 7, and add a title, short description and source link.

## 7. Acceptance checklist

Values are copied from the CSVs. Those marked (calc) are worked out from CSV columns.

**Lead** (calc: sales / liters)

| 2016 | 2017 | 2018 | 2019 | 2020 | 2021 | 2022 | 2023 | 2024 | 2025 |
|---|---|---|---|---|---|---|---|---|---|
| 14.75 | 14.91 | 15.26 | 15.66 | 16.38 | 17.29 | 18.19 | 18.80 | 19.19 | 19.15 |

- [ ] 2017-2025 match `dollars_per_liter` in `02_price_vs_mix.csv`. If not, a channel is filtered out.

**Chart A**

| Year | Same-item price | Size and mix (calc) | `total_change` |
|---|---|---|---|
| 2017 | 0.15 | 0.92 | 1.07 |
| 2018 | 0.24 | 2.12 | 2.35 |
| 2019 | 0.20 | 2.36 | 2.56 |
| 2020 | 0.37 | 4.16 | 4.52 |
| 2021 | 0.38 | 5.03 | 5.41 |
| 2022 | 2.02 | 3.06 | 5.08 |
| 2023 | 2.37 | 0.90 | 3.27 |
| 2024 | 0.92 | 1.12 | 2.05 |
| 2025 | -0.23 | 0.06 | -0.18 |
| Sum (calc) | 6.42 | 19.73 | 26.13 |

- [ ] Price share is 6.42 / 26.13 = 24.6%, or about a quarter. Differences of 0.01 are rounding.
- [ ] Only three blue labels appear: 2.0 (2022), 2.4 (2023), 0.9 (2024).

**Chart B** (`liters_share_pct`)

| Tier | 2016 | 2025 |
|---|---|---|
| 1 | 49.55 | 28.96 |
| 2 | 28.23 | 29.31 |
| 3 | 14.46 | 16.00 |
| 4 | 2.91 | 4.64 |
| not sold in 2019 | 4.85 | 21.08 |

- [ ] The first label reads 49.6%. If it shows 49.5%, that is rounding of the already rounded 49.55; the unrounded share is 49.5504. Use format `0.00"%"` for this chart if so.
- [ ] Subtitle check (calc): 49.55 / (100 - 4.85) = 52.1%; 28.96 / (100 - 21.08) = 36.7%.

**Chart C** (`sales_share_pct`)

| Channel | 2016 | 2025 |
|---|---|---|
| Grocery | 40.27 | 34.02 |
| Liquor & tobacco | 26.74 | 27.70 |
| Convenience & gas | 8.25 | 15.71 |
| Club | 8.19 | 6.82 |
| Mass & dollar | 7.62 | 5.73 |
| Drug | 1.67 | 0.66 |
| Unclassified | 7.26 | 9.36 |

- [ ] Seven channels show, and each year adds up to 100%. Convenience 2016 should round to 8.3%.

**Chart D** (Convenience & gas)

| Year | `stores` | `liters` | Stores index (calc) | Liters index (calc) |
|---|---|---|---|---|
| 2016 | 459 | 1,662,702.83 | 100 | 100 |
| 2017 | 504 | 1,817,164.92 | 110 | 109 |
| 2018 | 594 | 2,048,983.83 | 129 | 123 |
| 2019 | 719 | 2,300,660.71 | 157 | 138 |
| 2020 | 826 | 2,771,689.22 | 180 | 167 |
| 2021 | 875 | 3,014,078.27 | 191 | 181 |
| 2022 | 930 | 3,036,671.10 | 203 | 183 |
| 2023 | 942 | 3,172,740.27 | 205 | 191 |
| 2024 | 972 | 3,222,400.23 | 212 | 194 |
| 2025 | 1,007 | 3,017,108.98 | 219 | 181 |

- [ ] End labels read Stores 219 and Liters 181. Title check (calc): 1,007 / 875 = +15%; liters +0.1%.

**Page**
- [ ] Orange appears only for Convenience & gas.
- [ ] Every title fits without being cut off, and no scrollbars show.
- [ ] No text says "drove", "caused" or "consumers bought".

## 8. Left out, and why

| Left out | Reason |
|---|---|
| Hy-Vee like-for-like decline | Needs two versions (with and without store #3 BDI) plus an LFL definition; too much for a callout. |
| Convenience LFL | Covers only 62-77% of channel sales and favors larger, steadier stores. |
| 38% / 37% split of the non-price part | Passed review, but comes from combining several files and is not a CSV column. Chart A shows the combined part. |
| Channel share for every year | 2016 vs 2025 is easier to label; four small channels would overlap as lines. |
| Drugstore decline | Small channel (0.66% of 2025 sales). It is visible in chart C. |
| Delivery apps | The data has no field that identifies delivery orders. |
| General inflation | No inflation series was analyzed. Same-item price is what stores paid for the same item. |
