# Implementation Reference

## Architecture

Customer records are Accounts. Individual customers may use Salesforce Person Accounts when enabled in the target org; business customers use Business Accounts. `Vehicle__c` and `ServiceVisit__c` are related to the customer, and `ServiceVisitVehicle__c` links each service visit to every vehicle maintained during that visit. Contacts are standard Salesforce records.

The full entity relationship diagram and field definitions are in [ERD.md](ERD.md).

## Business rules

| Requirement | Implementation |
|---|---|
| Count completed service visits per customer | Account roll-up summary filtered to Completed visits |
| Count currently owned vehicles | Account formula combining Active and In Service vehicle roll-ups |
| Show the most recent service date | Account roll-up maximum visit date, filtered to Completed visits |
| Require a vehicle before completing a visit | `Must_Have_Car_To_Complete` validation rule |
| Prevent cross-customer vehicle associations | Junction validation rule checks vehicle and visit customer |
| Send a three-month follow-up | Scheduled Flow checks the latest completed visit and the primary service Contact's email |
| Report visits per vehicle | Summary report grouped by Vehicle using the service-visit/vehicle report type |
| Protect vehicles with completed service history | Bulk-safe before-delete Apex trigger with an accompanying test |

The reminder interval uses calendar months from `Visit_Date__c`. If another completed visit becomes the customer's latest visit before the scheduled path runs, the earlier reminder is skipped.

## Access and org considerations

`ServiceCenter_Admin` is an elevated administrative permission set for this implementation. It should not be assigned broadly or treated as a production least-privilege model. Define access based on the client's roles before production use.

The app and tabs are included as metadata. Assign `ServiceCenter_App_Access` to users who need to see the app in the App Launcher; this permission set grants app visibility only. For example:

```bash
sf org assign permset --name ServiceCenter_App_Access --target-org service-center-dev
```

Object and field access must be provided separately through the user's profile or other permission sets. Page layout assignment is org-specific and should be checked for the intended profiles. Reminder delivery also depends on the target org's email deliverability and sender configuration.

## Validation and data loading

The metadata package was deployed successfully to a dedicated Developer Edition org with zero component failures, and the included Apex test passed. No customer records were imported. Verify the completion and ownership rules, scheduled reminder, report grouping, and profile access with test records before loading live data or using the solution in production.

Synthetic import examples and the recommended relationship-loading sequence are provided in `DATA_IMPORT_TEMPLATES/Import_Guide.md`. Real customer data must remain outside the public repository; the `input-data/` directory is ignored by Git.
