# Apex implementation

| Entry point | Execution and contract |
|---|---|
| LeadTrigger → LeadTriggerHandler.score | Before insert/update, skip converted leads, assign the two derived values directly on Trigger.new |
| LeadScoringService.evaluate | Pure in-memory scoring and criteria text. explain reads one accessible lead WITH USER_MODE |
| LeadScoreRefresh | Schedulable dispatcher and batch. Executes score refresh in scopes of 100 and dispatches TargetSnapshot in scopes of 25 |
| SalesTargetService.current | Loads active periods covering today. calculate groups periods by representative and uses one query for wins across the union date range |
| TargetSnapshot | Recomputes non-planned targets, writes sparse updates under the scheduler’s user permissions |
| SalesDashboardController | overview aggregates leads and opportunities, pipeline paginates by ID, products retrieves up to 100 lines |
| SalesInteractionController | Reads tasks, events and interactions by typed record ID. Unsupported IDs return an empty result |

## Changing the score

In Setup → Custom Metadata Types → Scoring Rule → Manage Records, edit Points for the seven evidence records. Threshold on Budget is currency units. RecentContact is elapsed calendar days. Warm and Hot contain the two thresholds. Keep nonnegative weights, 0 < Warm < Hot ≤ 100 and all nine record names intact. Deploy changes from `customMetadata` for reproducibility. Update boundary assertions if changing defaults.

`getAll()` loads rules once per transaction. The evaluator uses a compiled email pattern, null tests and date bounds. It clamps results to [0,100]. Explanation and trigger call the same function. A configuration change affects subsequent evaluations. Run the batch for existing prospects.

```apex
Database.executeBatch(new LeadScoreRefresh(), 100);
Database.executeBatch(new TargetSnapshot(), 25);
```

Use Execute Anonymous as the authorized lab administrator. Monitor Setup → Apex Jobs. A failed scope rolls back. Correct invalid records, permissions or configuration and rerun. Batches update only the necessary records and use separate transactions per scope.

## Query and security discipline

Read services declare sharing and use bound variables and user-mode SOQL. Background writes use user-mode DML. Trigger assignments are intentional system maintenance of read-only values. Interactive CRUD goes through Salesforce forms. Exceptions surface to the caller or platform rather than returning a fabricated total. The controller never accepts arbitrary query fragments.

The nested target loop traverses only periods for a winning owner. Avoid overlapping active targets for the same rep. No queries or DML run per target. Native Convert handles Salesforce conversion semantics. Opportunity policy lives in Flow and validation rules, which avoids maintaining a second Apex implementation.
