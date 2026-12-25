# KPI definitions and reporting

## Home

All measures use records visible to the viewing user. Lead and deal measures cover all dates. Currency is the lab’s single currency. Undefined ratios display an em dash.

| KPI | Definition |
|---|---|
| All leads | Count of visible Lead records including converted |
| Hot prospects | Unconverted leads with Qualification_Level = Hot |
| Open deals | Opportunities where IsClosed is false |
| Open pipeline | Sum of Amount on open deals |
| Expected revenue | Sum of standard ExpectedRevenue on open deals. Each value uses Amount × Probability / 100 |
| Revenue won | Sum of Amount where IsWon |
| Lead conversion | 100 × converted leads / all leads |
| Win rate | 100 × won deals / all closed deals |
| Current goal | 100 × total attributed wins / total target amount for active periods containing today |

Empty sums return zero. A win is credited to the current opportunity owner if CloseDate is between both target dates inclusive. A future-dated win inside a target period counts. A target’s remaining amount is max(goal minus actual, 0). Separate overlapping periods may count the same win twice. Use one active quota per rep per day.

## Native reports

The CRM Reports folder contains summary reports scoped to all accessible records. Date ranges are all time unless a filter below narrows the set.

| Report API name | Group and filter | Measure |
|---|---|---|
| Qualification | Lead qualification, including converted | Record count |
| Sources | Lead source | Record count |
| Conversion | Lead source | Mean of 1 for converted and 0 otherwise, displayed as percent |
| Stages | Opportunity stage, including closed | Count and sum of Amount |
| Funnel | Stage, open | Sum of Amount |
| Owners | Opportunity owner | Count and sum of Amount |
| Revenue | Calendar CloseDate month, won | Sum of Amount |
| Expected | Stage, open | Sum of ExpectedRevenue |
| Losses | Loss reason, Closed Lost | Count and sum of Amount |
| Wins | Owner, closed | Mean of won indicator as percent |
| RepRevenue | Owner, won | Sum of Amount |
| Customers | Account, won | Sum of Amount |
| Targets | Representative, Status Active | Average snapshot Achievement per target with a snapshot |
| Overdue | Assigned user, due before TODAY and incomplete | Activity count |

The **Commercial Performance Dashboard** uses Funnel, Revenue, Stages (count), Qualification (count), Wins (grand total percentage), RepRevenue, Targets and Customers (top ten by revenue). Refresh the dashboard after record changes. The target widget averages individual percentages, while Home divides the summed values and filters on today's date. Maintain Status at the period boundary. The underlying report shows Snapshot Date. Run TargetSnapshot before reconciling.

Reports rely on the three custom report types CRM_Lead, CRM_Opportunity and CRM_Sales_Target, plus standard activity reporting. API column tokens, especially activity fields and relationship labels, are pending validation in the actual lab. See the [runbook](DEPLOYMENT.md) for resolving a rejected reference.
