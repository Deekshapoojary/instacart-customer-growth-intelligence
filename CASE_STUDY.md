# Instacart | Customer engagement and cross-selling

*Independent portfolio project using historical Instacart grocery orders. No affiliation with Instacart.*

## 1. Executive summary

**Which shoppers should receive reorder prompts, and which products merit a place beside an item already in the cart?** I used 3.21 million prior orders to identify customer groups and evaluate product associations, then built a six-page Power BI report to explore both decisions.

High Engagement customers represented **20.69% of customers and 54.34% of prior orders**. The most frequent pair, Bag of Organic Bananas and Organic Hass Avocado, appeared in **62,341 baskets**. The direction matters for merchandising. Of baskets containing the avocado, 29.19% included the bananas. In reverse, the share was 16.43%.

I recommend testing personalized reordering and a directional cart recommendation. The analysis establishes historical baselines. No campaigns were run or incremental gains measured.

## 2. Business problem and objectives

Order volume alone cannot distinguish a shopper who frequently tries new products from one who returns occasionally for familiar items. Likewise, two popular products can appear together often by chance. The objectives were to identify repeat purchasing patterns, separate product reach from affinity, and give a commercial team a way to choose audiences and evaluate candidate recommendations.

## 3. Dataset overview and scale

The [six raw CSVs](data/raw/) describe orders, item lines and a product hierarchy. Each customer has a history of prior orders and one final train or test order.

| Population | Verified scale | Analytical use |
|---|---:|---|
| Customers | 206,209 | One behavioral profile per user |
| All order headers | 3,421,083 | Ordering times, frequency and intervals |
| Prior orders | 3,214,874 | Basket sizes, customer features and pair denominators |
| Prior item lines | 32,434,489 | Product purchases and repeat flags |
| Train orders | 131,209 with 1,384,617 lines | Validation against prior history |
| Test orders | 75,000 | Headers only |
| Catalog | 49,688 products, 134 aisles, 21 departments | Product and category comparisons |

An item line records a product in an order. It does not measure units purchased or spend. Restricting behavioral features to prior orders keeps the final order out of each customer’s history.

## 4. Technology stack

MySQL supported relational checks and window queries. Python in Jupyter used pandas and NumPy for preparation, Matplotlib and Seaborn for exploration, and standard-library combinations and counters for pair enumeration. Power Query imported the exports into Power BI. DAX supplied interactive measures and parameters. The PBIP project exposes report definitions as JSON and the semantic model as TMDL.

## 5. End-to-end analytical workflow

1. [Audit the raw files](notebooks/01_instacart_data_understanding.ipynb) and preserve product IDs while cleaning labels.
2. [Explore order and item distributions](notebooks/02_instacart_eda.ipynb) and compare alternative groupings in [SQL](data/raw/).
3. Build [basket associations](notebooks/03_market_basket_analysis.ipynb) and [customer profiles](notebooks/04_customer_segmentation.ipynb) separately from prior history.
4. [Prepare reporting tables](notebooks/05_powerbi_data_preparation.ipynb), connect the [Power BI project](Powerbi/Instacart.pbip) and reconcile the report with [source exports](outputs/).

CSV exports are generated locally. Links to findings point to the notebooks that create them.

## 6. Data quality and preprocessing

The audit checked missing values, duplicate keys, foreign keys, hour and day ranges, order sequences and cart positions. It compared prior reorder flags with each user’s first purchase of a product and checked train items against prior user-product combinations.

- **Missing intervals.** All 206,209 blank gaps belong to first orders. Keeping them blank avoids introducing artificial zero-day returns.
- **Catalog quality.** The [cleaned catalog](notebooks/01_instacart_data_understanding.ipynb) retains all 49,688 IDs. Whitespace was trimmed and repeated spaces collapsed. Flags identify 1,258 products assigned to both missing categories and one name with an encoding issue. Similar names alone were insufficient grounds to merge IDs.
- **Basket coverage.** A left join preserves every order header. Only prior orders have basket sizes in the reporting fact. Treating the other 206,209 rows as empty baskets would depress the mean.

## 7. Exploratory data analysis

| Question | Observed result | Interpretation |
|---|---|---|
| When did orders concentrate? | [Day codes 0 and 1](notebooks/02_instacart_eda.ipynb) accounted for 600,905 and 587,478 orders, or 34.74% combined. The busiest hour was 10:00–10:59 with 288,418 orders. | The largest single day-hour cell was day 1 at 10:00 with 55,671 orders, even though day 0 led overall. |
| What was a typical basket? | [Prior baskets](notebooks/02_instacart_eda.ipynb) averaged 10.09 products. The median was 8 and the mode was 5. | Larger baskets pull the mean above the midpoint. |
| How often did customers order? | The median was [10 orders including the final order](notebooks/02_instacart_eda.ipynb). The median [recorded interval](notebooks/02_instacart_eda.ipynb) was 7 days. | An interval distribution gives frequent shoppers more weight. The median of customer-level mean prior gaps was 14.5 days. |
| Which products drove volume? | [Banana](notebooks/02_instacart_eda.ipynb) led with 472,565 prior purchases. [Produce](notebooks/02_instacart_eda.ipynb) accounted for 9,479,291 lines, or 29.23%. | Popular products provide a broad audience, but popularity also increases chance co-occurrence. |

