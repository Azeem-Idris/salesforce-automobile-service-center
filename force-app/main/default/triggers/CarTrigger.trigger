trigger CarTrigger on Car__c (before delete) {
    Set<Id> carIds = Trigger.oldMap.keySet();
    Set<Id> carsWithCompletedVisits = new Set<Id>();

    for (AggregateResult result : [
        SELECT Car__c carId
        FROM Car_Visit__c
        WHERE Car__c IN :carIds
        AND Visit__r.Status__c = 'Completed'
        GROUP BY Car__c
    ]) {
        carsWithCompletedVisits.add((Id) result.get('carId'));
    }

    for (Car__c car : Trigger.old) {
        if (carsWithCompletedVisits.contains(car.Id)) {
            car.addError(
                'This car cannot be deleted because it has a completed service visit. ' +
                'Set its Status to "Sold" or "Scrapped" instead.'
            );
        }
    }
}
