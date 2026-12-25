# Architecture and decisions

## Transaction boundaries

1. A standard Lead save enters the before-save routing Flow on create. The before trigger calls a pure scoring function using Custom Metadata. Validation rejects inconsistent qualification inputs.
2. The after-save Hot Flow looks up an existing open task before creating one. It fills a missing follow-up date. Re-entry sees an already Hot lead. The before trigger never updates its own records through DML.
3. Guided qualification runs with the screen user’s access. It updates the lead and lets the representative review Salesforce’s native conversion matches. Conversion creates or links the customer and contact and creates a deal.
4. Price book entries determine available products. Opportunity line prices drive Amount. Standard Probability and ExpectedRevenue support weighted forecasts. The before-save stage Flow recalculates risk. After-save Flows create tasks and send a bell notification. Downstream failure rolls back the triggering save.
5. Interactive metrics use user-mode queries. A scheduled Apex dispatch starts independent batches for time-sensitive scores and report snapshots. The daily reminder Flow owns reminder scheduling.

## Responsibility boundaries

| Concern | Mechanism | Reason |
|---|---|---|
| Authoritative deal values | Opportunity, product lines, forecast category | Keeps quotes and reporting on the same records |
| Derived scores | Before trigger, Custom Metadata | Single implementation for imports, UI, API and explanations |
| Record transitions | Flow | Administrators can inspect branching and actions |
| Invalid state | Validation rules | Covers UI and API writes |
| Record edits | LDS and native forms | Enforces sharing, validation and field access |
| Aggregates across records | User-mode Apex | Applies business denominators and custom period bounds |
| Analysis | Native reports, role visibility, dynamic dashboard | Supports drill-down under viewer access |

## Operational boundaries

The deployment unit is `force-app`. Regenerate `manifest/package.xml` with `node scripts/manifest.mjs` when adding or renaming metadata. The CLI submits the source together so cross-references resolve in one deployment. CI uses a dry run on trusted main pushes when configured.

The design assumes one currency, conventional seven-stage sales, one active routing user per country, and manageable data volumes. Apex target calculations read all relevant visible wins in one bounded date range. Large organizations should partition by owner and fiscal period or introduce pre-aggregation before reaching query row limits. A manager changing historical ownership changes live attribution. Lock and archive an approved finance snapshot separately if immutable history is required.
