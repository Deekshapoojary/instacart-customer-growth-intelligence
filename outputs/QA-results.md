# Final KPI review

Power BI Desktop reopened the saved project on Executive Overview. All five main pages were inspected after the final padding adjustment at fit-to-page zoom. The 20 cards had aligned title and reference rows with no observed clipping in the tested states. Executive Overview retains its taller row. Text cards use a smaller value size for names.

## Functional checks

- Beverages returned Sparkling Water Grapefruit and 2.69M prior item lines. Clearing restored Banana and 32.43M.
- Infrequent Repeat Buyers returned 2,993 customers, 0.00% high engagement and 100.00% subgroup share. The denominator follows the current customer filters. Clearing restored 206.2K and 1.45%.
- Growth Strategy showed 20.69%, 3.27%, 1.45% and 97.26% beneath the four values.
- The six scenarios in the earlier QA table below were rerun in Desktop and independently against the source. All matched. The pair caption changed from 1,000 to 2,000 co-orders. Clearing restored 11,627 pairs. The saved B to A direction was restored.
- All 13 baseline figures below were recomputed from the CSVs and matched.
- All existing visual queries, the hidden page, filters, relationships and threshold logic were preserved. The 2.13.0 offline compatibility check did not change the declared 2.15.0 schemas. The installed Power BI parser and Desktop loaded the model.
- Not exhaustively tested across screen sizes, every product name or every filter combination. Navigation, pair selection and drill-through were not exercised again in this KPI pass. The earlier QA results below describe the prior session.

## Label measures

Added Emerging Share Label, High Engagement Count Label, High Engagement Share Label, Infrequent Repeat Share Label, Positive Lift Share Label, Purchase Gap Unit Label.

Modified Customers Label, Leading Department Label, Leading Product Label, Pair Threshold Label, Prior Orders Label, Total Order Label, prior item lines label.

[File list](KPI-changes.txt) | Pre-correction backup retained locally

---

# Instacart final QA

## Power BI Desktop checks

Opened the edited PBIP and refreshed calculated objects. The saved project defaults were preserved. Select Refresh now if Desktop prompts on a subsequent open.

| Scenario | Qualifying pairs |
|---|---:|
| All thresholds cleared | 11,627 |
| 2,000 minimum co-orders | 4,081 |
| 2,000 minimum co-orders and 10% confidence, A to B | 1,142 |
| 2,000 minimum co-orders and 10% confidence, B to A | 1,171 |
| 0.05% support, 2x lift, 2,000 co-orders, 10% confidence, A to B | 686 |
| Same thresholds, B to A | 525 |

Tested a rule selection, direction switching, anchor selection and clearing, subgroup selection and clearing, scatter drill-through and Executive Overview icon activation from Product Intelligence. The map, rule table, recommendation and qualification cards responded.

## Source-file regression checks

3,421,083 orders, 206,209 customers, 3,214,874 prior orders and 32,434,489 prior item lines. High engagement 42,655, emerging 6,740, infrequent repeat subgroup 2,993 and low / other 102,325. Qualifying pairs 11,627, positive pairs 11,309, positive share 97.26%, maximum co-orders 62,341 and maximum lift 743.90x. All 13 matched. At 1,817 co-orders the source had six exact matches and 4,718 inclusive matches. This is a regression case outside the preset choices.

## Model changes

Disconnected Minimum Support, Minimum Lift and Minimum Co-orders tables were added. Minimum Confidence now uses preset choices. Each dropdown filters Choice sorted by the numeric threshold. All maps to zero. Minimum Confidence Value retains its existing default. The direction selector determines which confidence column is compared. The subgroup display column leaves the original classification intact. Relationships and source queries were preserved.

### Market_Basket

- Modified **Selected Product A**
- Modified **Selected Product B**
- Modified **Selected Co-orders**
- Modified **Selected Support**
- Modified **Selected Lift**
- Modified **Selected Confidence**
- Modified **Anchor Product Filter**
- Modified **Minimum Confidence Filter**
- Added **Basket Pair Eligible**

### _Measures

- Modified **Qualifying Pairs**
- Modified **Positive Lift Pairs**
- Modified **Maximum Co-orders**
- Modified **Maximum Lift**
- Added **Pair Threshold Label**
- Added **Positive Pair Count Label**
- Added **Co-order Peak Label**
- Added **Lift Peak Label**

## Coverage limits

Power BI Desktop loaded the project. Microsoft Tabular Object Model parsed all 15 tables. The offline schema compatibility check used visualContainer 2.13.0 in memory because the 2.15.0 schema was unavailable. Saved schema declarations stayed at 2.15.0. The 25 icon destinations were verified from report definitions. Remaining manual checks include all individual sidebar routes and transient press colors, typed anchor search, the Back action and all combinations of customer slicers.

