# Case Study: Automobile Service Center

## Business need

An automobile service center needed a consistent way to manage individual and business customers, track their vehicles, and record service visits. Business customers may bring multiple vehicles during one visit. Staff also need customer-level service history, follow-up reminders, and a per-vehicle visit report.

## Solution

The Salesforce data model uses Account for the customer, `Vehicle__c` for each owned vehicle, and `ServiceVisit__c` for each service event. `ServiceVisitVehicle__c` is the junction object that records each vehicle maintained during a visit. Standard Contacts provide service contacts, with an Account field identifying the reminder recipient.

Completed-visit and current-vehicle counters are maintained on the customer record. Validation rules prevent completing a visit without a vehicle and prevent linking a vehicle owned by another customer. A scheduled Flow sends a reminder three calendar months after a completed visit when that visit remains the customer's latest and the primary service Contact has an email address. A summary report groups visit/vehicle records by vehicle, while an Apex guard protects vehicles with completed service history from deletion. App visibility is granted separately through a narrowly scoped permission set.

External IDs support repeatable customer, vehicle, and visit imports without relying on Salesforce record IDs. The repository includes synthetic import examples only; customer data is not included.

## Verification

The metadata package was deployed successfully to a dedicated Developer Edition org with zero component failures, and the included Apex test passed. No customer records were imported. Email delivery, access assignments, and end-to-end behavior still require org-side verification; this is not a production-readiness claim.

See [the ERD](ERD.md) for the data model and [the implementation guide](IMPLEMENTATION_GUIDE.md) for operational assumptions and verification criteria.
