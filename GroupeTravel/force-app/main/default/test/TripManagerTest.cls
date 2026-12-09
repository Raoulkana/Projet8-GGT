@IsTest
private class TripManagerTest {

// =========================================
// CREATE TEST ACCOUNT
// =========================================
private static Account getTestAccount() {

    Account acc = new Account(
        Name = 'Test Account'
    );

    insert acc;

    return acc;
}

// =========================================
// CREATE TEST TRIP
// =========================================
private static Trip__c createTestTrip() {

    Account acc = getTestAccount();

    Trip__c trip = new Trip__c(
        Account__c = acc.Id,
        Trip_Title__c = 'Test Trip',
        Start_Date__c = Date.today().addDays(1),
        End_Date__c = Date.today().addDays(5),
        Description__c = 'Test Description',
        Discount_Percent__c = 5
    );

    insert trip;

    return trip;
}

// =========================================
// TEST CREATE TRIP
// =========================================
@IsTest
static void testCreateTrip() {

    Account acc = getTestAccount();

    Test.startTest();

    Trip__c trip = TripManager.createTrip(
        acc.Id,
        'Paris Vacation',
        Date.today().addDays(1),
        Date.today().addDays(5),
        'Holiday trip',
        5
    );

    Test.stopTest();

    System.assertNotEquals(null, trip.Id);

    Trip__c result = [
        SELECT Id, Trip_Title__c, Discount_Percent__c
        FROM Trip__c
        WHERE Id = :trip.Id
    ];

    System.assertEquals('Paris Vacation', result.Trip_Title__c);
    System.assertEquals(5, result.Discount_Percent__c);
}

// =========================================
// TEST NULL ACCOUNT
// =========================================
@IsTest
static void testCreateWithNullAccount() {

    try {

        TripManager.createTrip(
            null,
            'Test Trip',
            Date.today(),
            Date.today().addDays(2),
            'Description',
            5
        );

        System.assert(false, 'An exception was expected');

    } catch (Exception e) {

        System.assert(
            e.getMessage().contains('Account ID is required')
        );
    }
}

// =========================================
// TEST NULL DISCOUNT
// =========================================
@IsTest
static void testCreateWithNullDiscount() {

    Account acc = getTestAccount();

    try {

        TripManager.createTrip(
            acc.Id,
            'Test Trip',
            Date.today(),
            Date.today().addDays(2),
            'Description',
            null
        );

        System.assert(false, 'An exception was expected');

    } catch (Exception e) {

        System.assert(
            e.getMessage().contains('Discount Percent is required')
        );
    }
}

// =========================================
// TEST INVALID DISCOUNT
// =========================================
@IsTest
static void testCreateWithInvalidDiscount() {

    Account acc = getTestAccount();

    try {

        TripManager.createTrip(
            acc.Id,
            'Test Trip',
            Date.today(),
            Date.today().addDays(2),
            'Description',
            150
        );

        System.assert(false, 'An exception was expected');

    } catch (Exception e) {

        System.assert(
            e.getMessage().contains('Discount Percent must be between 0 and 100')
        );
    }
}

// =========================================
// TEST INVALID DATE
// =========================================
@IsTest
static void testCreateWithInvalidDate() {

    Account acc = getTestAccount();

    try {

        TripManager.createTrip(
            acc.Id,
            'Test Trip',
            Date.today().addDays(5),
            Date.today(),
            'Description',
            5
        );

        System.assert(false, 'An exception was expected');

    } catch (Exception e) {

        System.assert(
            e.getMessage().contains('End Date cannot be before Start Date')
        );
    }
}

// =========================================
// TEST UPDATE TRIP
// =========================================
@IsTest
static void testUpdateTrip() {

    Trip__c trip = createTestTrip();

    Test.startTest();

    Trip__c updatedTrip = TripManager.updateTrip(
        trip.Id,
        'Updated Trip',
        Date.today().addDays(2),
        Date.today().addDays(8),
        'Updated Description'
    );

    Test.stopTest();

    System.assertEquals('Updated Trip', updatedTrip.Trip_Title__c);
    System.assertEquals(
        'Updated Description',
        updatedTrip.Description__c
    );
}

// =========================================
// TEST UPDATE NULL ID
// =========================================
@IsTest
static void testUpdateWithNullId() {

    try {

        TripManager.updateTrip(
            null,
            'Test',
            Date.today(),
            Date.today().addDays(2),
            'Description'
        );

        System.assert(false, 'An exception was expected');

    } catch (Exception e) {

        System.assert(
            e.getMessage().contains('Trip ID is required')
        );
    }
}

// =========================================
// TEST DELETE TRIP
// =========================================
@IsTest
static void testDeleteTrip() {

    Trip__c trip = createTestTrip();

    Test.startTest();

    TripManager.deleteTrip(trip.Id);

    Test.stopTest();

    System.assertEquals(
        0,
        [SELECT COUNT() FROM Trip__c WHERE Id = :trip.Id]
    );
}

// =========================================
// TEST DELETE NULL ID
// =========================================
@IsTest
static void testDeleteWithNullId() {

    try {

        TripManager.deleteTrip(null);

        System.assert(false, 'An exception was expected');

    } catch (Exception e) {

        System.assert(
            e.getMessage().contains('Trip ID is required')
        );
    }
}

// =========================================
// TEST GET TRIP BY ID
// =========================================
@IsTest
static void testGetTripById() {

    Trip__c trip = createTestTrip();

    Test.startTest();

    Trip__c result = TripManager.getTripById(trip.Id);

    Test.stopTest();

    System.assertEquals(trip.Id, result.Id);
}

// =========================================
// TEST GET TRIP NULL ID
// =========================================
@IsTest
static void testGetTripByIdWithNullId() {

    try {

        TripManager.getTripById(null);

        System.assert(false, 'An exception was expected');

    } catch (Exception e) {

        System.assert(
            e.getMessage().contains('Trip ID is required')
        );
    }
}

// =========================================
// TEST GET TRIPS BY IDS
// =========================================
@IsTest
static void testGetTripsById() {

    Trip__c trip = createTestTrip();

    Test.startTest();

    List<Trip__c> results = TripManager.getTripsById(
        new List<Id>{trip.Id}
    );

    Test.stopTest();

    System.assertEquals(1, results.size());
}

// =========================================
// TEST GET TRIPS EMPTY LIST
// =========================================
@IsTest
static void testGetTripsByIdWithEmptyList() {

    try {

        TripManager.getTripsById(new List<Id>());

        System.assert(false, 'An exception was expected');

    } catch (Exception e) {

        System.assert(
            e.getMessage().contains('Trip IDs are required')
        );
    }
}

// =========================================
// TEST GET ALL TRIPS
// =========================================
@IsTest
static void testGetAllTrips() {

    createTestTrip();

    Test.startTest();

    List<Trip__c> results = TripManager.getAllTrips();

    Test.stopTest();

    System.assert(results.size() > 0);
}

}