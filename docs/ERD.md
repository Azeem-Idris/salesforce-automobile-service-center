# Automobile Service Center Data Model

## Overview

The operational source of truth is the existing Salesforce **Account**, **Car**, **Visit**, and **Car Visit** model. It supports both individual and business customers. The Car Visit junction allows a single business visit to include multiple cars.

## Entity relationship diagram

```mermaid
erDiagram
    Account ||--o{ Car__c : owns
    Account ||--o{ Visit__c : has
    Account ||--o{ Contact : has
    Account o|--o| Contact : "primary service contact"
    Car__c ||--o{ Car_Visit__c : "serviced in"
    Visit__c ||--o{ Car_Visit__c : includes

    Account {
        string Id PK
        string Name
        string Customer_Import_Key__c "Unique external ID, when populated"
        string Primary_Service_Contact__c FK "Lookup to Contact"
        string PersonContactId FK "Native Person Account contact, when enabled"
        string PersonEmail "Native Person Account email, when enabled"
        int Number_of_Cars__c "Roll-up count of related cars"
        int Number_of_Visits__c "Roll-up count of related visits"
        date Last_Visit_Date__c "Latest completed visit date"
    }

    Contact {
        string Id PK
        string AccountId FK
        string Name
        string Email
    }

    Car__c {
        string Id PK
        string Name
        string Account__c FK "Master-detail to Account"
        string VIN_Number__c "Vehicle identifier"
        string Car_Make__c
        string Car_Model__c
        number Year__c
        string Status__c "Active / In Service / Sold / Scrapped"
    }

    Visit__c {
        string Id PK
        string Name "Auto-number visit number"
        string Account__c FK "Master-detail to Account"
        string External_Visit_Key__c "External ID for repeatable imports"
        date Visit_Date__c
        string Status__c "Scheduled / In Progress / Completed"
        int Number_of_Cars_in_Visit__c "Roll-up count of Car Visit records"
        number Total_Labor_Hours__c "Roll-up sum"
        currency Total_Parts_Cost__c "Roll-up sum"
    }

    Car_Visit__c {
        string Id PK
        string Name "Car Visit name"
        string Car__c FK "Master-detail to Car__c"
        string Visit__c FK "Master-detail to Visit__c"
        string External_Car_Visit_Key__c "External ID for repeatable imports"
        string Service_Type__c
        number Labor_Hours__c
        currency Parts_Cost__c
    }
```

## Relationship and business-rule summary

| Parent | Child | Relationship | Purpose |
|---|---|---|---|
| Account | Car | Master-detail | Each car belongs to one customer |
| Account | Visit | Master-detail | Each visit belongs to one customer |
| Visit | Car Visit | Master-detail | A visit can include several cars |
| Car | Car Visit | Master-detail | A car can appear in multiple visits |
| Account | Contact | Standard Account relationship | Stores customer contacts |
| Account | Contact | `Primary_Service_Contact__c` lookup | Selects the business Account reminder recipient; validation requires the Contact to belong to the Account |
| Person Account | Person Contact | Native Salesforce relationship | Supplies the reminder Contact for an individual customer |

The Visit validation rule prevents setting a Visit to Completed when it has no Car Visit records. The Car Visit validation rule prevents associating a car with a visit for a different Account.

## Counter and history semantics

- `Number_of_Cars__c` counts all related Car records. Although Car now has a lifecycle status, existing records have not been classified; this total should not be presented as a verified count of currently owned cars until statuses are reviewed.
- `Number_of_Visits__c` counts related visits.
- `Last_Visit_Date__c` is the maximum `Visit_Date__c` among completed visits.
- Visit-level labor and parts totals are roll-ups from Car Visit records.

The unique Salesforce IDs already on customer and car records should be preserved. For repeatable imports, populate and use stable external keys rather than inserting exported records again or matching customers by name alone.
