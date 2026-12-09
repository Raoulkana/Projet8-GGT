@IsTest
private class TripManagerTest {

    // =========================================
    // TEST DATA
    // =========================================
    @TestSetup
    static void setupTestData() {

        Account acc = new Account(
            Name = 'Test Account'
        );

        insert acc;
    }

    // =========================================
    // HELPER : GET ACCOUNT
    // =========================================
    private static Account getTestAccount() {

        return [
            SELECT Id, Name
            FROM Account
            WHERE Name = 'Test Account'
            LIMIT 1
        ];
    }

    // =========================================
    // HELPER : CREATE TEST TRIP
    // =========================================
    private static Trip__c createTestTrip() {

        Account acc = getTestAccount();

        Trip__c trip = new Trip__c(
            Account__c = acc.Id,
            Trip_Title__c = 'Paris Trip',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(5),
            Description__c = 'Test description',
            Discount_Percent__c = 10
        );

        insert trip;

        return trip;
    }

    // =========================================
    // 1. TEST CREATE TRIP
    // =========================================
    @IsTest
    static void testCreateTrip() {

        Account acc = getTestAccount();

        Test.startTest();

        Trip__c trip = TripManager.createTrip(
            acc.Id,
            'London Trip',
            Date.today(),
            Date.today().addDays(7),
            'London vacation',
            15
        );

        Test.stopTest();

        System.assertNotEquals(
            null,
            trip.Id,
            'Trip should be created successfully'
        );

        Trip__c result = [
            SELECT Id, Trip_Title__c, Account__c,
                   Start_Date__c, End_Date__c,
                   Description__c, Discount_Percent__c
            FROM Trip__c
            WHERE Id = :trip.Id
        ];

        System.assertEquals('London Trip', result.Trip_Title__c);
        System.assertEquals(acc.Id, result.Account__c);
        System.assertEquals(15, result.Discount_Percent__c);
        System.assertEquals('London vacation', result.Description__c);
    }

    // =========================================
    // 2. TEST CREATE WITH NULL ACCOUNT
    // =========================================
    @IsTest
    static void testCreateWithNullAccount() {

        Boolean exceptionThrown = false;

        Test.startTest();

        try {

            TripManager.createTrip(
                null,
                'Paris Trip',
                Date.today(),
                Date.today().addDays(5),
                'Description',
                10
            );

        } catch (Exception e) {

            exceptionThrown = true;

            System.assert(
                e.getMessage().contains('Account ID is required')
            );
        }

        Test.stopTest();

        System.assert(
            exceptionThrown,
            'An exception should be thrown when Account ID is null'
        );
    }

    // =========================================
    // 3. TEST CREATE WITH INVALID DISCOUNT
    // =========================================
    @IsTest
    static void testCreateWithInvalidDiscount() {

        Account acc = getTestAccount();

        Boolean exceptionThrown = false;

        Test.startTest();

        try {

            TripManager.createTrip(
                acc.Id,
                'Paris Trip',
                Date.today(),
                Date.today().addDays(5),
                'Description',
                120
            );

        } catch (Exception e) {

            exceptionThrown = true;

            System.assert(
                e.getMessage().contains(
                    'Discount Percent must be between 0 and 100'
                )
            );
        }

        Test.stopTest();

        System.assert(exceptionThrown);
    }

    // =========================================
    // 4. TEST CREATE WITH NULL DISCOUNT
    // =========================================
    @IsTest
    static void testCreateWithNullDiscount() {

        Account acc = getTestAccount();

        Boolean exceptionThrown = false;

        Test.startTest();

        try {

            TripManager.createTrip(
                acc.Id,
                'Paris Trip',
                Date.today(),
                Date.today().addDays(5),
                'Description',
                null
            );

        } catch (Exception e) {

            exceptionThrown = true;

            System.assert(
                e.getMessage().contains(
                    'Discount Percent is required'
                )
            );
        }

        Test.stopTest();

        System.assert(exceptionThrown);
    }

    // =========================================
    // 5. TEST CREATE WITH INVALID DATE
    // =========================================
    @IsTest
    static void testCreateWithInvalidDate() {

        Account acc = getTestAccount();

        Boolean exceptionThrown = false;

        Test.startTest();

        try {

            TripManager.createTrip(
                acc.Id,
                'Paris Trip',
                Date.today().addDays(10),
                Date.today(),
                'Description',
                10
            );

        } catch (Exception e) {

            exceptionThrown = true;

            System.assert(
                e.getMessage().contains(
                    'End Date cannot be before Start Date'
                )
            );
        }

        Test.stopTest();

        System.assert(exceptionThrown);
    }

