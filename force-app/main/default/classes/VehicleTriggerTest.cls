@IsTest
private class VehicleTriggerTest {
    @IsTest
    static void blocksOnlyVehiclesWithCompletedServiceHistory() {
        Account customer = new Account(
            Name = 'Sample Fleet'
        );
        Database.insert(customer, AccessLevel.SYSTEM_MODE);

        List<Vehicle__c> vehicles = new List<Vehicle__c>{
            new Vehicle__c(
                Name = 'Completed History Vehicle',
                Customer__c = customer.Id,
                Make__c = 'Sample',
                Model__c = 'Model A',
                Year__c = 2022,
                VIN__c = 'SAMPLEVN000000101',
                Status__c = 'Active'
            ),
            new Vehicle__c(
                Name = 'Scheduled History Vehicle',
                Customer__c = customer.Id,
                Make__c = 'Sample',
                Model__c = 'Model B',
                Year__c = 2022,
                VIN__c = 'SAMPLEVN000000102',
                Status__c = 'Active'
            ),
            new Vehicle__c(
                Name = 'No History Vehicle',
                Customer__c = customer.Id,
                Make__c = 'Sample',
                Model__c = 'Model C',
                Year__c = 2022,
                VIN__c = 'SAMPLEVN000000103',
                Status__c = 'Active'
            )
        };
        Database.insert(vehicles, AccessLevel.SYSTEM_MODE);

        ServiceVisit__c completedVisit = new ServiceVisit__c(
            Customer__c = customer.Id,
            Visit_Date__c = Date.today(),
            Status__c = 'Scheduled'
        );
        ServiceVisit__c scheduledVisit = new ServiceVisit__c(
            Customer__c = customer.Id,
            Visit_Date__c = Date.today().addDays(1),
            Status__c = 'Scheduled'
        );
        Database.insert(
            new List<ServiceVisit__c>{ completedVisit, scheduledVisit },
            AccessLevel.SYSTEM_MODE
        );

        Database.insert(
            new List<ServiceVisitVehicle__c>{
                new ServiceVisitVehicle__c(
                    Service_Visit__c = completedVisit.Id,
                    Vehicle__c = vehicles[0].Id
                ),
                new ServiceVisitVehicle__c(
                    Service_Visit__c = scheduledVisit.Id,
                    Vehicle__c = vehicles[1].Id
                )
            },
            AccessLevel.SYSTEM_MODE
        );
        completedVisit.Status__c = 'Completed';
        Database.update(completedVisit, AccessLevel.SYSTEM_MODE);

        Test.startTest();
        Database.DeleteResult[] results = Database.delete(
            vehicles,
            false,
            AccessLevel.SYSTEM_MODE
        );
        Test.stopTest();

        System.assertEquals(false, results[0].isSuccess());
        System.assert(results[0].getErrors()[0].getMessage().contains('completed service visit'));
        System.assertEquals(true, results[1].isSuccess());
        System.assertEquals(true, results[2].isSuccess());
    }
}
