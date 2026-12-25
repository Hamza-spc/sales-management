# Developer lab deployment

## 1. Prepare an isolated org

Use an empty Developer Edition lab or Developer scratch org. The source changes OpportunityStage across the org, standard sharing defaults, Lightning navigation and active automation. Do not target production. Prefer a new lab with English standard values, single currency, standard Lead conversion and no custom record types, competing automation or Path on master Opportunity.

Install Git, Node 22 LTS, Java 21, PowerShell and Salesforce CLI. Run from the repository root. PowerShell users can invoke npm.cmd and sf.cmd if script execution is restricted.

```sh
npm install --global @salesforce/cli
sf --version
sf org list
sf org login web --alias sales-crm --set-default
sf data query --target-org sales-crm --query "SELECT Name, OrganizationType, IsSandbox FROM Organization"
```

In the browser select the lab account. Confirm both the organization name and Developer Edition. Never paste a refresh token into source control. For a scratch org, authenticate a Dev Hub separately and replace the web login above with the following.

```sh
sf org create scratch --target-dev-hub my-hub --definition-file config/project-scratch-def.json --alias sales-crm --set-default --duration-days 7
```

In Setup enable Lightning Experience and Path Settings. Ensure that the Opportunity master record type has no conflicting active Path. Check Process Automation Settings → Default Workflow User. Select a licensed active admin. Check that dynamic dashboard slots are available. The server must accept API 63.0. Check the supported API list in Workbench or REST Explorer at `/services/data/` when unsure.

## 2. Validate and deploy

```sh
npm install
npm run check
powershell -NoProfile -File scripts/xml.ps1
npm run lint
npm test
node scripts/dev.mjs validate
npm run deploy:dev
```

Use `pwsh` for PowerShell on Linux. Commit the generated lockfile after the first successful install. The helper verifies OrganizationType before submitting source and refuses other editions. The validate action is a dry run with local Apex tests. The deploy action runs the equivalent of the following commands after the guard. Do not run them twice.

```sh
sf project deploy start --target-org sales-crm --source-dir force-app --test-level RunLocalTests --wait 60
sf org assign permset --name CRM_Sales --target-org sales-crm
sf org assign permset --name CRM_Manager --target-org sales-crm
sf org assign permset --name CRM_Admin --target-org sales-crm
sf apex run --file scripts/schedule.apex --target-org sales-crm
```

Watch Deployment Status. If the CLI times out, run `sf project deploy report --target-org sales-crm --job-id JOB_ID`. Inspect the first component error before retrying. The schedule runs at 02:00 in the scheduling user's timezone. Inspect Scheduled Jobs and Apex Jobs. If assignments already exist, verify them in Setup and run the schedule file once.

## 3. Complete org-specific setup

These steps are pending. They depend on the actual profiles, users, licenses and installed configuration.

1. **Roles and access**. Setup → Users → Users → Edit. Assign each test user the role from [Security](SECURITY.md). Under Permission Set Assignments or Permission Set Group Assignments apply the matching package. Wait until groups show Updated. Check user licenses, Run Flows, task and event access. On the standard price book, choose Sharing → Add → the sales role and grant Use.
2. **Routing**. Setup → Object Manager → User → Page Layouts. Add Routing Country to the admin user layout. Edit one active rep and set `France`. Use the identical Lead Country text. Keep the value unique to one eligible rep. Review any enabled assignment rules before imports.
3. **Layouts**. Object Manager → each of Lead, Account, Contact, Opportunity, Campaign, Product, Task, Event, Sales Target and Sales Interaction → Page Layouts → Page Layout Assignment → Edit Assignment. Assign the matching CRM layout to the demo profile and master record type. Confirm Lead Convert, Opportunity Products and campaign member controls. Add the standard related lists and mobile/Lightning actions from the layout editor if hidden. Keep native layouts for price books, entries, line items, campaign members and users.
4. **Pages**. App Manager → CRM Intelligent → Edit → Navigation Items. Check Home and Pipeline. In Lightning App Builder open CRM Intelligent Home and each CRM record page. Verify Activation → App Default → CRM Intelligent → Desktop. If an org template differs, select its standard desktop header plus main and sidebar template and place components per [LWC guide](LWC_GUIDE.md).
5. **Path and Kanban**. Check Path Settings → CRM Sales Path → Active. Verify probabilities and forecast categories under Opportunity → Fields → Stage. On Opportunities choose CRM Pipeline → Display as → Kanban. Set Group By Stage and Summarize By Amount. Pin the list for each demo user. Pipeline also has an independent editable Lightning board.
6. **Duplicate handling**. Under Setup → Matching Rules and Duplicate Rules review standard Account, Contact and Lead rules. Activate the standard matches and alert on possible duplicates where available. In Convert deliberately select the matching account and contact. Confirm a test conversion in [Testing](TESTING.md).
7. **Flows and analytics**. Setup → Flows. Verify nine active versions and the next daily reminder run. Verify the CRM Win notification under Notification Builder → Custom Notifications. Under Reports and Dashboards use All Folders to check CRM Reports and CRM Dashboards viewer access. If enhanced folder sharing requires explicit grants, Share → Roles → CRM Sales Manager and CRM Sales Representative → Viewer. Open the dashboard as a non-admin and verify it uses the viewer.