    // =========================================
    // 6. TEST UPDATE TRIP
    // =========================================
    @IsTest
    static void testUpdateTrip() {

        Trip__c trip = createTestTrip();

        Test.startTest();

        Trip__c updatedTrip = TripManager.updateTrip(
            trip.Id,
            'Updated Paris Trip',
            Date.today(),
            Date.today().addDays(10),
            'Updated description'
        );

        Test.stopTest();

        System.assertEquals(
            'Updated Paris Trip',
            updatedTrip.Trip_Title__c
        );

        System.assertEquals(
            'Updated description',
            updatedTrip.Description__c
        );

        System.assertEquals(
            Date.today().addDays(10),
            updatedTrip.End_Date__c
        );
    }

    // =========================================
    // 7. TEST UPDATE WITH NULL ID
    // =========================================
    @IsTest
    static void testUpdateWithNullId() {

        Boolean exceptionThrown = false;

        Test.startTest();

        try {

            TripManager.updateTrip(
                null,
                'Updated Trip',
                Date.today(),
                Date.today().addDays(5),
                'Description'
            );

        } catch (Exception e) {

            exceptionThrown = true;

            System.assert(
                e.getMessage().contains('Trip ID is required')
            );
        }

        Test.stopTest();

        System.assert(exceptionThrown);
    }

    // =========================================
    // 8. TEST DELETE TRIP
    // =========================================
    @IsTest
    static void testDeleteTrip() {

        Trip__c trip = createTestTrip();

        Test.startTest();

        TripManager.deleteTrip(trip.Id);

        Test.stopTest();

        List<Trip__c> result = [
            SELECT Id
            FROM Trip__c
            WHERE Id = :trip.Id
        ];

        System.assertEquals(
            0,
            result.size(),
            'Trip should be deleted successfully'
        );
    }

    // =========================================
    // 9. TEST DELETE WITH NULL ID
    // =========================================
    @IsTest
    static void testDeleteWithNullId() {

        Boolean exceptionThrown = false;

        Test.startTest();

        try {

            TripManager.deleteTrip(null);

        } catch (Exception e) {

            exceptionThrown = true;

            System.assert(
                e.getMessage().contains('Trip ID is required')
            );
        }

        Test.stopTest();

        System.assert(exceptionThrown);
    }

    // =========================================
    // 10. TEST GET TRIP BY ID
    // =========================================
    @IsTest
    static void testGetTripById() {

        Trip__c trip = createTestTrip();

        Test.startTest();

        Trip__c result = TripManager.getTripById(trip.Id);

        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(trip.Id, result.Id);
        System.assertEquals('Paris Trip', result.Trip_Title__c);
    }

    // =========================================
    // 11. TEST GET TRIP WITH NULL ID
    // =========================================
    @IsTest
    static void testGetTripByIdWithNullId() {

        Boolean exceptionThrown = false;

        Test.startTest();

        try {

            TripManager.getTripById(null);

        } catch (Exception e) {

            exceptionThrown = true;

            System.assert(
                e.getMessage().contains('Trip ID is required')
            );
        }

        Test.stopTest();

        System.assert(exceptionThrown);
    }

    // =========================================
    // 12. TEST GET MULTIPLE TRIPS
    // =========================================
    @IsTest
    static void testGetTripsById() {

        Trip__c trip1 = createTestTrip();
        Trip__c trip2 = createTestTrip();

        List<Id> tripIds = new List<Id>{
            trip1.Id,
            trip2.Id
        };

        Test.startTest();

        List<Trip__c> results = TripManager.getTripsById(tripIds);

        Test.stopTest();

        System.assertEquals(
            2,
            results.size(),
            'Two trips should be returned'
        );
    }

    // =========================================
    // 13. TEST GET MULTIPLE WITH EMPTY LIST
    // =========================================
    @IsTest
    static void testGetTripsByIdWithEmptyList() {

        Boolean exceptionThrown = false;

        Test.startTest();

        try {

            TripManager.getTripsById(new List<Id>());

        } catch (Exception e) {

            exceptionThrown = true;

            System.assert(
                e.getMessage().contains('Trip IDs are required')
            );
        }

        Test.stopTest();

        System.assert(exceptionThrown);
    }

    // =========================================
    // 14. TEST GET ALL TRIPS
    // =========================================
    @IsTest
    static void testGetAllTrips() {

        createTestTrip();
        createTestTrip();

        Test.startTest();

        List<Trip__c> results = TripManager.getAllTrips();

        Test.stopTest();

        System.assert(
            results.size() >= 2,
            'At least two trips should be returned'
        );
    }
}