## Project files

- Modified Instacart.Report/definition/pages/1de9213bb850b0eec641/visuals/20b5bbfc459fd5307200/visual.json
- Modified Instacart.Report/definition/pages/1de9213bb850b0eec641/visuals/bd4366a8f55b60960bde/visual.json
- Modified Instacart.Report/definition/pages/3cca1b3c16382bec7d2c/visuals/0c9ddb7a50cc2afa14cb/visual.json
- Modified Instacart.Report/definition/pages/3cca1b3c16382bec7d2c/visuals/2d2f758d525627c42b87/visual.json
- Modified Instacart.Report/definition/pages/3cca1b3c16382bec7d2c/visuals/372955d1aeab3f65d6c1/visual.json
- Modified Instacart.Report/definition/pages/3cca1b3c16382bec7d2c/visuals/4162f12c47654c7fc7ab/visual.json
- Modified Instacart.Report/definition/pages/3cca1b3c16382bec7d2c/visuals/6ad5245a5a6514fd4a96/visual.json
- Modified Instacart.Report/definition/pages/3cca1b3c16382bec7d2c/visuals/6ba63320d3dc2b4ef5f6/visual.json
- Modified Instacart.Report/definition/pages/3cca1b3c16382bec7d2c/visuals/7f84825063748578d39f/visual.json
- Modified Instacart.Report/definition/pages/3cca1b3c16382bec7d2c/visuals/876ba082991027d40a2b/visual.json
- Modified Instacart.Report/definition/pages/3cca1b3c16382bec7d2c/visuals/9d6c2da3e512acb54b1e/visual.json
- Modified Instacart.Report/definition/pages/3cca1b3c16382bec7d2c/visuals/b1b828f8af5a7705a316/visual.json
- Modified Instacart.Report/definition/pages/3cca1b3c16382bec7d2c/visuals/da049b2a58bd9f0ed164/visual.json
- Modified Instacart.Report/definition/pages/3cca1b3c16382bec7d2c/visuals/dd802fc7b3a1c7014726/visual.json
- Modified Instacart.Report/definition/pages/3cca1b3c16382bec7d2c/visuals/ed0df09be243e91f2a80/visual.json
- Modified Instacart.Report/definition/pages/3cca1b3c16382bec7d2c/visuals/fdacf512c6638c3cae04/visual.json
- Modified Instacart.Report/definition/pages/5966eecf1c9717f7a502/visuals/524797281c7778960067/visual.json
- Modified Instacart.Report/definition/pages/5966eecf1c9717f7a502/visuals/65fbc3c2eb470aef16c7/visual.json
- Modified Instacart.Report/definition/pages/5966eecf1c9717f7a502/visuals/919c8abe4f2a983ed4c9/visual.json
- Modified Instacart.Report/definition/pages/5966eecf1c9717f7a502/visuals/9dc04d8311bb798e1d26/visual.json
- Modified Instacart.Report/definition/pages/9be58af53f03734a6ee5/visuals/0ead489982594645b09e/visual.json
- Modified Instacart.Report/definition/pages/9be58af53f03734a6ee5/visuals/11c1750f51f9aa71f4cd/visual.json
- Modified Instacart.Report/definition/pages/9be58af53f03734a6ee5/visuals/e03f85c01b93b1c7d865/visual.json
- Modified Instacart.Report/definition/pages/a80e250bdca303e43065/visuals/0f94a87f053967480c4c/visual.json
- Modified Instacart.Report/definition/pages/a80e250bdca303e43065/visuals/37ed3b989e8c471669e9/visual.json
- Modified Instacart.Report/definition/pages/a80e250bdca303e43065/visuals/c7ab073cce1edc2f1e3c/visual.json
- Modified Instacart.SemanticModel/definition/model.tmdl
- Modified Instacart.SemanticModel/definition/tables/Dim_Customer.tmdl
- Modified Instacart.SemanticModel/definition/tables/Market_Basket.tmdl
- Added Instacart.SemanticModel/definition/tables/Minimum Co-orders.tmdl
- Modified Instacart.SemanticModel/definition/tables/Minimum Confidence.tmdl
- Added Instacart.SemanticModel/definition/tables/Minimum Lift.tmdl
- Added Instacart.SemanticModel/definition/tables/Minimum Support.tmdl
- Modified Instacart.SemanticModel/definition/tables/_Measures.tmdl
- Removed Instacart.Report/definition/pages/5966eecf1c9717f7a502/visuals/043d051fcffe436e91d0/visual.json
- Removed Instacart.Report/definition/pages/5966eecf1c9717f7a502/visuals/043d051fcffe436e91d1/visual.json
- Removed Instacart.Report/definition/pages/5966eecf1c9717f7a502/visuals/043d051fcffe436e91d2/visual.json