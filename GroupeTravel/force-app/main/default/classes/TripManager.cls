public with sharing class TripManager {

    // =========================
    // CREATE TRIP
    // =========================
    @AuraEnabled
    public static Trip__c createTrip(
        Id accountId,
        String name,
        Date startDate,
        Date endDate,
        String description
    ) {

        validateCreate(accountId, name, startDate, endDate);

        Trip__c trip = new Trip__c(
            Account__c = accountId,
            Name = name,
            Start_Date__c = startDate,
            End_Date__c = endDate,
            Description__c = description
        );

        Database.insert(trip, AccessLevel.USER_MODE);

        return trip;
    }

    // =========================
    // UPDATE TRIP
    // =========================
    @AuraEnabled
    public static Trip__c updateTrip(
        Id tripId,
        String name,
        Date startDate,
        Date endDate,
        String description
    ) {

        if (tripId == null) {
            throw new TripException('Trip ID is required');
        }

        validateCommon(name, startDate, endDate);

        Trip__c trip = getTripById(tripId);

        trip.Name = name;
        trip.Start_Date__c = startDate;
        trip.End_Date__c = endDate;
        trip.Description__c = description;

        Database.update(trip, AccessLevel.USER_MODE);

        return trip;
    }

    // =========================
    // DELETE TRIP
    // =========================
    @AuraEnabled
    public static void deleteTrip(Id tripId) {

        if (tripId == null) {
            throw new TripException('Trip ID is required');
        }

        Trip__c trip = getTripById(tripId);

        Database.delete(trip, AccessLevel.USER_MODE);
    }

    // =========================
    // GET BY ID
    // =========================
    @AuraEnabled(cacheable=true)
    public static Trip__c getTripById(Id tripId) {

        if (tripId == null) {
            throw new TripException('Trip ID is required');
        }

        List<Trip__c> trips = [
            SELECT Id, Name, Account__c,
                   Start_Date__c, End_Date__c,
                   Description__c
            FROM Trip__c
            WHERE Id = :tripId
            WITH USER_MODE
            LIMIT 1
        ];

        if (trips.isEmpty()) {
            throw new TripException('Trip not found');
        }

        return trips[0];
    }

    // =========================
    // GET MULTIPLE
    // =========================
    @AuraEnabled(cacheable=true)
    public static List<Trip__c> getTripsById(List<Id> tripIds) {

        if (tripIds == null || tripIds.isEmpty()) {
            throw new TripException('Trip IDs are required');
        }

        return [
            SELECT Id, Name, Account__c,
                   Start_Date__c, End_Date__c,
                   Description__c
            FROM Trip__c
            WHERE Id IN :tripIds
            WITH USER_MODE
        ];
    }

    // =========================
    // GET ALL TRIPS
    // =========================
    @AuraEnabled(cacheable=true)
    public static List<Trip__c> getAllTrips() {

        return [
            SELECT Id, Name, Account__c,
                   Start_Date__c, End_Date__c,
                   Description__c
            FROM Trip__c
            WITH USER_MODE
            ORDER BY CreatedDate DESC
        ];
    }

    // =========================
    // VALIDATION CREATE
    // =========================
    private static void validateCreate(
        Id accountId,
        String name,
        Date startDate,
        Date endDate
    ) {

        if (accountId == null) {
            throw new TripException('Account ID is required');
        }

        validateCommon(name, startDate, endDate);
    }

    // =========================
    // COMMON VALIDATION
    // =========================
    private static void validateCommon(
        String name,
        Date startDate,
        Date endDate
    ) {

        if (String.isBlank(name)) {
            throw new TripException('Trip Name is required');
        }

        if (startDate == null) {
            throw new TripException('Start Date is required');
        }

        if (endDate == null) {
            throw new TripException('End Date is required');
        }

        if (endDate < startDate) {
            throw new TripException(
                'End Date cannot be before Start Date'
            );
        }
    }
}