## 8. SQL analytical methodology

The [MySQL import script](data/raw/importing%20large%20data.sql) loads delimited files, converts blank fields and Boolean flags, and checks table counts. The [first practice script](data/raw/instacart%20practice%20%2001.sql) uses `DENSE_RANK` to preserve ties among aisles within departments and `LAG` to compare adjacent hourly totals. The [second](data/raw/instacart%20practice%20%2002.sql) explores catalog shares and frequency bands.

The [advanced analysis](data/raw/instacart%20advance%20business%20analysis%2001.sql) groups products by order before joining to customer frequency bands of 3–9, 10–19 and 20+ prior orders. This prevents larger baskets from inflating order counts. Dividing summed repeat lines by summed lines measures the item-weighted reorder rate. The SQL bands answer a frequency question. The dashboard uses the more detailed rules below.

## 9. Customer segmentation methodology

The [segmentation notebook](notebooks/04_customer_segmentation.ipynb) calculates prior order count, mean nonblank gap, average basket size, share of item lines reordered and most purchased department. Only the first two and reorder share determine membership. The rules use rounded distribution cutoffs so an analyst can explain individual assignments. Nineteen orders and 59.57% reorder share approximate the upper quartiles. A 9.42-day gap approximates the lower quartile.

Apply the rules in order, removing customers already assigned.

| Segment | Entry rule | Customers | Share | Prior orders |
|---|---|---:|---:|---:|
| High Engagement | ≥19 orders and either gap ≤9.42 days or reorder share ≥59.57% | 42,655 | 20.69% | 1,747,063 |
| Promising / Emerging | Gap ≤9.42 days and either 5–8 orders or 3–4 orders with reorder share ≥59.57% | 6,740 | 3.27% | 42,249 |
| Regular | ≥9 orders and either gap ≤14.5 days or reorder share ≥42.86% | 54,489 | 26.42% | 829,780 |
| Low / Other Historical Engagement | All remaining customers | 102,325 | 49.62% | 595,782 |

Within the last group, **2,993 Infrequent Repeat Buyers** met the 59.57% reorder threshold. This overlapping subgroup represents 1.45% of all customers and stays inside the parent total. [Customer-level export](notebooks/04_customer_segmentation.ipynb)

## 10. Market basket analysis — support, confidence and lift

The [basket notebook](notebooks/03_market_basket_analysis.ipynb) groups product IDs by prior order, sorts each list and counts unordered two-product combinations once per basket. It retains pairs with at least 1,000 co-orders to limit sparse associations. This full-history calculation supersedes the exploratory sample.

For A = Bag of Organic Bananas and B = Organic Hass Avocado, the [exported pair](notebooks/03_market_basket_analysis.ipynb) can be reconstructed from the product counts.

| Metric | Calculation | Decision it informs |
|---|---|---|
| Support | 62,341 / 3,214,874 = **1.94%** | How common is the combination across all baskets? |
| Confidence A → B | 62,341 / 379,450 = **16.43%** | How often did banana-bag baskets include the avocado? |
| Confidence B → A | 62,341 / 213,584 = **29.19%** | How often did avocado baskets include the banana bag? |
| Lift | (62,341 / 379,450) / (213,584 / 3,214,874) = **2.47×** | How much more often did the pair occur than expected under independence? |

Lift is symmetric. Confidence depends on the anchor. Neither reveals which product entered the cart first.

## 11. Power BI model and dashboard architecture

The [15-table import model](Powerbi/Instacart.SemanticModel/definition/tables/) uses [three relationships](Powerbi/Instacart.SemanticModel/definition/relationships.tmdl). The customer dimension filters both [order headers](notebooks/05_powerbi_data_preparation.ipynb) and [customer-product totals](notebooks/05_powerbi_data_preparation.ipynb) by user ID. The [product dimension](notebooks/05_powerbi_data_preparation.ipynb) filters only the latter by product ID. Aggregating to 13,307,953 customer-product rows preserves purchase and reorder counts while reducing model size. Product filters cannot directly identify individual orders in this design.

[Core DAX measures](Powerbi/Instacart.SemanticModel/definition/tables/_Measures.tmdl) distinguish all orders from prior orders, divide reorder counts by purchases and remove the segment filter when calculating segment order share. The eligible reorder measure requires **more than 1,000 purchases**. A field parameter switches volume and reorder rate, and Top N ranges from 1 to 10.

The disconnected [basket table](Powerbi/Instacart.SemanticModel/definition/tables/Market_Basket.tmdl) contains global associations. Power Query divides exported percentage values by 100. Anchor Product matches either side, Confidence Direction selects the conditional probability, and four preset tables set inclusive minimum support, confidence, lift and co-orders. `All` maps to zero while the export’s 1,000-order floor remains. `Basket Pair Eligible` drives counts and maxima. Quartiles classify support and directional confidence.

## 12. Report walkthrough

