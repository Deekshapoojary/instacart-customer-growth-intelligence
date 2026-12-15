# Project progress and publication checklist

**Analysis complete · Dashboard complete · Publication pending**  
Reviewed December 15, 2026. Independent portfolio analysis of historical Instacart orders.

[Overview and setup](README.md) · [Case study](CASE_STUDY.md) · [Power BI QA](outputs/QA-results.md)

## Completed work

| Stage | Deliverable and verification |
|---|---|
| Audit | [Notebook 01](notebooks/01_instacart_data_understanding.ipynb) checks six files and exports the cleaned catalog. The trailing space in the `first_purchase_order` drop was removed. All code cells executed sequentially under Python 3.12.4. The CSV write was redirected to memory and pandas confirmed equality with the existing 49,688-row catalog. |
| Exploration | [Notebook 02](notebooks/02_instacart_eda.ipynb) examines demand, repeat purchases and baskets. The 5,000-order pair sample is exploratory. |
| SQL | [Four MySQL scripts](data/raw/) cover imports, ranking, frequency comparisons and basket metrics. SQL is independent of the report refresh. |
| Associations | [Notebook 03](notebooks/03_market_basket_analysis.ipynb) counts pairs across all prior baskets. All six QA threshold scenarios were reproduced from the export. |
| Customers | [Notebook 04](notebooks/04_customer_segmentation.ipynb) produces four mutually exclusive segments and one nested subgroup. All 206,209 assignments matched the rules. |
| Reporting | [Notebook 05](notebooks/05_powerbi_data_preparation.ipynb) prepares the product dimension and two facts. [Power BI](Powerbi/Instacart.pbip) combines these with the customer and basket exports across five main pages and one drill-through. |

The earlier [QA review](outputs/QA-results.md) records Desktop checks and coverage gaps. The publication pass preserved analytical exports, thresholds, relationships, DAX and report layouts. The recommendations remain untested hypotheses.

## Recommended GitHub tree

```text
README.md
CASE_STUDY.md
PROJECT_PROGRESS.md
.gitignore
requirements.txt
data/raw/                         four SQL files
notebooks/                        01–05, cleared cell outputs
Powerbi/
  Instacart.pbip
  Instacart.Report/               report definitions and resources
  Instacart.SemanticModel/        model definitions and layout
  Instacart_Navigation_Icons/     assets and license
outputs/                          QA-results.md, QA-changes.txt, KPI-changes.txt
docs/screenshots/                 five public screenshots and an image index
```

The local folder named `publication/` is a separate snapshot with this structure. Use that folder alone as the proposed repository root. Its ignore file permits the cleaned notebooks, import SQL and portable model definitions. The working tree has extra ignore rules for the original copies. Changes made after snapshot creation must be reflected in the snapshot before release.

## Files to keep private or archive locally

- **Final local PBIX** — `Instacart_Customer_and_Growth_Intelligence.pbix` (December 15, 91.28 MiB). The older `Instacart_Customer_Growth_Intelligence.pbix` (December 9, 89.43 MiB) is an archive candidate. Both contain a DataModel. The designation follows modification times. Exact PBIX/PBIP parity has not been certified.
- **Data** — all raw, processed and exported CSVs, compressed downloads, Power BI caches and saved row-level notebook output. Redistribution permission could not be confirmed from the [competition rules](https://www.kaggle.com/competitions/instacart-market-basket-analysis/rules). Obtain the source separately using the [setup instructions](README.md#reproduce-locally).
- **Development material** — old notebooks, chart practice notebooks 06–07, EDA chart drafts, the empty scripts directory, report refinement scripts, schema checks, integrity manifests, retired visuals and all before, stage, refined and backup directories in `outputs/`. Retain the three QA files listed above.
- **Local state** — virtual environments, checkpoints, editor settings, Power BI `.pbi/` and `.platform` metadata, credentials, tokens and local connection settings. Keep these outside the snapshot.

[GitHub blocks files above 100 MiB in regular Git](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-large-files-on-github). These four files exceed that limit and are excluded.

| Local file | Bytes |
|---|---:|
| `data/raw/order_products__prior.csv` | 577,550,706 |
| `outputs/fact_customer_product.csv` | 230,522,521 |
| `outputs/fact_orders.csv` | 126,212,088 |
| `data/raw/orders.csv` | 108,968,645 |

## MySQL setup

Use a fresh, isolated MySQL 8 database for this optional exercise. The [import script](data/raw/importing%20large%20data.sql) is a sequence of interactive statements, not an idempotent migration.

1. Run the database creation and selection statements once. Configure the four `LOAD DATA LOCAL INFILE` paths to point to the three raw order files and the processed catalog. Use absolute paths with forward slashes.
2. Import `aisles.csv` and `departments.csv` separately with the MySQL Workbench import wizard before the final counts. Name the tables `aisles` and `departments`, preserve header names and use integer IDs with text labels. The script references these tables without creating them.
3. Run the table and load blocks once. Skip the global configuration statement on shared servers. Use LOCAL only with a trusted server and permitted client configuration. Compare counts with the [case study](CASE_STUDY.md).
4. Run the practice queries and advanced analysis in order. The advanced script creates a summary table and indexes. Skip creation statements for objects that already exist.

## Remaining reproducibility checks

- **Inputs and environment.** Obtain the six source files separately. Notebook 01 reproduced the saved catalog in the working environment. The full sequence has not been run from a clean install. Direct dependencies are pinned, but transitive versions can vary. Full pair enumeration can exhaust memory on smaller machines.
- **Power BI.** The public PBIP has no imported cache. Generate the five CSVs and replace the absolute placeholder paths using the [file mapping](README.md#reproduce-locally). Desktop QA covered the working project. A fresh refresh of the portable copy and exact parity with the final local PBIX remain unverified.
- **Optional SQL.** The import script requires local paths, separate aisle and department imports and a compatible MySQL configuration. Repeating load blocks can duplicate rows. See [MySQL setup](#mysql-setup).

## Pre-publication checklist

### Completed checks

- [x] Correct notebook 01 and compare its regenerated catalog with the preserved data.
- [x] Identify the latest PBIX and keep populated reports, data files, caches and backups outside the publication folder.
- [x] Review all six local captures and embed the [five public screenshots](docs/screenshots/) in the [README](README.md#executive-overview).
- [x] Keep the Customer Details image local and exclude it from Git and public documentation links. Publish it only if dataset usage permission is confirmed.
- [x] Verify relative Markdown links, image targets, filename case and section anchors.
- [x] Scan 281 files for common credential patterns, personal paths and oversized files. The largest file is 555,648 bytes. The remaining drive paths are setup examples or source placeholders.
- [x] Compare imports from all five notebooks with the [requirements](requirements.txt). All third-party imports are covered and all six pins match the working environment.

### Pending reproducibility tests

- [ ] Install the pinned dependencies in a clean Python 3.12 environment and run notebooks 01–05 against a fresh download. Compare the generated exports with the documented totals.
- [ ] Test the optional MySQL workflow on an empty database, including the two manual lookup imports.
- [ ] Repoint all five CSV sources in the portable PBIP and refresh in Power BI Desktop. Repeat the [QA scenarios](outputs/QA-results.md), including navigation, Back, anchor search and drill-through.

### Before public release

- [ ] Confirm use of branding and the five aggregate screenshots. Keep the individual drill-through capture excluded from Git and any manually prepared archives.
- [ ] Review the eventual staged diff and ignored files, rerun the sensitive-data scan and check GitHub’s rendered preview. No staging or publication was performed during this review.
