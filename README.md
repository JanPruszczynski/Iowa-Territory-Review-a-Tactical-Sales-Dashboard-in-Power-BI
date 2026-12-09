# Iowa Territory Review: a Tactical Sales Dashboard in Power BI

A four-page Power BI report for a territory sales manager, built on the Iowa Liquor Sales public dataset. It answers one tactical question: **is Diageo's Iowa business on pace to hit this year's sales target, and which products, counties and store accounts should the territory manager focus on this month?** The reader is someone who opens it at the start of the month and needs to leave with a short list: which product to push, which county to visit, which store to call.

**Tools:** BigQuery SQL · Power BI Desktop (Import mode, DAX, Power Query, HTML Content visual, SVG micro-charts, field parameter, drill-through, report-page tooltip) · Claude (Anthropic) as an AI collaborator throughout
**Dashboard type:** Tactical (one in a series of four, with analytical, operational and strategic dashboards)
**Data:** Iowa Alcoholic Beverages Division liquor sales, BigQuery public dataset `bigquery-public-data.iowa_liquor_sales.sales`, Diageo Americas only, 2 January 2023 to 30 April 2026
**Last updated:** December 2026

> **Illustrative role and target.** The territory manager and the sales target are invented for this portfolio. I am not affiliated with Diageo, and the target is not Diageo's. The sales figures are real public data.
>
> The public table is live. Every query here is bounded to 1 January 2023 to 30 April 2026, so a rebuild gives the same numbers even after Iowa publishes newer months.

---

## Contents