The [report definitions](Powerbi/Instacart.Report/definition/pages/) contain five navigation pages and one hidden drill-through.

| Page | How to use it |
|---|---|
| Executive Overview | Compare total and prior order coverage, inspect peak times and contrast mean and median basket size. |
| Product Intelligence | Select a segment, metric and ranking depth to compare products, aisles and departments by volume or repeat behavior. |
| Customer Intelligence | Compare customer share with prior order share, inspect behavioral medians and select a customer in the scatterplot. |
| Cross-selling & Basket | Choose an anchor and direction, narrow the rule table with thresholds and select a pair to inspect its metrics and suggested strategy. |
| Growth Strategy | Review observed evidence alongside proposed experiments, priorities and success metrics from the [opportunity table](Powerbi/Instacart.SemanticModel/definition/tables/Growth_Opportunity.tmdl). |
| Customer Details | Drill through from Customer Intelligence to examine one user’s order sequence, gaps, baskets and purchased products. |

## 13. Key business insights

- **Repeat ordering is concentrated.** High Engagement customers placed 1,747,063 of 3,214,874 prior orders. Their median customer reorder share was 69.46%. The overall item-weighted rate was 58.97% across 19,126,536 repeat lines.
- **Slow cadence can coexist with repeat purchasing.** Infrequent Repeat Buyers had a median mean gap of 19.83 days and a median reorder share of 64.71%. A weekly reminder could arrive well before their typical return.
- **The strongest association had limited reach.** Two Oh My Yog! strawberry and blueberry varieties reached 743.90× lift in just 1,502 baskets. The banana–avocado pair reached over 41 times as many baskets. Of 11,627 retained pairs, 11,309 (97.26%) exceeded lift 1. That share describes the filtered set only.

## 14. Strategic recommendations and proposed A/B experiments

These are prospective tests. Randomize eligible customers to a persistent treatment or existing-experience control. Define the observation window and minimum detectable effect before launch, and compare outcomes by assigned group.

| Priority and audience | Treatment compared with control | Primary outcome | Guardrail |
|---|---|---|---|
| Test first · High Engagement | Surface a personalized reorder list | Repeat-order conversion | Checkout completion |
| Test first · Emerging | Offer onboarding and a reminder around the group’s 7-day median customer gap | Next-order rate | Notification opt-outs |
| Test first · Avocado in cart, banana bag absent | Suggest Bag of Organic Bananas | Banana-bag attach rate among eligible carts | Basket size and abandonment |
| Explore · Infrequent Repeat Buyers | Time a reminder to individual purchase cadence | Incremental repeat orders per assigned customer | Opt-outs |

For the wider Low / Other group, research reasons for delayed return before choosing a campaign. Historical co-occurrence includes shoppers who already bought both products, so 29.19% cannot serve as the experimental control rate.

## 15. Quality assurance and validation

I reconciled raw prior rows and repeat flags with customer-product purchase and reorder totals. Prior basket sizes also summed to 32,434,489. Reapplying the ordered rules to all 206,209 exported profiles produced **zero segment or subgroup mismatches**.

Independent counts from the rounded basket CSV reproduced all six scenarios in the [Desktop QA record](outputs/QA-results.md).

| Inclusive filters | A → B | B → A |
|---|---:|---:|
| Cleared | 11,627 | 11,627 |
| ≥2,000 co-orders | 4,081 | 4,081 |
| Also ≥10% confidence | 1,142 | 1,171 |
| Also ≥0.05% support and ≥2× lift | 686 | 525 |

The prior Desktop review covered selected filters, pair selection, drill-through and KPI formatting. See the [QA changes](outputs/QA-changes.txt) and [KPI changes](outputs/KPI-changes.txt). This documentation review inspected saved definitions and CSVs without rerunning Desktop.

### Discrepancies and verification gaps

- The [progress log](PROJECT_PROGRESS.md) now reflects the completed analysis. The previous notebook 01 column-drop error was corrected and the full code sequence reproduced the saved catalog in memory.
- Power Query uses machine-specific paths. The review used the PBIP definitions. Equivalence with the two PBIX copies, every navigation path and all slicer combinations remains unverified.

## 16. Analytical limitations

Intervals stop at 30 days, limiting interpretation of long gaps. Relative order sequences lack calendar dates for seasonality analysis. Segment membership reflects observed history and cannot establish churn or future loyalty. Pair filtering excludes rarer combinations, and rounded percentages can affect borderline eligibility. Global pair metrics cannot establish segment-specific affinities. Prices, margins and campaign exposures are unavailable, so revenue, ROI and causal effects cannot be estimated.

## 17. Future scope

Evaluate recommendations against held-out train baskets using hit rate and catalog coverage versus a popularity baseline. Test whether segment assignments remain stable when cutoffs shift. Retain product IDs and full-precision metrics in future pair exports, parameterize refresh paths and automate the reconciliations above.

## 18. Conclusion

The strongest starting points are a reorder experience for the customers behind more than half of prior orders and a cart test for a widely purchased pair. The report identifies eligible audiences and historical associations. Controlled tests would establish whether either intervention changes purchasing behavior.
