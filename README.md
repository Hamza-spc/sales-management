# CRM Intelligent – Sales Management Platform

A Salesforce DX portfolio project for a B2B consultancy selling implementation services, software subscriptions and support. A rep can work a prospect from first contact to a priced opportunity. A manager can review pipeline exposure, win rates and progress against quotas.

**Delivery status** · Source implemented locally. Metadata deployment, business acceptance, coverage and GitHub publication are pending. See [PROJECT_STATUS.md](PROJECT_STATUS.md) for the evidence and blockers. No live screenshots are available.

## Why this application exists

A sales team using separate spreadsheets can miss follow-ups, apply inconsistent qualification rules and count a full proposal as expected revenue. CRM Intelligent keeps the pipeline on standard Salesforce records. Reps see why each prospect earned points. Managers can distinguish open value, probability-weighted value and actual wins.

| Workspace | Work supported |
|---|---|
| Home | Nine live indicators and current attainment per rep |
| Leads | Country routing, explainable score, discovery screens, due dates and native Convert |
| Accounts and Contacts | Customer status, commercial history and activities |
| Opportunities and Pipeline | Sales Path, stage editing, risks, reasons for loss, products and standard expected revenue |
| Campaigns, Tasks and Sales Interactions | Acquisition, follow-up, meetings and structured discovery |
| Reports and Dashboards | 14 reports and 8 widgets on Commercial Performance Dashboard |

## Architecture

```mermaid
flowchart LR
    Rep[Rep or manager] --> App[CRM Intelligent in Lightning]
    App --> LWC[LWC and SLDS]
    LWC --> LDS[Lightning Data Service]
    LWC --> Apex[Sharing-aware Apex and SOQL]
    LDS --> Records[(Salesforce records)]
    Apex --> Records
    Rules[Custom Metadata] --> Score[Lead before trigger]
    Score --> Records
    Records --> Flow[Record and scheduled Flows]
    Flow --> Outputs[Tasks and notifications]
    Records --> BI[Native reports and dashboard]
    Jobs[Scheduled and batch Apex] --> Records
```

Salesforce Platform, Sales Cloud objects, Lightning Experience, Flow, Apex, triggers, SOQL, DML, Metadata API, permission sets and Salesforce CLI power the app. GitHub Actions runs source checks, ESLint, Jest and Salesforce Code Analyzer. Node is development tooling. Business data stays in Salesforce.

## Model and workflow

Lead conversion connects Account, Contact and Opportunity. OpportunityLineItem links an opportunity to a PricebookEntry for a Product2 in a Pricebook2. CampaignMember connects people to campaigns. Task and Event use native activity relationships. Two private custom objects hold user-period targets and structured customer interactions. [Field and relationship guide](docs/DATA_MODEL.md)

```mermaid
flowchart LR
    A[Lead] --> B[Route and score]
    B --> C{Hot?}
    C -->|Yes| D[Call due tomorrow]
    C -->|No| E[Discovery]
    D --> E
    E --> F[Qualify and review matches]
    F --> G[Native Convert]
    G --> H[Account and contact]
    G --> I[Opportunity]
    I --> J[Products and pricing]
    J --> K[Stage and risk review]
    K --> L{Outcome}
    L -->|Won| M[Activate and onboard]
    L -->|Lost| N[Reason and recovery review]
```

## Run in a dedicated Developer Edition lab

Use an empty, single-currency Developer Edition or Developer scratch org. This source changes org-wide stage definitions and sharing defaults. Never use production or a shared business org. Confirm setup prerequisites in the [deployment runbook](docs/DEPLOYMENT.md).

```sh
npm install --global @salesforce/cli
npm install
sf org list
sf org login web --alias sales-crm --set-default
npm run check
npm run lint
npm test
node scripts/dev.mjs validate
npm run deploy:dev
npm run seed
node scripts/dev.mjs test
node scripts/dev.mjs open
```

Complete the browser login as the lab administrator. Use Node 22 LTS and Java 21 for CI parity. The deployment helper checks the org edition, deploys all source with local tests, assigns three additive sets and schedules nightly work. Complete profile layout assignments, routing and folder checks in the runbook. Select **App Launcher → CRM Intelligent**. Start with [the interview walkthrough](docs/DEMO_SCENARIO.md).

## Project map

| Question | Guide |
|---|---|
| Where does the logic live? | [Architecture](docs/ARCHITECTURE.md) · [Apex](docs/APEX_GUIDE.md) · [Lightning](docs/LWC_GUIDE.md) |
| What happens on each transition? | [Business workflow](docs/BUSINESS_WORKFLOW.md) · [Flow catalogue](docs/FLOW_AUTOMATION.md) |
| Who can see which records? | [Security](docs/SECURITY.md) |
| How are KPIs calculated? | [Analytics](docs/ANALYTICS.md) |
| How do I verify it? | [Testing](docs/TESTING.md) · [Deployment](docs/DEPLOYMENT.md) |
| How can I present this in French? | [Guide d’entretien](docs/INTERVIEW_GUIDE_FR.md) |

## Limitations

Only offline checks have run. API 63.0 is the selected baseline. Standard picklist values, Lightning templates, report column tokens, notifications and user-license dependencies need confirmation in the lab. Dynamic dashboard availability depends on org capacity. The dashboard uses current ownership, one currency and the viewer’s access. Risk updates on save. The target report uses snapshots. No external AI, email delivery service or real customer information is configured.
