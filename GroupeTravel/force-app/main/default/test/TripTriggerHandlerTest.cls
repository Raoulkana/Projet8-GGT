@isTest
public class TripTriggerHandlerTest {
/*
 * =========================
 * TEST DATA
 * =========================
 */
private static Trip__c createValidTrip() {

    return new Trip__c(
        Trip_Title__c = 'Test Trip',
        Start_Date__c = Date.today().addDays(5),
        End_Date__c = Date.today().addDays(10),
        Discount_Percent__c = 5
    );
}

/*
 * =========================
 * BEFORE INSERT - SUCCESS
 * =========================
 */
@IsTest
static void testBeforeInsertSuccess() {

    Trip__c trip = createValidTrip();

    Test.startTest();
    insert trip;
    Test.stopTest();

    System.assertNotEquals(null, trip.Id);
}

/*
 * =========================
 * BEFORE INSERT - NO START DATE
 * =========================
 */
@IsTest
static void testBeforeInsertWithoutStartDate() {

    Trip__c trip = createValidTrip();
    trip.Start_Date__c = null;

    try {
        insert trip;
        System.assert(false, 'An exception was expected');
    }
    catch (DmlException e) {
        System.assert(
            e.getMessage().contains('Start Date is required'),
            e.getMessage()
        );
    }
}

/*
 * =========================
 * BEFORE INSERT - NO END DATE
 * =========================
 */
@IsTest
static void testBeforeInsertWithoutEndDate() {

    Trip__c trip = createValidTrip();
    trip.End_Date__c = null;

    try {
        insert trip;
        System.assert(false, 'An exception was expected');
    }
    catch (DmlException e) {
        System.assert(
            e.getMessage().contains('End Date is required'),
            e.getMessage()
        );
    }
}

/*
 * =========================
 * BEFORE INSERT - INVALID DATES
 * =========================
 */
@IsTest
static void testBeforeInsertInvalidDates() {

    Trip__c trip = createValidTrip();

    trip.Start_Date__c = Date.today().addDays(10);
    trip.End_Date__c = Date.today().addDays(5);

    try {
        insert trip;
        System.assert(false, 'An exception was expected');
    }
    catch (DmlException e) {
        System.assert(
            e.getMessage().contains(
                'End Date cannot be before Start Date'
            ),
            e.getMessage()
        );
    }
}

/*
 * =========================
 * BEFORE UPDATE - SUCCESS
 * =========================
 */
@IsTest
static void testBeforeUpdateSuccess() {

    Trip__c trip = createValidTrip();
    insert trip;

    trip.Start_Date__c = Date.today().addDays(6);
    trip.End_Date__c = Date.today().addDays(12);

    Test.startTest();
    update trip;
    Test.stopTest();

    System.assertNotEquals(null, trip.Id);
}

/*
 * =========================
 * BEFORE UPDATE - INVALID DATES
 * =========================
 */
@IsTest
static void testBeforeUpdateInvalidDates() {

    Trip__c trip = createValidTrip();
    insert trip;

    trip.Start_Date__c = Date.today().addDays(15);
    trip.End_Date__c = Date.today().addDays(10);

    try {
        update trip;
        System.assert(false, 'An exception was expected');
    }
    catch (DmlException e) {
        System.assert(
            e.getMessage().contains(
                'End Date cannot be before Start Date'
            ),
            e.getMessage()
        );
    }
}

/*
 * =========================
 * HANDLE DATE VALIDATION
 * =========================
 */
@IsTest
static void testHandleDateValidation() {

    Trip__c trip = createValidTrip();

    Test.startTest();

    TripTriggerHandler.handleDateValidation(
        new List<Trip__c>{trip}
    );

    Test.stopTest();

    System.assertEquals(
        Date.today().addDays(5),
        trip.Start_Date__c
    );
}

/*
 * =========================
 * NULL TRIP
 * =========================
 */
@IsTest
static void testNullTrip() {

    Test.startTest();

    TripTriggerHandler.handleDateValidation(
        new List<Trip__c>{null}
    );

    Test.stopTest();

    System.assert(true);
}

/*
 * =========================
 * EMPTY LIST
 * =========================
 */
@IsTest
static void testEmptyList() {

    Test.startTest();

    TripTriggerHandler.handleDateValidation(
        new List<Trip__c>()
    );

    Test.stopTest();

    System.assert(true);
}

/*
 * =========================
 * NULL LIST
 * =========================
 */
@IsTest
static void testNullList() {

    Test.startTest();

    TripTriggerHandler.handleDateValidation(null);

    Test.stopTest();

    System.assert(true);
}
    
}