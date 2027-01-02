# Implementation Guide

## Architecture

The existing Salesforce **Account**, **Car**, **Visit**, and **Car Visit** records are the system of record. Accounts represent both business and individual customers; Salesforce Person Accounts can be used for individuals when enabled. Contacts remain standard Salesforce records.

Cars and Visits each belong to an Account. Car Visit is a junction between Car and Visit, so a company visit can cover multiple cars while each car retains its own service history. The newer Vehicle / Service Visit object model is not part of the operational app navigation; its existing org data and metadata are left untouched.

See [ERD.md](ERD.md) for fields, relationships, and counter semantics.

## Business rules and automation

| Requirement | Implementation |
|---|---|
| Show car and visit totals on an Account | Account roll-up summaries for related Car and Visit records |
| Show the last completed visit date | Account roll-up summary using the maximum visit date, filtered to Completed |
| Require at least one car before completing a visit | Visit validation rule checks the related Car Visit count |
| Prevent cross-customer service records | Car Visit validation rule requires the Car and Visit to belong to the same Account |
| Send a three-month follow-up reminder | Scheduled Flow checks the latest completed Visit; business Accounts use the primary service Contact, while Person Accounts use their native Person Contact |
| Report visits per car | Visits Per Car summary report based on Visit and Car Visit relationships |
| Preserve cars with completed service history | Bulk-safe before-delete Apex trigger with an accompanying test |

The current `Number_of_Cars__c` counter includes every related Car. Car status was added, but existing records have not been classified; do not treat this count as verified current ownership until those statuses are reconciled. The reminder Flow selects the primary service Contact for business Accounts and the native Person Contact for Person Accounts. The current imported Person Accounts have no email values, so add verified email addresses before expecting reminders to be sent.

## App access

Use the **Service Center Lightning** app in Lightning Experience. Its navigation includes Home, Accounts, Contacts, Cars, Visits, Dashboards, and Reports. Car Visit records are managed through the related lists on Car and Visit records rather than as a primary navigation tab.

Assign `ServiceCenter_App_Access` to users who need app visibility. Assign `ServiceCenter_Operations` to staff who need to work with Cars, Visits, and Car Visit records. Review object, field, and record access against the client's roles before production use. Layout assignment and app visibility should be verified with a non-administrator user.

## Data migration and imports

The org already contains customer, contact, and car records. Do not insert cleaned exports as new records: this would create duplicates and break existing Salesforce record relationships.

1. Export and securely retain a backup of the Accounts, Contacts, Cars, and their Salesforce IDs.
2. Reconcile suspected duplicate customers using more than names alone; preserve the canonical Salesforce IDs and review child-record impacts before any merge.
3. For later repeatable loads, populate stable external IDs and use upsert. Do not rely on names as relationship keys.
4. Load any new Visits with the existing Account ID or an Account external ID.
5. Load Car Visit records only after both the target Visit and Car have been matched.

Use a staging copy to test the relationship mapping and import results before changing the operational org. Keep exports and real customer data outside source control.

## Reports and dashboards

The **Visits Per Car** summary report is based on the legacy Car Visit relationship and excludes records marked as portfolio demo data. Its date range covers the full supported service history rather than defaulting to the current quarter.

The Service Center Lightning Home page embeds the **Service Center Portfolio Demo** dashboard, with charts for demo visits by status, demo cars by status, visits per demo car, and service type mix. These charts use dedicated reports filtered to `Portfolio Demo Data = true`. The isolated demonstration dataset contains one named demo Account, 8 Cars, 18 Visits, and 42 Car Visit records. The scheduled reminder Flow also excludes tagged demo records.

Use the demo dashboard only for portfolio walkthroughs. Its synthetic activity is not a client KPI and must remain excluded from operational reports. For live operations, use the customer dataset and operational Visits Per Car report; do not copy synthetic records into a client org.

## Deployment and verification

Deploy the intended Salesforce DX metadata to a development org first. Assign the app and operations permission sets as appropriate, activate the reminder Flow after confirming its recipient and email-deliverability setup, and verify:

- Cars and Visits are available in the Service Center Lightning app.
- Account, Car, Visit, and Car Visit related lists and layouts behave as intended.
- The completion and cross-customer validation rules block invalid records.
- Account counters and last completed visit date reflect the intended records.
- The Visits Per Car report returns the expected grouping.
- Reminder email behavior is correct for both business and individual customers.

Run the included Apex tests as part of deployment. Confirm all org-specific access, sender, and email-deliverability settings with the administrator before production use.
