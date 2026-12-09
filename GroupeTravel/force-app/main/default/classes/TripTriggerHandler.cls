public with sharing class TripTriggerHandler {

    /*
 * =========================
 * BEFORE INSERT
 * =========================
 */
public static void beforeInsert(List<Trip__c> newList) {

    if (newList == null || newList.isEmpty()) {
        return;
    }

    for (Trip__c trip : newList) {
        validateTrip(trip);
    }
}

/*
 * =========================
 * BEFORE UPDATE
 * =========================
 */
public static void beforeUpdate(
    List<Trip__c> newList,
    Map<Id, Trip__c> oldMap
) {

    if (newList == null || newList.isEmpty()) {
        return;
    }

    for (Trip__c trip : newList) {
        validateTrip(trip);
    }
}

/*
 * =========================
 * DATE VALIDATION
 * =========================
 */
public static void handleDateValidation(List<Trip__c> newList) {

    if (newList == null || newList.isEmpty()) {
        return;
    }

    for (Trip__c trip : newList) {
        validateTrip(trip);
    }
}

/*
 * =========================
 * MAIN VALIDATION
 * =========================
 */
private static void validateTrip(Trip__c trip) {

    if (trip == null) {
        return;
    }

    // START DATE REQUIRED
    if (trip.Start_Date__c == null) {
        trip.addError('Start Date is required');
    }

    // END DATE REQUIRED
    if (trip.End_Date__c == null) {
        trip.addError('End Date is required');
    }

    // DATE VALIDATION
    if (
        trip.Start_Date__c != null &&
        trip.End_Date__c != null &&
        trip.Start_Date__c > trip.End_Date__c
    ) {
        trip.addError(
            'End Date cannot be before Start Date'
        );
    }
}
}