trigger VehicleTrigger on Vehicle__c (before delete) {
    Set<Id> vehicleIds = Trigger.oldMap.keySet();
    Set<Id> vehiclesWithCompletedVisits = new Set<Id>();

    for (AggregateResult result : [
        SELECT Vehicle__c vehicleId
        FROM ServiceVisitVehicle__c
        WHERE Vehicle__c IN :vehicleIds
        AND Service_Visit__r.Status__c = 'Completed'
        GROUP BY Vehicle__c
    ]) {
        vehiclesWithCompletedVisits.add((Id) result.get('vehicleId'));
    }

    for (Vehicle__c vehicle : Trigger.old) {
        if (vehiclesWithCompletedVisits.contains(vehicle.Id)) {
            vehicle.addError(
                'This vehicle cannot be deleted because it has a completed service visit. ' +
                'Set its Status to "Sold" or "Scrapped" instead.'
            );
        }
    }
}