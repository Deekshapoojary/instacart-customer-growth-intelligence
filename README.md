# Instacart — Customer & Growth Intelligence

**Independent portfolio project** · Python · MySQL · Power BI · DAX

Which shoppers are good candidates for a reorder reminder? Which product pairs deserve a cart recommendation? I analyzed historical Instacart orders and built a six-page Power BI report to compare shopping habits, product demand and basket associations.

[Read the case study](CASE_STUDY.md) · [Explore the report definitions](Powerbi/Instacart.Report/definition/pages/) · [Review validation](outputs/QA-results.md)

## Executive Overview

[![Order heatmap, hourly demand and basket sizes for 3.42 million orders](docs/screenshots/01_executive_overview.png)](docs/screenshots/01_executive_overview.png)

Demand peaked at 10 a.m. The median prior basket contained 8 products, compared with an average of 10.09.

Select any screenshot to open it at full size. [Explore the other five pages](#dashboard-tour).

## Findings and proposed tests

| Observed evidence | Decision to test |
|---|---|
| **20.69%** of customers accounted for **54.34%** of prior orders. | Compare a personalized reorder list with the existing experience. Measure repeat-order conversion. |
| **2,993** Infrequent Repeat Buyers had a median reorder share of **64.71%** and a median customer purchase gap of **19.83 days**. | Time reminders to individual cadence. Track incremental repeat orders and opt-outs. |
| Bag of Organic Bananas and Organic Hass Avocado appeared together in **62,341** baskets at **2.47×** lift. | Suggest the banana bag when the avocado is present and the banana bag is absent. Measure attach rate and checkout completion. |

The tests are proposals. The historical data cannot establish incremental impact.

## Dashboard tour

### Product Intelligence

[![Product volume versus reorder share and rankings by product, department and aisle](docs/screenshots/02_product_intelligence.png)](docs/screenshots/02_product_intelligence.png)

Banana led purchase volume with 472,565 purchases. Compare volume with reorder share to identify staples for replenishment prompts.

### Customer Intelligence

[![Customer segment mix, behavioral scorecard and contribution to prior orders](docs/screenshots/03_customer_intelligence.png)](docs/screenshots/03_customer_intelligence.png)

High Engagement customers placed 54.34% of prior orders. Compare each segment’s order share with its size before prioritizing outreach.

### Cross-selling & Basket

[![Support and lift map with pair thresholds and both confidence directions](docs/screenshots/04_cross_selling.png)](docs/screenshots/04_cross_selling.png)

Screen 11,627 pairs for reach and affinity. The default view shows all qualifying pairs. Selecting a pair in Power BI reveals its directional confidence.

### Growth Strategy

[![Proposed experiments ranked by priority with evidence and success measures](docs/screenshots/05_growth_strategy.png)](docs/screenshots/05_growth_strategy.png)

Compare proposed tests by audience, evidence and success metric. For example, measure cross-selling through attach rate and basket size.

### Customer Details

Drill through from the customer scatterplot to explore how order frequency, basket size and repeat purchases inform a shopper’s segment. The public gallery omits individual order history pending confirmation of dataset usage permissions.

## From data to decisions

1. **Audit and explore.** Check keys, missing intervals and reorder history across six source files. Use pandas, NumPy, Matplotlib and Seaborn to examine demand across 49,688 products, 134 aisles and 21 departments.
2. **Compare cohorts.** Use MySQL joins, common table expressions and window functions to explore frequency bands and category rankings. Build four customer segments in Python using prior order count, purchase gaps and repeat share.
3. **Evaluate pairs.** Count unordered product pairs across 32,434,489 prior item lines. Keep pairs with at least 1,000 co-orders and compare support, directional confidence and lift. Of 11,627 pairs, 11,309 exceeded lift 1.
4. **Model and validate.** Prepare order and customer-product facts, load five CSVs through Power Query and reconcile DAX measures against the exports. See the [methodology and validation](CASE_STUDY.md) for the decision rules and denominators.

## Repository guide

| Location | Contents |
|---|---|
| [notebooks/](notebooks/) | Numbered Python workflow, 01–05 |
| [data/raw/](data/raw/) | MySQL scripts and local input location |
| [Powerbi/](Powerbi/) | PBIP entry point, report, semantic model and icon attribution |
| [outputs/](outputs/) | QA record and change lists. CSVs are generated locally. |
| [docs/screenshots/](docs/screenshots/) | Five full-resolution report screenshots |
| [PROJECT_PROGRESS.md](PROJECT_PROGRESS.md) | Completion status, file inventory and release checklist |

## Reproduce locally

The full workflow has not yet been tested on a clean machine. See the [reproducibility limits and pending tests](PROJECT_PROGRESS.md#remaining-reproducibility-checks) before running it.

**1. Obtain the inputs.** Review the [Kaggle competition rules](https://www.kaggle.com/competitions/instacart-market-basket-analysis/rules) and download the [Instacart Market Basket Analysis data](https://www.kaggle.com/competitions/instacart-market-basket-analysis/data) using your own account. Extract all nested archives. Place `orders.csv`, `order_products__prior.csv`, `order_products__train.csv`, `products.csv`, `aisles.csv` and `departments.csv` directly in `data/raw/`. No source data or populated PBIX is distributed.

**2. Set up Python 3.12** from the repository root in Windows PowerShell.

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
New-Item -ItemType Directory -Force -Path data/processed,outputs
.\.venv\Scripts\python.exe -m jupyterlab
```

**3. Run notebooks 01–05** from [notebooks/](notebooks/) in numerical order using the project kernel. Restart the kernel between notebooks to release memory. The full pair enumeration is memory intensive. Rerunning writes local exports, so use a fresh checkout when preserving earlier results.

**4. Optional SQL analysis.** Use MySQL 8 and the [import script](data/raw/importing%20large%20data.sql) after notebook 01. Follow the [SQL setup notes](PROJECT_PROGRESS.md#mysql-setup) before executing individual blocks. Power BI reads the CSVs directly.

**5. Configure Power BI Desktop on Windows.** Keep the PBIP file beside both project folders. Open the PBIP, defer refresh if prompted, and choose **Transform data**. For each query below, edit the **Source** step or the path inside `File.Contents(...)` in Advanced Editor. Replace the entire quoted path with the absolute local CSV path, for example `"D:\Projects\Instacart\outputs\fact_orders.csv"`.

| Query | File under `outputs/` |
|---|---|
| Dim_Customer | `instacart_customer_segments.csv` |
| Dim_Product | `dim_product.csv` |
| Fact_Orders | `fact_orders.csv` |
| Fact_Customer_Product | `fact_customer_product.csv` |
| Market_Basket | `instacart_market_basket.csv` |

Leave the remaining transformations intact. Select **Close & Apply**, then **Refresh**. Clear slicers and check 3,421,083 orders, 206,209 customers, 3,214,874 prior baskets and 11,627 qualifying pairs against the [QA record](outputs/QA-results.md). Keep local path edits out of commits.

## Limitations

Order intervals are capped at 30 days. There are no calendar dates, prices, margins or campaign exposures. Segments describe historical activity. Pair metrics are global, rounded and limited to frequent pairs. Neither churn nor financial returns can be inferred.

## Dataset Attribution and Usage

This project uses the Instacart Online Grocery Shopping Dataset (2017), originally released by Instacart for non-commercial use.

- [Original Instacart dataset announcement](https://tech.instacart.com/3-million-instacart-orders-open-sourced-d40d29ead6f2)
- [Kaggle competition rules](https://www.kaggle.com/competitions/basket-analysis/rules)

This independent project was developed for educational and personal portfolio purposes. It showcases analytical methodology, aggregated insights, and business intelligence capabilities.

No original datasets, individual customer records, or populated Power BI files are distributed through this repository. This project is not affiliated with or endorsed by Instacart.
