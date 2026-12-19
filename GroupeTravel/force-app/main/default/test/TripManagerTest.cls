@IsTest
private class TripManagerTest {

    // ==========================================
    // TEST DATA
    // ==========================================
    @TestSetup
    static void setupTestData() {

        Account acc = new Account(Name = 'Account Trip Test');
        insert acc;

        insert new Trip__c(
            Account__c = acc.Id,
            Status__c = 'A venir',
            Destination__c = 'Paris',
            StartDate__c = Date.today().addDays(1),
            EndDate__c = Date.today().addDays(5),
            NumberOfParticipant__c = 12,
            TotalCost__c = 3000
        );
    }

    private static Account getAccount() {
        return [SELECT Id FROM Account WHERE Name = 'Account Trip Test' LIMIT 1];
    }

    private static Trip__c getTrip() {
        return [SELECT Id FROM Trip__c LIMIT 1];
    }

    // ==========================================
    // CREATE
    // ==========================================
    @IsTest
    static void testCreateTrip() {

        Test.startTest();
        Trip__c trip = TripManager.createTrip(
            getAccount().Id,
            'Rome',
            Date.today().addDays(10),
            Date.today().addDays(15),
            20,
            5000
        );
        Test.stopTest();

        System.assertNotEquals(null, trip.Id);
        System.assertEquals('A venir', trip.Status__c);
        System.assertEquals('Rome', trip.Destination__c);
        System.assertEquals(20, trip.NumberOfParticipant__c);
        System.assertEquals(5000, trip.TotalCost__c);
    }

    @IsTest
    static void testCreateTripWithoutAccount() {
        assertCreateFails(null, 'Rome', Date.today().addDays(1), Date.today().addDays(2), 5, 'Account ID');
    }

    @IsTest
    static void testCreateTripWithoutDestination() {
        assertCreateFails(getAccount().Id, ' ', Date.today().addDays(1), Date.today().addDays(2), 5, 'Destination');
    }

    @IsTest
    static void testCreateTripWithoutDates() {
        assertCreateFails(getAccount().Id, 'Rome', null, Date.today().addDays(2), 5, 'Start Date');
        assertCreateFails(getAccount().Id, 'Rome', Date.today().addDays(1), null, 5, 'End Date');
    }

    @IsTest
    static void testCreateTripEndBeforeStart() {
        assertCreateFails(getAccount().Id, 'Rome', Date.today().addDays(5), Date.today().addDays(2), 5, 'after Start Date');
    }

    @IsTest
    static void testCreateTripInvalidParticipants() {
        assertCreateFails(getAccount().Id, 'Rome', Date.today().addDays(1), Date.today().addDays(2), 0, 'participants');
        assertCreateFails(getAccount().Id, 'Rome', Date.today().addDays(1), Date.today().addDays(2), null, 'participants');
    }

    @IsTest
    static void testCreateTripNegativeCost() {
        try {
            TripManager.createTrip(
                getAccount().Id, 'Rome', Date.today().addDays(1),
                Date.today().addDays(2), 5, -10
            );
            System.assert(false, 'Une exception était attendue');
        } catch (TripException e) {
            System.assert(e.getMessage().contains('negative'));
        }
    }

    private static void assertCreateFails(
        Id accountId, String destination, Date startDate, Date endDate,
        Integer participants, String expectedMessage
    ) {
        try {
            TripManager.createTrip(accountId, destination, startDate, endDate, participants, 100);
            System.assert(false, 'Une exception était attendue');
        } catch (TripException e) {
            System.assert(e.getMessage().contains(expectedMessage), e.getMessage());
        }
    }

    // ==========================================
    // UPDATE
    // ==========================================
    @IsTest
    static void testUpdateTrip() {

        Trip__c trip = getTrip();

        Test.startTest();
        Trip__c updated = TripManager.updateTrip(
            trip.Id,
            'Lisbonne',
            Date.today().addDays(20),
            Date.today().addDays(26),
            30,
            8000,
            'En cours'
        );
        Test.stopTest();

        System.assertEquals('Lisbonne', updated.Destination__c);
        System.assertEquals(30, updated.NumberOfParticipant__c);
        System.assertEquals(8000, updated.TotalCost__c);
        System.assertEquals('En cours', updated.Status__c);
    }

    @IsTest
    static void testUpdateTripWithoutId() {
        try {
            TripManager.updateTrip(null, 'Rome', Date.today().addDays(1), Date.today().addDays(2), 5, 100, null);
            System.assert(false, 'Une exception était attendue');
        } catch (TripException e) {
            System.assert(e.getMessage().contains('Trip ID'));
        }
    }

    // ==========================================
    // DELETE
    // ==========================================
    @IsTest
    static void testDeleteTrip() {

        Trip__c trip = getTrip();

        Test.startTest();
        TripManager.deleteTrip(trip.Id);
        Test.stopTest();

        System.assertEquals(0, [SELECT COUNT() FROM Trip__c WHERE Id = :trip.Id]);
    }

    @IsTest
    static void testDeleteTripWithoutId() {
        try {
            TripManager.deleteTrip(null);
            System.assert(false, 'Une exception était attendue');
        } catch (TripException e) {
            System.assert(e.getMessage().contains('Trip ID'));
        }
    }

    // ==========================================
    // GET
    // ==========================================
    @IsTest
    static void testGetTripById() {

        Trip__c trip = getTrip();

        Trip__c result = TripManager.getTripById(trip.Id);

        System.assertEquals(trip.Id, result.Id);
        System.assertEquals('Paris', result.Destination__c);
        System.assertEquals(12, result.NumberOfParticipant__c);
    }

    @IsTest
    static void testGetTripByIdNotFound() {

        Trip__c trip = getTrip();
        Id deletedId = trip.Id;
        delete trip;

        try {
            TripManager.getTripById(deletedId);
            System.assert(false, 'Une exception était attendue');
        } catch (TripException e) {
            System.assert(e.getMessage().contains('not found'));
        }
    }

    @IsTest
    static void testGetTripByIdNull() {
        try {
            TripManager.getTripById(null);
            System.assert(false, 'Une exception était attendue');
        } catch (TripException e) {
            System.assert(e.getMessage().contains('Trip ID'));
        }
    }

    @IsTest
    static void testGetTripsById() {

        List<Trip__c> results = TripManager.getTripsById(new List<Id>{ getTrip().Id });

        System.assertEquals(1, results.size());
    }

    @IsTest
    static void testGetTripsByIdEmptyList() {
        try {
            TripManager.getTripsById(new List<Id>());
            System.assert(false, 'Une exception était attendue');
        } catch (TripException e) {
            System.assert(e.getMessage().contains('Trip IDs'));
        }
    }

    @IsTest
    static void testGetAllTrips() {

        List<Trip__c> results = TripManager.getAllTrips();

        System.assertEquals(1, results.size());
        System.assertEquals('Paris', results[0].Destination__c);
    }
}
