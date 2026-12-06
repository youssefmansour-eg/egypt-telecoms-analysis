# Egypt: internet and broadband access, 2005-2024

A small data-analysis project on twenty years of Egyptian connectivity data, built in Excel with Power Query and cross-checked in SQL.

I wanted a question with a real answer, not a toy dataset. Egypt went from almost nobody online to most of the country online inside twenty years, and I wanted to see the shape of that change: was it steady, when did it happen, and where is it still happening.

## What is in here

| File | What it is |
| --- | --- |
| `egypt_telecoms_analysis.xlsx` | The workbook: dashboard, cleaned data, pivot summaries, the untouched API output, and the Power Query steps |
| `egypt_telecoms_writeup.pdf` | One-page writeup: the question, the method, the findings and the limits |
| `queries.sql` | Four SQL queries against the same data, each with the summary it produces |
| `egypt_clean_data.csv` | The cleaned table (one row per year) as plain CSV |
| `connectivity.csv` | The same data in long form (year, indicator, value), the shape `queries.sql` expects |

## The data

World Bank, World Development Indicators (WDI), pulled straight from the World Bank API v2. The connectivity series in WDI are compiled from ITU (International Telecommunication Union) figures.

- Six indicators for Egypt: internet users (% of population), fixed broadband subscriptions, mobile cellular subscriptions and fixed telephone subscriptions (all per 100 people), population, and secure internet servers (per 1 million people).
- Two benchmarks: world internet users (% of population) and the Middle East, North Africa, Afghanistan & Pakistan aggregate.
- WDI data last updated 11 November 2026; I downloaded it on 6 December 2026.
- The untouched API response (528 rows, blanks and years outside the window included) is kept on the `Raw_WDI` sheet, so nothing has to be taken on trust.

API call pattern (one call per indicator):

```
https://api.worldbank.org/v2/country/EGY/indicator/IT.NET.USER.ZS?format=json&per_page=300
```

Country code `WLD` for the world benchmark, `ZQ` for the region benchmark. Indicator codes used: `IT.NET.USER.ZS`, `IT.NET.BBND.P2`, `IT.CEL.SETS.P2`, `IT.MLT.MAIN.P2`, `SP.POP.TOTL`, `IT.NET.SECR.P6`.

## What I did

1. Pulled each indicator from the API as JSON and kept the raw response untouched.
2. Kept 2005-2024 and dropped rows with no value.
3. Pivoted the long table so each indicator became a column and each row became one year.
4. Added one derived column: people online in millions = internet users % / 100 x population.
5. Summarised it three ways: five-year period averages, the 2005-2024 change with average annual growth, and the gap to the world and the region.
6. Charted it on a dashboard and re-ran the same three summaries in SQL as a check.

Nothing was interpolated or filled in by hand.

## What the numbers show

- **People online went from 10.3 million to 87.0 million.** The share of the population using the internet rose from 12.8% to 74.7%, up 61.9 percentage points, while the population itself grew from 81.1 to 116.5 million.
- **The growth was not steady.** The share sat at 46.9% in 2018, 57.3% in 2019 and 71.9% in 2020, then barely moved: 72.1%, 72.2%, 74.0%, 74.7%. Almost all of the last five years of growth happened in one year.
- **Egypt crossed from behind the world to ahead of it.** It was 2.9 points below the world average in 2005 and 3.5 points above it in 2024, and 13.2 points above the Middle East, North Africa, Afghanistan & Pakistan average.
- **Access is mobile-led.** Mobile subscriptions reached 97.1 per 100 people in 2024, after peaking at 104.6 in 2013, so multiple SIMs per person are normal. Fixed broadband is still small at 11.7 per 100 people, but it is the fastest-growing line, up from 0.17 in 2005 at about 25% a year. Fixed telephone is the only line that fell, from 12.82 to 11.37 and bottoming at 6.02 in 2016.

| Indicator | 2005 | 2024 | Change | Growth per year |
| --- | --- | --- | --- | --- |
| Internet users (% of population) | 12.8 | 74.7 | +61.9 pp | 9.7% |
| People online (millions) | 10.3 | 87.0 | +76.7 M | 11.9% |
| Fixed broadband (per 100 people) | 0.17 | 11.69 | +11.52 | 24.9% |
| Mobile cellular (per 100 people) | 16.8 | 97.1 | +80.3 | 9.7% |
| Fixed telephone (per 100 people) | 12.82 | 11.37 | -1.45 | -0.6% |

## How to reproduce it

**The Excel side.** Open `egypt_telecoms_analysis.xlsx`. The `Power_Query` sheet lists every step in order, and the query at the bottom of that sheet can be pasted into Power Query's Advanced Editor to rebuild the cleaned table straight from the API. `Raw_WDI` is the untouched API output, `Clean_Data` is the result, and `Pivot_Summary` and `Dashboard` are built on top of it. Data > Refresh All re-runs the query.

**The SQL side.** Import `connectivity.csv` into SQLite (DB Browser for SQLite is free) as a table named `connectivity` with columns `year`, `indicator`, `value`, then run the queries in `queries.sql`. Each query repeats one of the summaries above, so the two routes can be compared line by line: the five-year averages, the 2005-2024 change and growth rates, the gap to the world and the region, and the largest one-year jumps. The queries use standard SQL: `CASE` to bucket years and pivot, and `LAG()` for year-on-year jumps. They were written and tested in SQLite; they run in PostgreSQL and SQL Server with small changes.

## Limits worth stating

- "Individuals using the internet" is an ITU estimate modelled from surveys and operator data. It is not a count of people.
- Subscriptions per 100 count SIM cards and lines, not people, so a figure above 100 is normal.
- Secure internet servers are only reported from 2010, and the world and region series are World Bank aggregates, not raw national data.
- The 2024 figures are the latest available at download time and may still be revised upstream.

---

Youssef Mansour, December 2026