1. [Headline findings](#1-headline-findings)
2. [How AI was used in this project](#2-how-ai-was-used-in-this-project)
3. [Dashboard preview](#3-dashboard-preview)
4. [The business question, and what changed](#4-the-business-question-and-what-changed)
5. [Data, quality checks and cleaning](#5-data-quality-checks-and-cleaning)
6. [Definitions](#6-definitions)
7. [Design decisions](#7-design-decisions)
8. [Data model](#8-data-model)
9. [Dashboard pages and findings](#9-dashboard-pages-and-findings)
10. [Validation](#10-validation)
11. [Limitations](#11-limitations)
12. [Questions this raises for a sales team](#12-questions-this-raises-for-a-sales-team)
13. [Challenges and what went wrong](#13-challenges-and-what-went-wrong)
14. [Repository structure and how to reproduce](#14-repository-structure-and-how-to-reproduce)
15. [Appendix A: SQL](#appendix-a-sql)
16. [Appendix B: DAX](#appendix-b-dax)

---

## 1. Headline findings

All figures are for Diageo Americas in Iowa, as of 30 April 2026.

- **Diageo is $2.0M behind target after four months.** January to April 2026 sales were $25.6M against a target of $27.6M, 92.8% of target. No month reached target: January 90.0%, February 89.1%, March 95.1%, April 95.5%. The last two months were closer, but still short.
- **The rest of the year needs a swing of about 11 points.** January to April ran 4.5% below the same months of 2025. To finish 2026 on the $88.9M target, May to December must bring in $63.3M, 6.4% more than the same months of 2025.
- **Whisky is almost the whole gap.** Whisky is $1.86M behind (−15.2% against its own target), 93% of the net $2.0M gap. Five of the eight product families are behind by $2.88M together. Rum, Gift & Specialty Packs and Other are ahead by $875K. Part of Whisky's gap is a filing effect: two new flavoured Crown Royals are booked as packs (section 11).
- **Gift & Specialty Packs at +208% is a launch effect, not a trend.** The family sold $643K against a $209K target, carried by limited editions with no sales a year earlier (Don Julio 1942 FIFA World Cup 2026, Crown Royal Real Tree Camo, flavoured Crown Royal). Over the rolling 12 months the same family is up only 11.6%.
- **Five counties explain three fifths of the gap.** Polk is furthest behind at −$549K (−8.5%). Polk, Dallas, Lee, Pottawattamie and Black Hawk together are $1.18M behind, 59% of the net gap. Dallas (−33.7%) and Lee (−39.9%) fell furthest in percentage terms.
- **Diageo has more stores than a year ago but sells less to them.** In the 12 months to April 2026 sales were $85.1M, $7.7M (8.3%) less than the 12 months before. Active stores rose by 93 to 2,249, and new accounts ($1.9M) more than made up for lost ones ($1.1M), a net gain of $826K.
- **The decline comes from the stores that kept buying.** Of the 2,050 stores that bought in both periods, 1,500 bought less (−$12.68M together) and 550 bought more (+$4.16M), a net −$8.52M. Sales per active store fell from $43.0K to $37.8K (−12.1%).
- **It is a broad decline, not a few big accounts.** The ten largest store drops add up to $1.65M, about a fifth of the $7.7M fall. The largest single drop is Hy-Vee #3 / BDI / Des Moines, Diageo's biggest Iowa account (3.8% of sales): −$334K (−9.4%), two thirds of it in Tequila & Mezcal (−$224K).

---

## 2. How AI was used in this project



I used Claude (Anthropic) throughout this project, through a Claude Project and the Claude desktop app, as I did on my strategic and operational dashboards. I kept the rule I set after the operational one: I had to understand every step. Claude had to keep the SQL at my level, explain anything beyond it before using it, and give me two or three options at every decision.

**What Claude did.** Claude proposed the shortlist of datasets and dashboard framings, and wrote the profiling queries, the SQL for the three snapshot tables and the validation queries. When I asked for it, Claude ran a query review with a written query-validation skill, which found one real issue (no upper date bound on a live table, fixed before Power BI). In Power BI it was connected to the open model through the Power BI modeling tools. It wrote all 74 DAX measures and inserted them, and ran its own check queries against the model. It also built the four report pages and the tooltip page by writing the report definition files, including the 32 HTML and SVG measures that draw the headers, tiles, bullet graphs, sparklines and takeaways. Those HTML measures are the most complex code in the project and were written entirely by Claude. At the end it reviewed the dashboard as a critic and validated the whole model.

**What I did.** I chose the tactical type and the dataset, and picked Diageo after comparing it with Sazerac on the monthly totals. I set the question, the audience and the target (same month last year + 3%). I decided every cleaning rule, the rolling 12-month account window, the 60-day warning for silent stores, the colour rule, the layout and every chart option. I ran every SQL query in BigQuery myself and pasted the results back. I did the Power Query steps that tidy county and store names, set up the field parameter and the drill-through field, and checked every page in Power BI after each round of changes. Several fixes came from me looking at the pages: the "Remaining to target" tile that read like "63.3 sold out of 88.9", colouring the net churn by its sign, scroll bars that shouldn't be there, and an icon on top of a button's text.

**How the work was controlled.** Early on, Claude created eight measures without showing me the DAX first, and put them in a data table. I deleted them and set two rules for the rest of the project: every measure is shown in full and approved before it goes into the model, and every measure lives in its own 'Measures Table'. From then on that is how every one of the 74 measures was added. Every calculation measure was checked against a number from a separate BigQuery query, with the expected value written down before the check, and the text measures were read against those same numbers (section 10).

**The SQL stayed at my level.** The snapshot queries use CTEs, `ROW_NUMBER()` to keep each store's and item's latest row, `MAX()` to fill a missing county, a `CASE` mapping for product families, and `NOT EXISTS` for the orphan checks. There is no scripting with `DECLARE`, no range join, no arrays and no `COALESCE`, which were the parts that lost me on the operational dashboard.

---

## 3. Dashboard preview

| Page | Question it answers |
|---|---|
| **1. Pace** | Are we on pace for the 2026 target, and what must the rest of the year deliver? |
| **2. Gap** | Where is the gap: which product families, categories and counties? |
| **3. Accounts** | Which store accounts need attention: falling, lost, new? |
| **Store detail** (drill-through) | What is happening at one store, month by month and by family? |
| **Gap tooltip** (hover) | When did the gap open for this family, category or county? |


[Page 1: Pace]
<img width="1920" height="1080" alt="Tactical Dashboard Pace Page" src="https://github.com/user-attachments/assets/d857cb84-1e46-405c-abd1-725f5d50f3c8" />
[Page 2: Gap]
<img width="1920" height="1080" alt="Tactical Dashboard Gap Page" src="https://github.com/user-attachments/assets/bd263377-6593-4347-86e0-dabe5abe994d" />
[Page 3: Accounts]
<img width="1920" height="1080" alt="Tactical Dashboard Accounts Page" src="https://github.com/user-attachments/assets/e6e70e3f-1718-4a66-b7f0-a62b187be4bd" />
[Store detail]
<img width="1920" height="1080" alt="Tactical Dashboard Drillthrough Page" src="https://github.com/user-attachments/assets/47c93c47-f7be-469f-991d-4a9c2e6e74b6" />
[Gap tooltip]
<img width="1920" height="1080" alt="Tactical Dashboard Gap Hover Tooltip 1" src="https://github.com/user-attachments/assets/b476d61e-be44-4b8e-a5f8-fc904ef23efa" />

A PDF of the pages is in [Iowa Liquor Tactical Dashboard.pdf](https://github.com/user-attachments/files/36088410/Iowa.Liquor.Tactical.Dashboard.pdf)

**How to use it.** Pick one or more counties in the territory slicer on the left; every number, sentence and tile rewrites itself for that territory. On the Gap page, switch the table between Family, Category and County, and hover over any bar or row for its pace chart. On the Accounts page, right-click a store and choose Drill through → Store detail.

---

## 4. The business question, and what changed

> *Is Diageo's Iowa business on pace to hit this year's sales target, and which products, counties and store accounts should the territory manager focus on this month?*

Three sub-questions, one per page:

1. **Pace against target.** Year-to-date sales against target, month by month, and the growth the rest of the year needs.
2. **Where the gap is.** Variance to target by product family, category and county, and which few explain most of the shortfall.
3. **Account health.** Active stores this year against last, new and lost accounts, and the stores whose orders are falling.

What changed along the way:

1. **The vendor.** Iowa is a control state: the Alcoholic Beverages Division is the only wholesaler, and every row is an invoice line for a sale to a licensed store. That makes it possible to look at one supplier's business store by store. I compared Diageo with Sazerac on monthly totals and chose Diageo: the largest vendor in 2025 ($86.3M, 2,220 stores), one vendor name throughout, and 40 continuous months without brands jumping between vendors.
2. **The target.** I chose the same month last year + 3%, set month by month so the target follows last year's seasons. An annual figure split evenly over 12 months would have made January look terrible and March look great for no reason.
3. **What an "account" is.** About 1,900 stores buy in a typical month but 2,220 over a year, so a month is too short to call a store lost. Accounts are judged on rolling 12-month windows: the 12 months to April 2026 against the 12 months before.
4. **The design.** The strategic dashboard was built to be read; this one is built to be used. It keeps the verdict-first headers and the takeaways box, and adds bullet graphs, waterfall bridges, sparklines in tables, a territory selector that rewrites every sentence, a drill-through page and a hover tooltip. The colours follow IBCS (International Business Communication Standards): the scenario is shown by shape and fill, and colour is reserved for good and bad variances.
5. **Small territories.** The first version printed "$0.0M" for a small county. Every money amount in the text measures now switches between $M and $K, and the wording changes when only one county is selected or when a territory is ahead of target.
6. **Locking the year.** The dashboard first had a Year slicer. During final checks I found that some sentences named the wrong period for past years. A tactical dashboard is about this year, so I locked it to 2026 and hid the slicer; every page still compares with last year.

---

## 5. Data, quality checks and cleaning

### Source

`bigquery-public-data.iowa_liquor_sales.sales`, published by the Iowa Alcoholic Beverages Division. One row per invoice line: date, store, county, vendor, item, category, bottles, litres and dollars. It is a BigQuery public dataset, so nothing had to be uploaded.

Scope: vendor number '260' (Diageo Americas), 1 January 2023 to 30 April 2026 (the latest date in the data when I built this).

### Tables

Built in my own BigQuery dataset `iowa_tactical` (location US, same as the source).

| Table | Rows | Grain |
|---|---|---|
| `dim_store` | 2,496 | One row per store that bought Diageo in the window |
| `dim_item` | 522 | One row per Diageo item |
| `fact_sales` | 1,257,545 | One row per Diageo invoice line, returns included |

### What profiling showed

| Check | Result |
|---|---|
| Duplicates on `invoice_and_item_number` | None: 1,257,545 rows, 1,257,545 distinct keys |
| Dates | 2 January 2023 to 30 April 2026 |
| Nulls | Only county: 534 rows ($90,053). No nulls in store, item, category, sales or bottles |
| Returns | 1,344 lines with negative sales and bottles, −$280,313 in total (about 0.09% of sales) |
| Counties | 99 plus NULL, no spelling variants. Polk is about 23% of sales |
| Category codes | Stored as text in two formats ('1012100' and '1012100.0'). Category names are consistent (32 names) |
| Stores | No store changes county. 129 stores have two or three names over time |
| Missing counties | 22 stores, each with exactly one known county on its other rows, so every gap can be filled |
| Items with two categories | 35 items, $13.7M of sales. Most are booked under their spirit category for a few weeks and then under Temporary & Specialty Packages. Crown Royal Blackberry ran under both at once: $9.12M as Packages up to 31 December 2025 and $1.61M as Canadian Whiskies, its only category from January 2026 |

The last finding mattered most. Without a rule, Canadian Whiskies would show a fake jump in 2026 and Packages a fake drop, purely because Crown Royal Blackberry stopped being booked as Packages at the end of 2025.

### Cleaning rules

1. **Returns are kept.** Negative lines stay in, so every figure is net of returns.
2. **Category name, not code.** The two code formats are ignored. Categories are grouped into eight families with a `CASE` mapping, and anything unmatched would become 'Unmapped' (none did).
3. **Latest category and description per item,** applied to the item's whole history (`ROW_NUMBER()` by date, newest first, with the invoice line number as a tie-breaker). This moves Crown Royal Blackberry's $9.12M to Canadian Whiskies.
4. **Latest name per store,** the same way.
5. **County per store** from the store's non-null county across all vendors' rows. Each store has one county, so `MAX(county)` returns it and skips NULLs. A check confirmed no store has two counties.
6. **Fixed window,** 1 January 2023 to 30 April 2026, written as DATE literals in every query.
7. **Display tidying in Power Query:** county and store names in proper case, with fixes for O'Brien, 's, LLC, II, III, "and", BDI and Cocktails/RTD.

### Product families

| Family | Categories |
|---|---|
| Whisky | Canadian, Scotch, Straight Bourbon, Blended, Straight Rye, Single Malt Scotch, Tennessee, Single Barrel Bourbon, Irish, Corn |
| Vodka | American Vodkas, American Flavored Vodka, Imported Vodkas, Imported Flavored Vodka |
| Rum | Spiced, Flavored, White, Aged Dark |
| Tequila & Mezcal | 100% Agave Tequila, Mixto Tequila, Mezcal |
| Gin | Imported Dry Gins, American Dry Gins |
| Liqueurs & Schnapps | Cream, Imported Schnapps, Imported Cordials & Liqueurs, Coffee, Whiskey Liqueur |
| Gift & Specialty Packs | Temporary & Specialty Packages |
| Other | Cocktails/RTD, Imported Brandies, Special Order Items |

### Column mapping, source to snapshot

| Source column | Snapshot | Transformation |
|---|---|---|
| `invoice_and_item_number`, `date`, `store_number`, `item_number`, `bottles_sold`, `volume_sold_liters`, `sale_dollars` | `fact_sales` | Direct, Diageo rows in the window |
| `store_name` | `dim_store.store_name` | Latest name per store |
| `county` | `dim_store.county` | `MAX(county)` per store, all vendors' rows |
| `item_description`, `category_name` | `dim_item` | Latest per item |
| `category_name` | `dim_item.category_family` | `CASE` mapping to 8 families |
| `category`, `vendor_name`, `city`, `zip_code`, `store_location`, prices, pack sizes | dropped | Not needed |

---

## 6. Definitions

| Term | Definition |
|---|---|
| **Net sales** | `sale_dollars` summed, returns included. These are Diageo's sales to stores through the state wholesaler, not consumer sales |
| **Sales target** | Net sales in the same dates one year earlier × 1.03 |
| **Target to date** | The target counted only up to 30 April 2026, the last date with sales |
| **Variance to target** | Net sales − target to date. Negative means behind |
| **Target achievement** | Net sales ÷ target to date |
| **Full-year target** | The target for all of 2026: $88.9M |
| **Remaining to target** | Full-year target − sales so far this year |
| **Required growth, rest of year** | Remaining to target ÷ sales in May to December 2025 − 1 |
| **Required path** | Sales so far plus each later month of 2025 grown by the required growth; the dashed line on the Pace chart |
| **Rolling 12 months (R12M)** | 1 May 2025 to 30 April 2026. The prior window is 1 May 2024 to 30 April 2025 |
| **Active account** | A store with at least one purchase line (sales above $0) in the window |
| **New / Lost account** | Bought in the latest window but not the prior one / in the prior window but not the latest |
| **Falling / Growing account** | Bought in both windows, with lower / equal or higher sales in the latest one |
| **Retained accounts' change** | Sales change of the stores that bought in both windows |
| **Net churn** | New accounts' sales − lost accounts' sales from the prior window |
| **Days since last order** | Days from a store's last purchase to 30 April 2026 (the data cut-off, not today). Above 60 days the tile turns amber |
| **Territory** | The counties selected in the slicer; All Iowa when none is |

---

## 7. Design decisions

| Decision | Reasoning |
|---|---|
| Target = same month last year + 3% | Follows last year's seasons. A flat monthly target would call every January a disaster |
| Year locked to 2026 | It is a tactical tool for the current year. Every page already compares with last year. Unlocking past years would have needed four more text measures rewritten for finished years |
| Rolling 12-month windows for accounts | A month is too short to call a store lost or new; a calendar year would not be comparable until December |
| Verdict sentence under every page title | The manager reads the answer first, then the evidence |
| Every sentence and tile built from measures | The text always matches the numbers and rewrites itself for any territory |
| $M or $K chosen per amount | A county with $90K of sales would otherwise read "$0.1M" |
| IBCS-style colours on a dark theme | Actual is solid white, target is a thin grey line or tick, last year is solid grey. Red and green appear only on variances, amber only for a warning. Pills always carry words, never colour alone |
| Bullet graphs in tables | Actual against target in one row, without a separate chart per month |
| Waterfall on the Gap page | Shows how each family adds up to the net gap, with the families ahead offsetting part of it |
| Full account bridge on the Accounts page, axis starting above zero | Shows prior 12 months → lost → new → retained change → latest 12 months. On a zero-based axis the changes were slivers, so the axis start comes from a measure (one bridge span below the lowest level) and the subtitle says so |
| Separate Falling and Lost tables, no status pill | The table title already says the status; the space goes to a 24-month sparkline |
| Field parameter on the Gap table | One table switches between Family, Category and County |
| Report-page tooltip on the Gap page | Hovering any family, category or county shows when its gap opened |
| Drill-through instead of a fifth tab | A store page only makes sense for one store; right-click from the Accounts tables |
| Drill-through passes only the store | "Keep all filters" is off, so the store's share is of the territory picked in the slicer, not of the row's county |
| Exact dollars in tables, $M/$K elsewhere | Tables are for looking up and reconciling; tiles and charts are for the shape |

---

## 8. Data model

A star schema. All three relationships are one-to-many, single direction and active.

```
dim_date  1 ──── * fact_sales * ──── 1  dim_store
                        *
                        │
                        1
                     dim_item
```

| Table | Role |
|---|---|
| `fact_sales` | 1,257,545 invoice lines. `sale_dollars` is a Fixed decimal number so totals have no floating-point noise |
| `dim_store` | 2,496 stores: number, latest name, county, plus `County Name` (Power Query) |
| `dim_item` | 522 items: number, latest description and category, family, plus `Category` (Power Query) |
| `dim_date` | DAX calendar, 1 January 2023 to 31 December 2026, marked as the date table. Runs to December 2026 so the rest of the year can carry targets |
| `Account Bridge Steps` | Four-row DAX table for the account bridge waterfall |
| `View Gap By` | Field parameter: Family, Category, County |
| `Measures Table` | All 74 measures |

Power Query only navigates to the three BigQuery tables and adds the display columns listed in rule 7 (`powerquery/power_query_steps.m`).

**Measures** (74, every one with a description in the model; full code in [`dax/iowa_territory_review_measures.txt`](dax/iowa_territory_review_measures.txt))

| Folder | Count | What is in it |
|---|---|---|
| Sales & Target | 19 | Net sales, last year, target, variance, year to date, full-year target, remaining, required growth, required path |
| Accounts | 18 | Rolling 12-month windows, active, new and lost accounts and their sales, retained change, account status, bridge values and axis start |
| Store | 5 | Last order date, days since last order, share of territory, rank, chart month flag |
| HTML | 32 | Page headers and verdicts, 15 tiles, 4 takeaway boxes, the tooltip header, bullet graph, sparkline and status pill SVGs |

---

## 9. Dashboard pages and findings

### Page 1: Pace

Four tiles (net sales year to date with a bullet bar, variance to target, remaining to target, required growth), a cumulative chart of actual, target and the dashed required path, and a table of each month against its target.

| Month 2026 | Actual | Target | % of target |
|---|---|---|---|
| January | $5,241,063 | $5,824,446 | 90.0% |
| February | $5,625,860 | $6,316,031 | 89.1% |
| March | $8,059,681 | $8,471,871 | 95.1% |
| April | $6,658,391 | $6,972,509 | 95.5% |
| **January to April** | **$25,584,995** | **$27,584,857** | **92.8%** |

The target is not a stretch. 2025 finished $11.2M (11.5%) below its own target, so 2026 only has to beat a weak year by 3%, and it is still behind. For context, 2024 beat its target by $3.0M (+3.2%). May to December need $63.3M against $59.5M in the same months of 2025.

### Page 2: Gap

Three tiles (largest family gap, largest county gap, the five largest county shortfalls), a waterfall of the variance by family, and a bullet table that switches between family, category and county. Hovering shows the tooltip with that item's cumulative pace.

| Family | Actual | Target | Variance |
|---|---|---|---|
| Whisky | $10,344,041 | $12,200,410 | −$1,856,369 |
| Tequila & Mezcal | $3,040,500 | $3,466,524 | −$426,024 |
| Vodka | $3,152,402 | $3,517,276 | −$364,873 |
| Liqueurs & Schnapps | $1,576,545 | $1,727,228 | −$150,684 |
| Gin | $661,005 | $738,323 | −$77,318 |
| Other | $531,149 | $344,983 | +$186,167 |
| Rum | $5,636,253 | $5,381,293 | +$254,961 |
| Gift & Specialty Packs | $643,099 | $208,820 | +$434,279 |
| **Total** | **$25,584,995** | **$27,584,857** | **−$1,999,861** |

Whisky's −15.2% is the story of the page: on its own it is 93% of the net gap. By county, the largest shortfalls are Polk (−$549K), Dallas (−$266K), Lee (−$138K), Pottawattamie (−$120K) and Black Hawk (−$105K).

### Page 3: Accounts

Four tiles (active accounts, new and lost, retained accounts' sales, sales per active account), the account bridge waterfall, and two tables with a 24-month sparkline per store: falling accounts, largest drop first, and lost accounts, largest prior sales first.

| Bridge step | Amount |
|---|---|
| Prior 12 months (May 2024 to April 2025) | $92.8M |
| Lost accounts (106 stores) | −$1.1M |
| New accounts (199 stores) | +$1.9M |
| Retained accounts' change (2,050 stores) | −$8.5M |
| **Latest 12 months (May 2025 to April 2026)** | **$85.1M** |

The bridge makes the point quickly: winning and losing stores is roughly a wash, and the whole fall happens inside stores Diageo already supplies. The largest drops are spread over many stores and counties. Four of the ten largest are in Polk.

### Store detail (drill-through)

A header with the store's status, four tiles (12-month sales, last order with a 60-day warning, share of the territory and rank, largest drop by family), monthly sales against the same month a year earlier, a waterfall of the store's change by family, and a takeaways box.

Two examples from the Falling table:

- **Hy-Vee #3 / BDI / Des Moines** (Polk, #1 of 2,249 stores, 3.8% of Iowa sales): $3.2M, −$334K (−9.4%). Tequila & Mezcal fell $224K (67% of the drop), Liqueurs & Schnapps grew $27K. Sales were below the same month a year earlier in 7 of the 12 months.
- **Wall To Wall Wine and Spirits / West Des Moines** (Dallas, #8, 0.8%): $687K, −$233K (−25.3%), and no order since 3 February 2026, 86 days before the data cut-off. A large account that is falling and has also gone quiet is the kind of store this page exists to surface.

---

## 10. Validation

Every calculation measure was checked against a value calculated separately, and the expected value was written down before the check ran. The text and tile measures were then read against the same values.

**Snapshot tables in BigQuery** (`sql/04_validation_queries.sql`)

| Check | Expected | Observed |
|---|---|---|
| `dim_store` rows and distinct stores; null counties and names | 2,496 = 2,496; 0; 0 | Same |
| `dim_item` items by family | 522 in 8 families, none Unmapped | Whisky 146, Vodka 103, Gift & Specialty Packs 91, Tequila & Mezcal 65, Other 40, Liqueurs & Schnapps 32, Rum 26, Gin 19 |
| Item rule spot check | Crown Royal Blackberry → Canadian Whiskies | Same |
| `fact_sales` rows and distinct keys | 1,257,545 = 1,257,545 | Same |
| `fact_sales` total against the source | $295,549,906 | Same, exact |
| Orphan store and item keys (`NOT EXISTS`) | 0 and 0 | 0 and 0 |
| Item rule reconciliation, Canadian Whiskies | 89,022,712 + 9,154,969 − 176,097 = 98,001,584 | $98,001,583 ($1 from per-group rounding) |
| Item rule reconciliation, Temporary & Specialty Packages | 18,657,494 − 9,164,194 + 764,439 = 10,257,739 | $10,257,739 |
| Stores with more than one county across all vendors | 0 | 0 |

**Query review.** A written review of the three snapshot queries found one issue: no upper date bound on a live public table. A rebuild after Iowa published new months would have changed every number. All three queries now use a fixed window, and the checks above were re-run with the same results.

**Power BI measures**, checked as they were built (selected rows; 2026, All Iowa):

| Measure | Independent (BigQuery) | Power BI |
|---|---|---|
| Net sales, all data / 2026 | 295,549,906 / 25,584,995 | 295,549,906 / 25,584,995 |
| Sales target, full year 2026 / April 2026 | 88,888,487 / 6,972,509 | 88,888,487 / 6,972,509 |
| Variance to target, 2026 / 2025 | −1,999,861 / −11,196,620 | −1,999,861 / −11,196,619 |
| Remaining to target / rest of year last year | 63,303,492 / 59,518,088 | 63,303,491 / 59,518,087 |
| Polk: sales / full-year target | 5,949,132 / 20,215,466 | 5,949,132 / 20,215,466 |
| Variance by family (all 8) | Table above | Identical to the dollar |
| Net sales R12M / prior | 85,103,083 / 92,798,104 | 85,103,083 / 92,798,104 |
| Active / prior / new / lost accounts | 2,249 / 2,156 / 199 / 106 | Same |
| New accounts' sales / lost accounts' prior sales | 1,900,320 / 1,074,234 | Same |
| Ten largest store declines | Stores, order and amounts | Identical to the dollar |
| Store 2633: share, rank, largest family drop | 3.77%, 1 of 2,249, Tequila & Mezcal −223,625 | 3.8%, #1, −$224K |

Differences of $1 come from rounding per group in the SQL totals.

**Final validation in the model**

- All 74 measures have a description and none is in an error state.
- No duplicate keys in any table, no orphan keys, no blank dates, amounts, counties or families. Every store with sales has an account status.
- Fourteen reconciliations come out at exactly zero for All Iowa, Polk, Benton and Linn + Johnson, among them: actual − target = variance; family, county and month variances sum to the total; monthly targets sum to the full-year target; the bridge steps sum to the latest 12 months; active = falling + growing + new (2,249 = 1,500 + 550 + 199); prior active = falling + growing + lost (2,156 = 1,500 + 550 + 106); store shares sum to 100%.
- Yearly totals, family actuals and targets, and store 2633's months below last year (7 of 12) match independent BigQuery queries (Q1 to Q3 in `sql/04_validation_queries.sql`). Q4 and Q5 in the same file recompute the rolling 12-month account figures and the ten largest store declines from the table above.

**Things that look odd but are correct**

- Gift & Specialty Packs at +208%: launches in spring 2026 with no sales a year earlier (section 1).
- 22 falling stores dropped more than 90%. They are close to being lost, which is why they rank high in the Falling table.
- 11 growing stores grew more than 500% (up to +5,678%), from very small sales in the prior window.
- 46 store names belong to more than one store number, so the tables show the store number.

---

## 11. Limitations

- **The role and the target are illustrative.** Diageo's real targets are not public. Same period last year + 3% is a reasonable plan, but only an assumption.
- **These are sales to stores, not to consumers.** The data records what stores bought from the state wholesaler. A store that stocked up in March will look strong in March and weak in April even if its customers bought steadily.
- **Classification follows Iowa's categories.** Iowa files some flavoured limited releases, such as Crown Royal Salted Caramel and Chocolate, under Temporary & Specialty Packages. They count in Gift & Specialty Packs, not Whisky. Salted Caramel ($190K) and Chocolate ($100K) sold about $290K in January to April 2026 as new lines, so in Whisky they would cut its $1.86M shortfall to roughly $1.57M. Whisky's gap is overstated and the Gift & Specialty Packs surplus with it.
- **The latest-category rule rewrites history.** An item is shown under its current category for its whole life. This removes fake jumps, but the dashboard will not match a report that uses the category on each invoice.
- **"Active" is a low bar.** One purchase line above $0 makes a store active. Four of the 199 new accounts bought less than $100 in the year.
- **New and lost need 24 months of data.** With data from January 2023, the account measures are reliable for windows ending December 2024 or later. With the year locked to 2026 this does not affect the dashboard.
- **Days since last order are counted to 30 April 2026,** the end of the data, not to today.
- **Store names and counties.** Each store shows its latest name and its one county. 46 names belong to more than one store.
- **The data is a fixed snapshot to 30 April 2026.** Iowa updates the public table; a refreshed build with a later window would change the numbers.
- **The year is fixed.** The text measures are written for a year in progress. Showing a finished year would need four of them rewritten.

---

## 12. Questions this raises for a sales team

The data cannot answer these. They are what I would want to look at next.

1. **Why are loyal stores buying less?** 1,500 of 2,050 retained stores bought less. Is it price, smaller orders, more frequent smaller deliveries, or shelf space moving to competitors? Bottles and litres are in the fact table, so a price-versus-volume split is the natural next step.
2. **What is happening to whisky?** It is 93% of the gap. Is it one brand or the whole family? Canadian Whiskies, home of Crown Royal, is the largest category at $98.0M of the $295.5M in the snapshot, so it is the first place to look.
3. **Are the spring launches pulling sales forward?** The FIFA World Cup 2026 editions and new Crown Royal packs lifted January to April. Will they cannibalise the core lines later in the year?
4. **Who calls the near-lost stores?** 22 falling stores dropped more than 90%, and some large accounts, like Wall To Wall Wine and Spirits, have not ordered for months. A weekly list of "falling and silent for 60 days" would be a cheap early warning.
5. **Polk and Dallas.** Polk is the biggest gap in dollars and Dallas one of the biggest in percent. Are these the same chains, the same categories, or different stories?

---

## 13. Challenges and what went wrong

- **Measures created without review.** In the first round Claude created eight measures without showing them and put them in a data table. I deleted them and set the rule that every measure is approved first and lives in 'Measures Table'. It slowed the work down and made it much easier to follow.
- **The Polish locale.** DAX `FORMAT` on my computer printed decimal commas inside the HTML, and the "scale by a million" format code `$#,0.0,,` printed "$1,999,861.4M". Every number in a text measure is now formatted with `FORMAT(..., "en-US")` and divided explicitly.
- **Reserved words in DAX.** Variables named `LastDate`, `Status`, `Current` and `Caption` broke measures, because they clash with DAX function or keyword names. They became `AsOfDate`, `StatusLabel`, `CurrentValue` and `CaptionText`.
- **Small counties.** Testing with Benton County showed "$0.0M behind target" and a verdict saying "Whisky accounts for $8K of the $5K shortfall". Thirteen text measures got the $M/$K rule, and four Gap measures got wording for one county, for a family gap larger than the net gap, and for a territory ahead of target.
- **A tile that read the wrong way.** "Remaining to target: $63.3M / $88.9M" looked like 63.3 sold out of 88.9. I only noticed when I tried to explain it to myself. It now says "$63.3M still to sell to reach the $88.9M full-year target" with "$25.6M sold so far" in the pill.
- **Building pages as files.** Most of the report was built by writing Power BI's report definition files. Power BI does not reload them while open, so every round of changes meant save, close, edit, reopen. Some problems only showed on reopening: scroll bars, a header cut off by a scroll bar in the tooltip, labels in millions for a store that sells thousands, and a back-button icon drawn over its text.
- **Drill-through carried too much.** By default the drill-through passed the year and the row's county along with the store, so the store's monthly chart showed only four months and its share read "16.7% of Polk". Turning off "Keep all filters" fixed both.
- **The year slicer.** Late in the project I found that period labels used the data cut-off date, which is right for 2026 and wrong for past years. Rather than rewrite four text measures for finished years, I locked the dashboard to 2026, which also suits its purpose better.

---

## 14. Repository structure and how to reproduce

```
.
├── README.md
├── .gitignore                                   # keeps the data cache and local settings out
├── Iowa Liquor Tactical Dashboard.pbip          # Power BI project (open this)
├── Iowa Liquor Tactical Dashboard.Report/       # report pages and visuals
├── Iowa Liquor Tactical Dashboard.SemanticModel/  # model: tables, relationships, measures
├── Iowa Liquor Tactical Dashboard.pdf           # export of the pages
├── Iowa_Territory_Review_IBCS_Dark_theme.json   # report theme
├── data/
│   └── p10_items_with_two_categories.csv        # profiling output: the 35 items booked under two categories
├── dax/
│   └── iowa_territory_review_measures.txt       # all 74 measures with descriptions, plus the DAX tables
├── powerquery/
│   └── power_query_steps.m                      # Power Query for the three BigQuery tables
├── images/                                      # page screenshots
└── sql/
    ├── 01_dim_store.sql
    ├── 02_dim_item.sql
    ├── 03_fact_sales.sql
    └── 04_validation_queries.sql
```

**The `.pbip` does not contain the data.** Power BI keeps imported data in a cache that is not committed, so the report needs the three tables in a BigQuery project you can read. Everything below runs in the BigQuery web console and Power BI Desktop, with no command line.

1. **Create the dataset.** In the BigQuery console, create a dataset called `iowa_tactical` in your project, with location **US** (the public table is in the US).
2. **Build the snapshot tables.** In `sql/01` to `sql/04`, replace `lucky-wonder-509711-c4` with your project ID. Run `01_dim_store.sql`, `02_dim_item.sql` and `03_fact_sales.sql`, in any order. BigQuery shows how much data a query will read before you run it; these stay far inside the free 1 TB of queries a month.
3. **Validate.** Run the queries in `04_validation_queries.sql`. Each one states the result to expect, and with the fixed window the results match exactly.
4. **Open the report.** Open `Iowa Liquor Tactical Dashboard.pbip` in Power BI Desktop. The headers, tiles and takeaways use the **HTML Content** custom visual from AppSource; if Power BI asks for it, add it through "Get more visuals". In Power Query, change the project name in the first navigation step of `fact_sales`, `dim_store` and `dim_item` to your own, then refresh.
5. **Check the model.** Compare with section 10: net sales $295,549,905.84 in total and $25,584,995.39 for 2026.

To use a later window, change the end date in `01` to `03` (it appears four times); the expected values and date windows in `04` would no longer apply. The measures find the latest date on their own, but the text measures assume the year in progress is 2026; the hidden Year slicer on each page would need to point at the new year.

**Credit.** Data: Iowa Alcoholic Beverages Division, Iowa Liquor Sales, published as a BigQuery public dataset.

---

## Appendix A: SQL

The three snapshot queries and all validation queries are in the [`sql/`](sql/) folder:

- [`01_dim_store.sql`](sql/01_dim_store.sql): one row per store, latest name, county filled from all vendors' rows
- [`02_dim_item.sql`](sql/02_dim_item.sql): one row per item, latest description and category, product family
- [`03_fact_sales.sql`](sql/03_fact_sales.sql): every Diageo invoice line in the window
- [`04_validation_queries.sql`](sql/04_validation_queries.sql): snapshot checks and the final reconciliation, each with its expected result

---

## Appendix B: DAX

All 74 measures, each with its description, and the three DAX tables are in [`dax/iowa_territory_review_measures.txt`](dax/iowa_territory_review_measures.txt). The core logic is below.

<details>
<summary>Target, pace and the rest of the year</summary>

```dax
// Sales target = Net Sales LY x (1 + Target Growth %). Blank where there were no sales last year.
Sales Target =
VAR SalesLY = [Net Sales LY]
RETURN
    IF(
        NOT ISBLANK(SalesLY),
        SalesLY * (1 + [Target Growth %])
    )

// Sales Target counted only up to the Last Sales Date, so a running year is compared with the target for the dates that have actuals.
Sales Target to Date =
VAR AsOfDate = [Last Sales Date]
RETURN
    CALCULATE(
        [Sales Target],
        KEEPFILTERS(dim_date[Date] <= AsOfDate)
    )

// Target for the whole selected year, whatever months are selected.
Full Year Target =
CALCULATE(
    [Sales Target],
    REMOVEFILTERS(dim_date),
    VALUES(dim_date[Year])
)

// Sales still needed this year.
Remaining to Target =
[Full Year Target] - [Net Sales Year So Far]

// Last year's sales in the months still to come.
Rest of Year Sales LY =
VAR AsOfDate = [Last Sales Date]
RETURN
    CALCULATE(
        [Net Sales LY],
        REMOVEFILTERS(dim_date),
        VALUES(dim_date[Year]),
        dim_date[Date] > AsOfDate
    )

// Growth against last year that the remaining months need to finish on target.
Required Growth Rest of Year =
VAR Ratio = DIVIDE([Remaining to Target], [Rest of Year Sales LY])
RETURN
    IF(NOT ISBLANK(Ratio), Ratio - 1)
```

</details>

<details>
<summary>Accounts on rolling 12-month windows</summary>

```dax
// Last day of the account window: the end of the selected period or the last sale, whichever is earlier.
Account Window End =
VAR SelectedEnd = MAX(dim_date[Date])
VAR AsOfDate = [Last Sales Date]
RETURN
    MIN(SelectedEnd, AsOfDate)

// Stores with at least one purchase line in the latest window but none in the prior window.
New Accounts =
VAR WindowEnd = [Account Window End]
VAR WindowStart = EDATE(WindowEnd, -12) + 1
VAR PriorEnd = EDATE(WindowEnd, -12)
VAR PriorStart = EDATE(PriorEnd, -12) + 1
VAR CurrentStores =
    CALCULATETABLE(
        VALUES(fact_sales[store_number]),
        REMOVEFILTERS(dim_date),
        DATESBETWEEN(dim_date[Date], WindowStart, WindowEnd),
        fact_sales[sale_dollars] > 0
    )
VAR PriorStores =
    CALCULATETABLE(
        VALUES(fact_sales[store_number]),
        REMOVEFILTERS(dim_date),
        DATESBETWEEN(dim_date[Date], PriorStart, PriorEnd),
        fact_sales[sale_dollars] > 0
    )
RETURN
    COUNTROWS(EXCEPT(CurrentStores, PriorStores))

// Status of one store: Growing or Falling (bought in both windows), New or Lost. Blank on totals.
Account Status =
VAR IsCurrent = [Active Accounts] > 0
VAR IsPrior = [Active Accounts Prior] > 0
RETURN
    IF(
        HASONEVALUE(dim_store[store_number]),
        SWITCH(
            TRUE(),
            IsCurrent && IsPrior && [Account Sales Change] >= 0, "Growing",
            IsCurrent && IsPrior, "Falling",
            IsCurrent, "New",
            IsPrior, "Lost"
        )
    )
```

</details>

<details>
<summary>The money format used in every text measure</summary>

```dax
// $X.XM from $999,500 up (so nothing rounds to "$1,000K"), $XK below.
IF(
    ABS(Amount) >= 999500,
    FORMAT(Amount / 1000000, "$#,0.0", "en-US") & "M",
    FORMAT(Amount / 1000, "$#,0", "en-US") & "K"
)
```

</details>

---

## Author

**Jan Pruszczyński**, Warsaw · [LinkedIn](https://www.linkedin.com/in/jan-pruszczynski) · [GitHub](https://github.com/JanPruszczynski)
