# Lightning component guide

Use App Builder on desktop. The application assigns CRM pages through app overrides. Reusable `salesState` supplies the loading indicator, alert region and content slot.

| Bundle | Placement | Data and behavior |
|---|---|---|
| salesOverviewDashboard | Home main | Cached overview, explicit refresh, localized values, em dash for undefined percentages |
| salesTargetTracker | Home sidebar | Active viewer-visible periods with won, target, remaining and capped progress. Percent may exceed 100 |
| salesPipelineBoard | Pipeline app page | UI API stage choices, user ID, imperative Apex pages of 200, local search and filters, native edit form |
| leadQualificationPanel | Lead sidebar | getRecord, scoring explanation, screen Flow input recordId, LDS change notification and native Task creation |
| opportunityInsights | Opportunity sidebar | Read-only record form, products via Apex and embedded activity timeline |
| commercialActivityTimeline | Lead, Account, Contact and Opportunity | Open tasks and future meetings first, then history. Up to 50 most recent rows per source |

Keyboard users tab to the board and opportunity names. **Change stage** exposes Stage and Loss Reason in a record edit form. Salesforce validates the save. A successful save produces a toast and reloads the prior page depth. Unsupported historical stages still render a lane. Filters apply to loaded rows. Use Load more for additional opportunities.

Lead follow-up uses NavigationMixin and encoded default fields. A rep can adjust the due date before saving. Use the panel refresh after scoring configuration changes. Apex wire responses use refreshApex. The opportunity read form follows LDS updates. Refresh products and activity after edits in other components.

The timeline follows WhoId on Lead and Contact and WhatId on Account and Opportunity. Calls and emails must be logged as Salesforce activities. Unlogged mailbox messages and standalone EmailMessage records are outside this timeline. Event and interaction cards show dates in UTC. SLDS base components supply focus, form validation, formatting and responsive behavior. No external script, CDN or runtime service is used.
