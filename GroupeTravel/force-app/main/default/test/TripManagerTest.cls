@isTest
private class TripManagerTest {

    // =========================
    // TEST DATA
    // =========================
    @testSetup
    static void setupTestData() {

        Account acc = new Account(
            Name = 'GlobalGroupTravel Test'
        );

        insert acc;

        Trip__c trip = new Trip__c(
            Name = 'Voyage Paris',
            Account__c = acc.Id,
            Start_Date__c = Date.today().addDays(10),
            End_Date__c = Date.today().addDays(20),
            Description__c = 'Voyage de test'
        );

        insert trip;
    }

    // =========================
    // TEST CREATE
    // =========================
    @isTest
    static void testCreateTrip() {

        Account acc = [
            SELECT Id
            FROM Account
            LIMIT 1
        ];

        Test.startTest();

        Trip__c trip = TripManager.createTrip(
            acc.Id,
            'Voyage Londres',
            Date.today().addDays(15),
            Date.today().addDays(25),
            'Voyage professionnel'
        );

        Test.stopTest();

        System.assertNotEquals(
            null,
            trip.Id,
            'Le voyage doit être créé'
        );

        System.assertEquals(
            'Voyage Londres',
            trip.Name
        );
    }

    // =========================
    // TEST GET BY ID
    // =========================
    @isTest
    static void testGetTripById() {

        Trip__c existingTrip = [
            SELECT Id
            FROM Trip__c
            LIMIT 1
        ];

        Test.startTest();

        Trip__c result = TripManager.getTripById(
            existingTrip.Id
        );

        Test.stopTest();

        System.assertEquals(
            existingTrip.Id,
            result.Id
        );

        System.assertEquals(
            'Voyage Paris',
            result.Name
        );
    }

    // =========================
    // TEST GET MULTIPLE
    // =========================
    @isTest
    static void testGetTripsById() {

        List<Trip__c> existingTrips = [
            SELECT Id
            FROM Trip__c
        ];

        Set<Id> tripIds = new Set<Id>();

        for (Trip__c trip : existingTrips) {
            tripIds.add(trip.Id);
        }

        Test.startTest();

        List<Trip__c> results = TripManager.getTripsById(
            new List<Id>(tripIds)
        );

        Test.stopTest();

        System.assertEquals(
            1,
            results.size(),
            'Un voyage doit être retourné'
        );
    }

    // =========================
    // TEST GET ALL
    // =========================
    @isTest
    static void testGetAllTrips() {

        Test.startTest();

        List<Trip__c> results = TripManager.getAllTrips();

        Test.stopTest();

        System.assertEquals(
            1,
            results.size()
        );
    }

    // =========================
    // TEST UPDATE
    // =========================
    @isTest
    static void testUpdateTrip() {

        Trip__c existingTrip = [
            SELECT Id
            FROM Trip__c
            LIMIT 1
        ];

        Test.startTest();

        Trip__c updatedTrip = TripManager.updateTrip(
            existingTrip.Id,
            'Voyage Madrid',
            Date.today().addDays(30),
            Date.today().addDays(40),
            'Voyage modifié'
        );

        Test.stopTest();

        System.assertEquals(
            'Voyage Madrid',
            updatedTrip.Name
        );

        System.assertEquals(
            'Voyage modifié',
            updatedTrip.Description__c
        );
    }

    // =========================
    // TEST DELETE
    // =========================
    @isTest
    static void testDeleteTrip() {

        Trip__c existingTrip = [
            SELECT Id
            FROM Trip__c
            LIMIT 1
        ];

        Test.startTest();

        TripManager.deleteTrip(existingTrip.Id);

        Test.stopTest();

        List<Trip__c> deletedTrips = [
            SELECT Id
            FROM Trip__c
            WHERE Id = :existingTrip.Id
        ];

        System.assertEquals(
            0,
            deletedTrips.size(),
            'Le voyage doit être supprimé'
        );
    }

    // =========================
    // TEST VALIDATION NAME
    // =========================
    @isTest
    static void testCreateTripWithoutName() {

        Account acc = [
            SELECT Id
            FROM Account
            LIMIT 1
        ];

        try {

            TripManager.createTrip(
                acc.Id,
                '',
                Date.today().addDays(10),
                Date.today().addDays(20),
                'Test'
            );

            System.assert(false, 'Une exception était attendue');

        } catch (TripException e) {

            System.assert(
                e.getMessage().contains('Trip Name is required')
            );
        }
    }

    // =========================
    // TEST VALIDATION ACCOUNT
    // =========================
    @isTest
    static void testCreateTripWithoutAccount() {

        try {

            TripManager.createTrip(
                null,
                'Voyage Rome',
                Date.today().addDays(10),
                Date.today().addDays(20),
                'Test'
            );

            System.assert(false, 'Une exception était attendue');

        } catch (TripException e) {

            System.assert(
                e.getMessage().contains('Account ID is required')
            );
        }
    }

    // =========================
    // TEST INVALID DATES
    // =========================
    @isTest
    static void testCreateTripWithInvalidDates() {

        Account acc = [
            SELECT Id
            FROM Account
            LIMIT 1
        ];

        try {

            TripManager.createTrip(
                acc.Id,
                'Voyage invalide',
                Date.today().addDays(20),
                Date.today().addDays(10),
                'Test'
            );

            System.assert(false, 'Une exception était attendue');

        } catch (TripException e) {

            System.assert(
                e.getMessage().contains(
                    'End Date cannot be before Start Date'
                )
            );
        }
    }

    // =========================
    // TEST NULL TRIP ID
    // =========================
    @isTest
    static void testGetTripWithoutId() {

        try {

            TripManager.getTripById(null);

            System.assert(false, 'Une exception était attendue');

        } catch (TripException e) {

            System.assert(
                e.getMessage().contains('Trip ID is required')
            );
        }
    }

    // =========================
    // TEST EMPTY LIST
    // =========================
    @isTest
    static void testGetTripsWithEmptyList() {

        try {

            TripManager.getTripsById(new List<Id>());

            System.assert(false, 'Une exception était attendue');

        } catch (TripException e) {

            System.assert(
                e.getMessage().contains('Trip IDs are required')
            );
        }
    }
}