## 4. Import and verify

```sh
npm run seed
node scripts/dev.mjs verify
sf apex run test --target-org sales-crm --test-level RunLocalTests --code-coverage --result-format human --wait 30
sf org open --target-org sales-crm
```

The seed uses the current admin as seller for opportunities and targets. It activates the Standard Price Book when needed. In a new lab expect 50 leads, 20 accounts, 35 contacts, 40 deals and lines, 10 products and prices, 40 tasks, 20 meetings, 20 interactions, one campaign, 50 memberships and four monthly targets. Automation generates additional tasks. Sales data uses reserved names, example.invalid addresses and fictional companies.

Run the read-only verification before editing seeded fixtures. It expects the original score distribution, a single open call per Hot lead, all seven stages and priced deals. Wait for TargetSnapshot to finish before reading native reports.

Run the seed again serially. The script inserts missing keyed rows, preserves existing edits and skips previously seeded activity subjects. A new month can add a new target period. It does not replace deleted lines on already seeded opportunities, undo a conversion or reset stale statuses. Avoid reusing the reserved prefix. Do not delete unrelated records. Use a fresh scratch org for a clean reset.

## 5. Troubleshooting and continuous integration

- If a folder, report token or dashboard series is rejected, deploy the underlying objects and report types first. In Reports → New Report choose the corresponding CRM report type. Recreate the exact grouping, filters and metric from [Analytics](ANALYTICS.md), save in CRM Reports with the same developer name and retrieve using `sf project retrieve start -o sales-crm -m Report:CRM_Reports/Overdue` with the relevant name. Inspect the returned token. Revalidate the full package. For a missing dynamic dashboard slot use a lab with available capacity. Do not switch to an unrestricted admin running user.
- If org metadata differs, retrieve a copy into a separate temporary DX project and compare before changing source. For stage and sharing rollback use a saved lab baseline or discard the disposable scratch org. A Git revert alone will not restore org data.
- CI runs on pushes and pull requests. Source conversion and analysis require npm network access. For authenticated validation, as repository admin obtain the dedicated Developer lab SFDX auth URL locally from `sf org display --target-org sales-crm --verbose` after browser login. Treat the output like a password. Copy only the auth URL to Settings → Secrets and variables → Actions → New repository secret → `SF_DEV_AUTH_URL`. Never log that command in CI. Rotate authorization when the lab expires.
- The secret is used only on trusted main pushes. The job runs a dry-run deployment with RunLocalTests. Other runs explicitly warn and skip org validation. Protect main and review workflow and script changes before merging.

## Recovering the local Git history

In this restricted workspace the initial Git index is read-only. The separate Git directory `.milestones` and ignored `crm-intelligent.bundle` hold the same local main history. Outside the restriction use a fresh folder for reconciliation.

```sh
git clone https://github.com/Hamza-spc/sales-management.git sales-management-review
cd sales-management-review
git fetch ../sales-management/crm-intelligent.bundle main:crm-local
git branch -a
```

If the remote is empty, create main with `git switch -c main crm-local`. If origin/main exists, switch to main, inspect both histories, then merge with `git merge --allow-unrelated-histories --no-commit crm-local`. Review the staged diff, preserve existing useful files and resolve conflicts before committing. Verify tests, then use `git push origin main`. Compare `git rev-parse HEAD` with `git ls-remote origin refs/heads/main`. Never force push. The bundle excludes authentication state and can be verified with `git bundle verify` inside a Git repository.
