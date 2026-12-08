# Data Import Guide

The tracked CSVs in this folder contain fictional sample data for testing the model. Do not replace them with real customer records or commit real data to this public repository. Keep local source files in the ignored `input-data/` subfolder and import those files into the authorized org; anonymize any data shared for troubleshooting.

## Import Order

Use Salesforce Data Loader with relationship fields resolved through external IDs:

1. `Accounts_Customers.csv` — imports Accounts and unique `Customer_Import_Key__c` values.
2. `Vehicles.csv` — matches the Account through `Customer__r.Customer_Import_Key__c`.
3. `Service_Visits.csv` — matches the Account through `Customer__r.Customer_Import_Key__c`. `Name` is an auto-number and is intentionally omitted; `External_Visit_Key__c` is the stable import key. Import completed visits initially as Scheduled so the no-car validation rule passes.
4. `Contacts_Customers.csv` — creates Contacts and matches their Account through `Account.Customer_Import_Key__c`.
5. `Service_Visit_Vehicles.csv` — matches the Service Visit by `External_Visit_Key__c` and the Vehicle by `VIN__c`. `Name` is an auto-number and is intentionally omitted.
6. `Account_Primary_Contacts.csv` — upserts the Accounts by `Customer_Import_Key__c` and sets their primary service Contact through `Primary_Service_Contact__r.Contact_Import_Key__c`.
7. `Completed_Service_Visits.csv` — upserts Service Visits by `External_Visit_Key__c` to Completed after all junction records exist. This triggers the reminder's scheduled path and respects the completion validation.

The dotted CSV headers use Salesforce relationship fields and each referenced parent field must be an External ID. Keep the sample values unique, or replace them with stable identifiers from the source system. For Data Loader, map the dotted headers to the corresponding relationship fields; run a small test batch first and confirm that each lookup resolves to the intended parent.

## Data Format and Picklists

- Save CSVs as UTF-8.
- `Visit_Date__c` uses `YYYY-MM-DD`.
- Currency and number fields use plain numeric values, without currency symbols.
- Picklist values must match Salesforce exactly, including capitalization: `Active`, `In Service`, `Sold`, `Scrapped`, `Scheduled`, `In Progress`, `Completed`, `Cancelled`, `Oil Change`, `Brake Service`, `Tire Rotation`, `Inspection`, `Repair`, or `Other`.

## Verify the Import

- Confirm each vehicle and service visit references the correct Account.
- Confirm each junction row references the correct Service Visit and Vehicle.
- Confirm the Account counters include completed visits and vehicles in `Active` or `In Service` status.
- Confirm each Account's primary service Contact belongs to that Account and has an email address.
- Confirm a completed Service Visit has at least one junction row.
- Confirm the `Visits Per Car` report shows the expected count per vehicle.