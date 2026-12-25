# From first contact to revenue

## Qualification

Enter the prospect’s company, last name, phone, email, source and country. The routing Flow matches an active User.Routing_Country__c. Keep exactly one match per country. If none matches, Salesforce retains the incoming owner. Reps record the last contact date explicitly after a call.

| Evidence | Points |
|---|---:|
| Basic email pattern | 10 |
| Nonblank phone | 10 |
| Budget at least 10,000 | 25 |
| Within 30 days | 20 |
| Decision maker | 20 |
| Company | 10 |
| Contact from today back through day 30 inclusive | 5 |

The score is capped at 100. Cold covers 0–39, Warm 40–69, Hot 70–100. A prospect with company, email, phone and 12,000 budget earns 55. Adding a near purchase date brings the total to 75 and creates the urgent call. A future contact date earns no points.

**Qualify** opens two screens. Record needs, budget, buying window, authority and notes. Qualification requires details and a known window. The flag represents human judgment and is distinct from the score. The normal process calls for qualification before Convert. Standard Convert remains available to authorized users even if the flag is unset.

## Conversion and products

Review duplicate warnings, search for the customer by company and the person by email, select matching records in Convert and request an opportunity. Do not use a guessed match. Review the account and contact, then Add Products from the opportunity, choose Standard Price Book and enter quantities and sales prices. The discount field records the commercial decision and informs risk. Apply the negotiated sales price on the line. Do not discount the amount twice.

## Opportunity path

| Stage | Probability | Forecast category | Evidence before advancing |
|---|---:|---|---|
| Prospecting | 10% | Pipeline | Named sponsor and next meeting |
| Qualification | 20% | Pipeline | Budget and authority |
| Needs Analysis | 40% | Pipeline | Documented business impact |
| Proposal | 60% | Best Case | Priced line items |
| Negotiation | 80% | Commit | Margin, timing and discount reviewed |
| Closed Won | 100% | Closed | Signed agreement |
| Closed Lost | 0% | Omitted | Loss reason |

Open opportunities are High risk if overdue or discounted at least 25%. Medium applies when due within seven days or discounted at least 10%. Remaining deals and closed deals are Low. Risk is refreshed on edits. Past-due risk may lag until the next save. Sales Path provides guidance. It does not force sequential movement.

Advance using Path, native Kanban, or **Pipeline → Change stage**. Review the action task. A win activates the account and starts onboarding. A loss requires a reason. Recovery is scheduled in 30 days except for Poor fit. Reopening does not automatically cancel earlier work. Review outstanding tasks when reversing an outcome.
