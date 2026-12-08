# Entity Relationship Diagram (ERD) - Automobile Service Center Data Model

## Overview

This data model supports an automobile service center that tracks:
- **Customers** (Accounts) - can be Companies or Individuals
- **Contacts** - customer contacts; one Account contact can be selected as the primary service contact
- **Vehicles** (Cars) - owned by customers
- **Service Visits** - appointments/service events
- **Service Visit Vehicles** - junction linking multiple vehicles to a single visit

## Mermaid ERD

```mermaid
erDiagram
    Account ||--o{ Vehicle__c : "owns"
    Account ||--o{ ServiceVisit__c : "has"
    Account ||--o{ Contact : "has contacts"
    Account o|--o| Contact : "primary service contact"
    Vehicle__c ||--o{ ServiceVisitVehicle__c : "serviced in"
    ServiceVisit__c ||--o{ ServiceVisitVehicle__c : "includes"

    Account {
        string Name PK
        string Customer_Type__c "Company / Individual"
        string Customer_Import_Key__c "Unique external ID"
        string Primary_Service_Contact__c FK "Lookup to Contact"
        int Number_of_Visits_to_Date__c "Roll-up COUNT (Completed)"
        int Number_of_Cars_Currently_Owned__c "Formula: Active + In Service roll-ups"
        date Last_Service_Visit_Date__c "Roll-up MAX (Status=Completed)"
    }

    Contact {
        string Id PK
        string AccountId FK
        string Name
        string Email
    }

    Vehicle__c {
        string Id PK
        string Name "Vehicle Name"
        string Customer__c FK "Master-Detail to Account"
        string Make__c
        string Model__c
        number Year__c
        string VIN__c "Unique external ID"
        string License_Plate__c
        string Status__c "Active / Sold / Scrapped / In Service"
    }

    ServiceVisit__c {
        string Id PK
        string Name "Auto Number SV-0000"
        string Customer__c FK "Master-Detail to Account"
        string External_Visit_Key__c "Unique external ID"
        date Visit_Date__c
        string Status__c "Scheduled / In Progress / Completed / Cancelled"
        int Related_Car_Count__c "Roll-up COUNT of junction"
        number Total_Labor_Hours__c "Roll-up SUM"
        currency Total_Parts_Cost__c "Roll-up SUM"
    }

    ServiceVisitVehicle__c {
        string Id PK
        string Name "Auto Number SVV-0000"
        string Service_Visit__c FK "Master-Detail to ServiceVisit__c"
        string Vehicle__c FK "Master-Detail to Vehicle__c"
        string Service_Type__c "Oil Change / Brake / Tire / Inspection / Repair / Other"
        number Labor_Hours__c
        currency Parts_Cost__c
    }
```

## Relationship Summary

| Parent | Child | Relationship Type | Purpose |
|--------|-------|-------------------|---------|
| Account | Vehicle__c | Master-Detail | Each vehicle belongs to one customer |
| Account | ServiceVisit__c | Master-Detail | Each visit belongs to one customer |
| Account | Contact | Standard relationship | Each Contact belongs to a customer; one can be selected for reminders |
| Account | Contact | Lookup (`Primary_Service_Contact__c`) | The selected reminder recipient must belong to the same Account |
| ServiceVisit__c | ServiceVisitVehicle__c | Master-Detail | A visit can include multiple vehicles |
| Vehicle__c | ServiceVisitVehicle__c | Master-Detail | A vehicle can be on many visits |

## Key Design Decisions

1. **Master-Detail from Visit to Account**: Enables a count of completed visits per customer.
2. **Master-Detail from Vehicle to Account**: Enables a count of active and in-service cars per customer.
3. **Junction Object (ServiceVisitVehicle__c)**: Supports the business rule that a company visit can involve more than one car.
4. **Roll-Up Filters**: Visit count and last visit date only include `Completed` visits. Two internal vehicle roll-ups count `Active` and `In Service` separately; the customer counter adds them and excludes `Sold` and `Scrapped`.
5. **Reminder recipient**: `Primary_Service_Contact__c` identifies one Contact on the Account. A validation rule prevents selecting a Contact from a different Account.
6. **Import keys**: Account and visit import keys, plus VIN, support matching relationships without hard-coded Salesforce record IDs.