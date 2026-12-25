# Flow automation catalogue

All nine definitions request Active status. Actual activation requires deployment verification. Routing uses a before-save Flow to apply consistently to native UI and API creates without relying on assignment-rule options.

| Flow | Type, trigger and entry | Decisions and actions | Failure behavior |
|---|---|---|---|
| CRM_Lead_Assignment | Lead before create with Country | Look up first active matching User. Assign OwnerId if found. Otherwise keep owner | A failed save rolls back. Check user activity, license, country spelling and ownership |
| CRM_Hot_Lead | Lead after create or transition to Hot while unconverted | Check open matching Task. Create High task due tomorrow if missing. Fill Next_Follow_Up only if blank | Atomic rollback. Inspect owner and task permissions or validation |
| CRM_Stage_Tracking | Opportunity before create and update | Compute risk every save. ISNEW or changed StageName stamps Last_Stage_Change | Formula fault blocks save. Check picklists and input values |
| CRM_Open_Stage | Opportunity after update when StageName changed and still open | Existing open action suppresses another. Otherwise create review due in two days | Atomic rollback. Inspect Task requirements |
| CRM_Closed_Won | Opportunity after entering IsWon | Create a single open onboarding task due tomorrow. If an account exists set Active. Resolve CRM_Win and send bell notification to owner | Failure rolls back the transaction. Inspect notification type and account validation |
| CRM_Closed_Lost | Opportunity after entering closed and unwon | Validation requires reason first. Skip Poor fit. Otherwise create one open review due in 30 days | Missing reason gives field guidance. Task failure rolls back |
| CRM_Overdue_Reminder | Daily scheduled Lead Flow at 07:00 UTC. Open, unconverted prospects with next follow-up before today | Compare Reminder_For and next date. If different, check open reminder, create High task due today if needed, then stamp date | Failed interviews appear in monitoring. Fix and retry before changing the date marker |
| CRM_Guided_Qualification | Screen Flow launched by Lead panel with recordId | Require accessible unconverted prospect. Collect budget, needs, timing, decision maker, notes and explicit qualification choice. Save and show outcome | Unavailable screen for missing lead. DML fault routes to Failed with Back available |
| CRM_Target_Owner | Target before insert or representative change | Assign OwnerId to credited User so private access follows responsibility | Ineligible owner blocks save. Choose an active licensed user |

## Operational checks

Configure Process Automation Settings → Default Workflow User as an active admin. Review the scheduled Flow start date and next run in Setup → Scheduled Jobs. If the date is rejected, set the start to the next lab day at 07:00 UTC in Flow Builder and activate a new version. Verify the actual timezone displayed.

Task deduplication uses WhoId or WhatId, exact automation subject and IsClosed=false. The scheduled Flow additionally stores the appointment date. This handles repeat saves and re-entry while work is open. Editing automation subjects or parallel transactions can defeat this check. A closed reminder is not recreated for the same appointment. Reminders cover lead appointments, while overdue opportunity tasks appear in the activity report.

Use Setup → Paused and Failed Flow Interviews and Flow error emails to investigate faults. Record-triggered Flows intentionally propagate unexpected errors to preserve atomicity. See [the test matrix](TESTING.md) before activation in a new lab.
