# Sales OLAP – SSAS Multidimensional Cube

A multidimensional analytical model built with **SQL Server Analysis Services (SSAS)** on top of the `sales_olap` database — cube design, dimensions, hierarchies, translations, and perspectives, with no ETL involved (the source database is pre-modeled for analysis).

## Project Overview

- **Source**: `sales_olap` SQL Server database (restored from a `.bak` backup), already structured with a fact table and conformed dimension tables.
- **SSAS Project**: `MultidimensionalProject1`, containing:
  - A **Data Source** (`Sales Olap 5.ds`) pointing at `sales_olap`
  - A **Data Source View** (`sales_olap.dsv`) with the fact and dimension tables
  - One **cube**: `sales cube`
  - Five **dimensions**: `Time Dim`, `Product Dim`, `Customer Dim`, `Salesman Dim`, `Channel Dim`

## Cube Design

**Fact table**: `dbo.[Fact Sales]`

**Measures** (as validated via MDX):
| Measure | Description |
|---|---|
| `[Measures].[Qty]` | Total quantity sold |
| `[Measures].[Qty Total Price]` | Total sales revenue |
| `[Measures].[Fact Sales Count]` | Row/transaction count |

**Dimensions & attributes**:
| Dimension | Source Table | Key Hierarchy |
|---|---|---|
| `Time Dim` | `dbo.TimeDim` | Calendar: Year → Quarter (→ Month) |
| `Product Dim` | `dbo.ProductDim` | Product Category → Product Name |
| `Customer Dim` | `dbo.CustomerDim` | Customer Name |
| `Salesman Dim` | `dbo.SalesmanDim` | Salesman Name |
| `Channel Dim` | `dbo.ChannelDim` | Geography: Country → City; Channel Name |

## Repository Structure

```
sales-olap-ssas/
├── README.md
├── sql/
│   └── 01_verify_source_database.sql   # Verifies restored tables/row counts, previews each source table
├── mdx/
│   └── mdx_validation_queries.mdx      # 13 MDX queries validating measures, hierarchies, slice/dice, and cube-vs-SQL reconciliation
└── ssas-project/
    ├── MultidimensionalProject1.dwproj       # SSAS project manifest
    └── MultidimensionalProject1.dwproj.user  # Local deployment target (server/database name)
```

## MDX Validation Coverage

`mdx/mdx_validation_queries.mdx` exercises the cube end-to-end:
1. Basic measure validation (`Qty`, `Qty Total Price`, `Fact Sales Count`)
2. Time hierarchy drill: Year → Quarter
3. Product Category breakdown
4. Top 10 customers by revenue (`TOPCOUNT`)
5. Geography hierarchy: Country → City
6. Salesman performance
7. **Slice**: single-year filter on the Time dimension
8. **Dice**: Channel × Product Category, Salesman × Year cross-tabs
9. **Reconciliation**: cube totals checked against a direct `SUM()`/`COUNT()` query on `dbo.[Fact Sales]` in SQL Server, to prove the cube matches the source

## Setup / How to Reproduce

1. Restore `sales_olap.bak` to a local SQL Server instance as `sales_olap`.
2. Run `sql/01_verify_source_database.sql` to confirm the restore and preview each dimension/fact table.
3. Open the SSAS project in SQL Server Data Tools (SSDT), and update the Data Source connection string in `MultidimensionalProject1.dwproj` / the `.ds` file if your instance name differs from `DESKTOP-UQ6FL0R`.
4. Deploy the project to your local SSAS instance (Development target is set to `localhost:2486` in the `.user` file — update this to match your instance).
5. Process all dimensions, then the cube.
6. Open the Cube Browser and run the queries in `mdx/mdx_validation_queries.mdx` one at a time to validate measures, hierarchies, translations, and perspectives.

## ⚠️ Files Still Needed Before This Repo Is Complete

Only the **project manifest** (`.dwproj`/`.dwproj.user`) was included here — these files just list *references* to the actual cube/dimension/data-source definitions, they don't contain the definitions themselves. To make this repo actually buildable/openable in SSDT, you still need to copy these in from your Visual Studio project folder (same directory as the `.dwproj` file):

- `MultidimensionalProject1.database`
- `sales cube.cube` and `sales cube.partitions`
- `Time Dim.dim`, `Product Dim.dim`, `Customer Dim.dim`, `Salesman Dim.dim`, `Channel Dim.dim`
- `Sales Olap 5.ds` (data source)
- `sales_olap.dsv` (data source view)

Also worth adding, since they're graded requirements but aren't verifiable from code alone:
- **Screenshots of Translations** — the cube browser with the language selector set to your second language (e.g. Arabic), showing dimension/attribute/measure names translated.
- **Screenshots of Perspectives** — the perspective picker in the Cube Browser showing your business-specific view (e.g. "Sales Analysis" perspective with only relevant measures/dimensions visible).
- **A screenshot of successful deployment/processing** from SSDT (green checkmarks on dimensions + cube).
- **Cube Browser screenshots** of at least one drill-down (e.g. Year → Quarter) and one slice/dice result, so the OLAP operations are visible without needing to run MDX yourself.

## Tech Stack

- **Database**: Microsoft SQL Server
- **OLAP Engine**: SQL Server Analysis Services (SSAS) — Multidimensional mode
- **Development Tool**: SQL Server Data Tools (SSDT)
- **Query Language**: MDX
