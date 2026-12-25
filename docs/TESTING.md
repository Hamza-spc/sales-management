# Verification guide

[Current evidence](../PROJECT_STATUS.md) is separate from expected outcomes below.

## Automated checks

| Command | Scope |
|---|---|
| `npm run check` | Node source checks and direct execution of board filtering and grouping |
| `pwsh -File scripts/xml.ps1` | XML well-formedness and Salesforce namespace |
| `npm run lint` | Lightning ESLint configuration |
| `npm test` | Eight Jest cases across six exposed components. Synthetic wire inputs exist only in tests |
| `sf code-analyzer run --workspace force-app --rule-selector pmd:Recommended --severity-threshold 2` | Apex static analysis after installing code-analyzer |
| `node scripts/dev.mjs validate` | Developer Edition deployment dry run with RunLocalTests |
| `node scripts/dev.mjs test` | RunLocalTests with human-readable Apex coverage in deployed org |

LeadLifecycleTest covers classification boundaries, dates, 200-record DML, Hot import and re-entry, validation, native conversion with existing matches, batch repair and scheduling. CommercialTest covers no data, stage transitions, won and lost outcomes, invalid discounts and targets, period edges, weighted revenue, line items, activity visibility, pagination and denied access. TestDataFactory builds isolated records. Tests assume English standard picklists and a Minimum Access - Salesforce profile. If the profile is localized use a matching least-privilege profile in that test.

Collect the deployment ID, test run ID, failing methods, per-class and org-wide coverage. Aim for ≥90% project Apex coverage. Treat missing coverage as unknown. Do not equate local XML checks with a Metadata API validation.

## Flow and end-to-end acceptance

For supported record-triggered Flows use Setup → Flows → Open → View Tests → Create. Supply initial and updated inputs from this matrix. Assert decision paths and record fields. Run Debug with rollback in the lab. For cross-object actions verify committed results with a fictional record. Screen and scheduled Flows require separate debugging. Disable test email delivery in the lab.

| Scenario | Steps and expected result |
|---|---|
| Routing | Create one lead for a configured country, another for an unmapped country. Compare owners to routing rep and submitter |
| Scoring | Company, email, phone and 12,000 give 55. Add Within 30 days for 75. One High task due tomorrow. Edit notes, drop and restore budget. Exactly one open Hot task |
| Guided qualification | Launch panel. With Unknown and Qualified selected expect a validation error. Correct timeframe, add needs and notes. Save and confirm flag. Converted lead cannot start the guide |
| Conversion | First convert into a new customer. Next convert a different lab lead using existing customer and contact matches. Verify IDs, exactly one account and no redundant contact |
| Standard pricing | Add two units at 1,000, move to Proposal. Amount 2,000 and standard expected revenue 1,200 at 60% |
| Open stage | Change stage then edit description. Stage timestamp changes only on stage edit. One open review task. Check discounts at 9, 10, 25 and 101 percent with close date over a week away. Expect Low, Medium, High and rejection |
| Won | Mark won, edit again. Check Active customer, owner bell, one open onboarding task and unchanged timestamp on second save |
| Lost | Reject a blank reason. Timing creates a 30-day task. Poor fit creates none. Verify loss grouping |
| Overdue | Set next follow-up to yesterday on an unconverted lead. Debug scheduled Flow for that record, then verify two real runs. Expect one open reminder and marker equal to due date. Complete task and verify no repeat for same date |
| Targets | Create target for another rep. Check owner assignment, positive amount and ordered dates. Run TargetSnapshot. Compare exact-period wins and progress. Check that a peer cannot read the target |
| Security | Login As a representative with no broad data grants. Attempt peer deal access via direct URL and dashboard. Verify denied access. Repeat as manager above the rep |
| Seed replay | Run twice on same day. Compare counts by Demo_Key and activity prefix and verify automation tasks do not multiply |
| Accessibility | Tab through board lanes, update stage without dragging, check narrow layout, empty filters, server errors and screen-reader alert text |

Capture real screenshots of Home, the score panel, Path and Pipeline, report dashboard and test results after verification. Remove personal identifiers and org URLs from shared evidence.
