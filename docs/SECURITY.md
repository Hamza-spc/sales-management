# Access model

A profile supplies the license baseline. Permission sets add object, field, app, tab, Flow and class rights. A role grants hierarchical record visibility. Sharing rules widen access. An additive permission set cannot remove rights already present on a profile.

| Persona | Role | Access package |
|---|---|---|
| Representative | CRM_Sales_Representative | CRM_Sales. Create/read/edit authorized prospects, accounts, contacts, opportunities and interactions. Read targets, campaigns, products and price books. Convert leads, use events, tasks, reports and discovery |
| Manager | CRM_Sales_Manager | CRM_Management group includes CRM_Sales and CRM_Manager. Adds target CRUD, campaign maintenance and report creation |
| Administrator | CRM_Administrator | CRM_Administration group includes both sets plus CRM_Admin for configuration and imports. Use a dedicated admin profile for user and permission assignment, metadata deployments and scheduling |

Roles are metadata. Assign actual users manually. Groups and their component sets give equivalent additive access. Use one method per user. The deployment wrapper assigns all three component sets to the lab admin. Avoid assigning administrative rights to ordinary reps. The admin set includes broad Customize Application access.

## How access is enforced

- **Object** permissions determine which actions are allowed at all. Line items, standard activities and campaign membership additionally depend on their parent records and license. Grant Use on the Standard Price Book via its sharing controls. Campaign administrators may need the Marketing User checkbox.
- **Field** permissions determine which values users can read or update. Derived score and risk fields are read-only for reps. Demo keys and country routing are admin configuration. Universally required custom fields use object access. The manager set grants snapshot field maintenance.
- **Record** access uses private defaults for Lead, Account, Opportunity, Campaign, Sales Target and Sales Interaction. Contact follows Account. Representatives see records they own and shares. Hierarchy grants upward access. The manager peer-review owner rule shares manager-owned interactions read-only with other users in that role.
- **Code** uses sharing and user-mode queries. A user without access sees an error or a smaller data set. Record-triggered Flows can perform privileged business actions on related records. Review automation scope when adding writable fields or validation rules.
- **Reports** use the viewer’s record access. The native dashboard requests LoggedInUser. The snapshot is calculated by the scheduling admin. Its totals can include deals the target reader cannot open. Keep target sharing narrow.

For an isolated lab use standard Salesforce licenses, a minimal baseline and no View All Data for sales users. Some editions have too few seats for all personas simultaneously. Test one user at a time or use runAs with test users. Review Setup → Sharing Settings and Permission Set Summary for effective grants. A customized role tree or a different baseline requires an access review before reuse.
