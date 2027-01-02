# Automobile Service Center

Salesforce DX implementation for an automobile service center. The solution uses the existing **Car**, **Visit**, and **Car Visit** custom objects as its operational data model, preserving the records already in the org.

## Solution overview

- **Customers:** Standard Salesforce Accounts support business and individual customers. Existing Account and Contact records are retained.
- **Cars:** Each Car belongs to one Account and stores vehicle details, VIN, and a lifecycle status.
- **Visits:** Each Visit belongs to an Account and tracks its date and status.
- **Cars serviced during a visit:** Car Visit is a junction between Car and Visit, allowing one business visit to cover multiple cars.
- **Customer counters:** Account roll-ups show car and visit totals; Last Visit Date is filtered to completed visits. The current car total includes all related cars until their statuses have been reviewed.
- **Data quality:** A Visit cannot be completed without a related Car Visit, and a Car Visit cannot link a car and visit belonging to different Accounts.
- **Follow-up:** A scheduled Flow sends a three-month reminder based on the Account's most recent completed visit. Business Accounts use their primary service Contact; Person Accounts use their native Person Contact.
- **Reporting and protection:** The Visits Per Car report summarizes Car Visit records. An Apex trigger prevents deletion of cars with completed service history.
- **Lightning app:** The Service Center Lightning app provides navigation to Accounts, Contacts, Cars, Visits, Dashboards, and Reports. Car Visit records are managed from their parent records.

See the [ERD](docs/ERD.md) for the data model and the [implementation guide](docs/IMPLEMENTATION_GUIDE.md) for deployment, data, and operational guidance.

## Repository contents

- `force-app/main/default/` — Salesforce objects, automation, Apex, layouts, app, report, and permissions.
- `manifest/package.xml` — metadata deployment manifest.
- `docs/` — data model and implementation documentation.

No customer data is committed to this repository. Keep any real import/export files outside source control.

## Data and deployment notes

The org already contains Accounts, Contacts, and Cars. Do not re-import these records as inserts. Back up and reconcile the existing records first; use stable external IDs for any subsequent upserts. Visit and Car Visit data should only be added after confirming the intended source data and matching records.

The legacy-model metadata deployment completed successfully to a Developer Edition org, and both specified Apex tests passed. Verify page-layout assignment, reminder email behavior, and reports in the target org before using the solution with a client team.

## Dashboard guidance

The Service Center Lightning Home page displays the **Service Center Portfolio Demo** dashboard. Its four charts use only explicitly tagged demonstration records: visits by status, cars by status, service visits per demo car, and service type mix. The demo dataset contains one clearly named demo Account, 8 Cars, 18 Visits, and 42 Car Visit records.

The operational **Visits Per Car** report excludes tagged demo Car Visit records. The demo charts are for portfolio walkthroughs, not client operations or real performance reporting; keep the two datasets separate when presenting or extending the project.
