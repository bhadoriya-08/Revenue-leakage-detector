# Revenue-leakage-detector
End-to-end MySQL &amp; Power BI dashboard detecting revenue leakage and refund leaks across order reconciliation data.
## Key Metrics (Full Dataset)
- **Total Expected Revenue:** ₹2.26M
- **Total Cash Collected:** ₹1.83M
- **Total Leakage Amount:** ₹183.82K
- **Leakage % of Revenue:** 8.15%

## Tech Stack
- **Database & Reconciliation:** MySQL Workbench (`vw_revenue_reconciliation`)
- **BI & Visualization:** Power BI Desktop, Power Query, DAX

## Dashboard Overview

### Page 1: Executive Overview (*"How Bad Is It?"*)
High-level KPIs, month and leak-type slicers, a **Money Lost by Leak Type** bar chart (excluding `Clean` orders), and a **Monthly Leakage Trend** line chart.
![Executive Overview](screenshots/executive_overview.png)

### Page 2: Action Queue (*"Go Fix This"*)
An operational table synced with Page 1 slicers, sorted descending by `loss_amount` with conditional formatting highlighting the worst revenue leaks so finance teams can act on high-priority orders first.
![Action Queue](screenshots/action_queue.png)

## Key DAX Measures
```dax
Leakage % of Revenue =
DIVIDE (
    SUM ( vw_revenue_reconciliation[loss_amount] ),
    SUM ( vw_revenue_reconciliation[expected_net] ),
    0
)
