public with sharing class TripTriggerHandler {

    // Bloque la sauvegarde si la date de fin n'est pas postérieure à la date de début
    public static void validateDates(List<Trip__c> trips) {
        for (Trip__c trip : trips) {
            if (
                trip.Start_Date__c != null &&
                trip.End_Date__c != null &&
                trip.End_Date__c <= trip.Start_Date__c
            ) {
                trip.addError('La date de fin doit être postérieure à la date de début.');
            }
        }
    }
}
