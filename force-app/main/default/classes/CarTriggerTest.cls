@IsTest
private class CarTriggerTest {
    @IsTest
    static void blocksOnlyCarsWithCompletedServiceHistory() {
        Account customer = new Account(Name = 'Sample Fleet');
        Database.insert(customer, AccessLevel.SYSTEM_MODE);

        List<Car__c> cars = new List<Car__c>{
            new Car__c(
                Account__c = customer.Id,
                Car_Make__c = 'Sample',
                Car_Model__c = 'Model A',
                Year__c = 2022,
                VIN_Number__c = 'SAMPLEVIN00000001'
            ),
            new Car__c(
                Account__c = customer.Id,
                Car_Make__c = 'Sample',
                Car_Model__c = 'Model B',
                Year__c = 2022,
                VIN_Number__c = 'SAMPLEVIN00000002'
            ),
            new Car__c(
                Account__c = customer.Id,
                Car_Make__c = 'Sample',
                Car_Model__c = 'Model C',
                Year__c = 2022,
                VIN_Number__c = 'SAMPLEVIN00000003'
            )
        };
        Database.insert(cars, AccessLevel.SYSTEM_MODE);

        Visit__c completedVisit = new Visit__c(
            Account__c = customer.Id,
            Visit_Date__c = Date.today(),
            Status__c = 'Scheduled'
        );
        Visit__c scheduledVisit = new Visit__c(
            Account__c = customer.Id,
            Visit_Date__c = Date.today().addDays(1),
            Status__c = 'Scheduled'
        );
        Database.insert(
            new List<Visit__c>{ completedVisit, scheduledVisit },
            AccessLevel.SYSTEM_MODE
        );

        Database.insert(
            new List<Car_Visit__c>{
                new Car_Visit__c(
                    Visit__c = completedVisit.Id,
                    Car__c = cars[0].Id
                ),
                new Car_Visit__c(
                    Visit__c = scheduledVisit.Id,
                    Car__c = cars[1].Id
                )
            },
            AccessLevel.SYSTEM_MODE
        );
        completedVisit.Status__c = 'Completed';
        Database.update(completedVisit, AccessLevel.SYSTEM_MODE);

        Test.startTest();
        Database.DeleteResult[] results = Database.delete(cars, false);
        Test.stopTest();

        System.assertEquals(false, results[0].isSuccess());
        System.assert(results[0].getErrors()[0].getMessage().contains('completed service visit'));
        System.assertEquals(true, results[1].isSuccess());
        System.assertEquals(true, results[2].isSuccess());
    }
}
