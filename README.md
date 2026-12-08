# Automobile Service Center

Salesforce DX implementation for tracking customers, vehicles, service visits, and the vehicles maintained during each visit. The model supports business and individual customers, including Person Accounts where enabled in the target org.

## Solution scope

- **Customer and vehicle tracking:** Account roll-ups count completed visits and vehicles in Active or In Service status. A separate roll-up records the date of the latest completed visit.
- **Multi-vehicle service visits:** `ServiceVisitVehicle__c` links each visit to the vehicles serviced during it.
- **Data quality:** A visit cannot be completed without a linked vehicle, and a vehicle on a visit must belong to the same customer.
- **Customer follow-up:** A scheduled Flow sends an email three calendar months after a completed visit to the Account's primary service Contact, provided that visit is still the latest completed visit and the Contact has an email address.
- **Service history reporting:** The Visits Per Car report counts service-visit/vehicle junction records by vehicle.
- **Vehicle history protection:** An Apex trigger prevents deletion of a vehicle with completed service history.
- **App visibility:** A dedicated permission set grants access to the Service Center app without granting additional object permissions.

## Data model

```mermaid
erDiagram
    Account ||--o{ Vehicle__c : owns
    Account ||--o{ ServiceVisit__c : has
    Account ||--o{ Contact : has
    Account }o--o| Contact : "primary service contact"
    Vehicle__c ||--o{ ServiceVisitVehicle__c : "serviced in"
    ServiceVisit__c ||--o{ ServiceVisitVehicle__c : includes
```

See [the ERD](docs/ERD.md) for field definitions and relationship details, and [the implementation guide](docs/IMPLEMENTATION_GUIDE.md) for design and operational notes.

## Repository

- `force-app/main/default/` — Salesforce objects, fields, automation, Apex, layouts, app, report, and permissions.
- `manifest/package.xml` — metadata deployment manifest.
- `docs/` — data model, implementation reference, case study, and synthetic import templates.

Real customer data is not included. Keep any working import files under `docs/DATA_IMPORT_TEMPLATES/input-data/`, which is excluded by `.gitignore`.

## Validation status

The metadata package was deployed successfully to a dedicated Developer Edition org with zero component failures; the included Apex test passed. No customer records were imported. Org-specific access assignments, email delivery, and end-to-end behavior should be verified before production use.
