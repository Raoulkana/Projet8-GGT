/**
 * CRUD sécurisé sur l'objet Trip__c.
 * Modèle : Trip Name (auto-numéro), Status__c, Destination__c, StartDate__c,
 * EndDate__c, NumberOfParticipant__c, TotalCost__c, Account__c, Opportunity__c.
 * Toutes les opérations s'exécutent en USER_MODE (droits CRUD/FLS de l'utilisateur).
 */
public with sharing class TripManager {

    private static final String STATUS_UPCOMING = 'A venir';
    private static final Integer MAX_TRIPS = 200;

    // =========================
    // CREATE TRIP
    // =========================
    @AuraEnabled
    public static Trip__c createTrip(
        Id accountId,
        String destination,
        Date startDate,
        Date endDate,
        Integer numberOfParticipants,
        Decimal totalCost
    ) {

        if (accountId == null) {
            throw new TripException('Account ID is required');
        }

        validateCommon(destination, startDate, endDate, numberOfParticipants, totalCost);

        Trip__c trip = new Trip__c(
            Account__c = accountId,
            Status__c = STATUS_UPCOMING,
            Destination__c = destination.trim(),
            StartDate__c = startDate,
            EndDate__c = endDate,
            NumberOfParticipant__c = numberOfParticipants,
            TotalCost__c = totalCost
        );

        Database.insert(trip, AccessLevel.USER_MODE);

        return getTripById(trip.Id);
    }

    // =========================
    // UPDATE TRIP
    // =========================
    @AuraEnabled
    public static Trip__c updateTrip(
        Id tripId,
        String destination,
        Date startDate,
        Date endDate,
        Integer numberOfParticipants,
        Decimal totalCost,
        String status
    ) {

        if (tripId == null) {
            throw new TripException('Trip ID is required');
        }

        validateCommon(destination, startDate, endDate, numberOfParticipants, totalCost);

        Trip__c trip = getTripById(tripId);

        trip.Destination__c = destination.trim();
        trip.StartDate__c = startDate;
        trip.EndDate__c = endDate;
        trip.NumberOfParticipant__c = numberOfParticipants;
        trip.TotalCost__c = totalCost;

        if (String.isNotBlank(status)) {
            trip.Status__c = status;
        }

        Database.update(trip, AccessLevel.USER_MODE);

        return getTripById(trip.Id);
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
            SELECT Id, Name, Status__c, Destination__c, StartDate__c, EndDate__c,
                   NumberOfParticipant__c, TotalCost__c, Account__c, Opportunity__c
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
            SELECT Id, Name, Status__c, Destination__c, StartDate__c, EndDate__c,
                   NumberOfParticipant__c, TotalCost__c, Account__c, Opportunity__c
            FROM Trip__c
            WHERE Id IN :tripIds
            WITH USER_MODE
            LIMIT :MAX_TRIPS
        ];
    }

    // =========================
    // GET ALL TRIPS (limité pour respecter les governor limits)
    // =========================
    @AuraEnabled(cacheable=true)
    public static List<Trip__c> getAllTrips() {

        return [
            SELECT Id, Name, Status__c, Destination__c, StartDate__c, EndDate__c,
                   NumberOfParticipant__c, TotalCost__c, Account__c, Opportunity__c
            FROM Trip__c
            WITH USER_MODE
            ORDER BY CreatedDate DESC
            LIMIT :MAX_TRIPS
        ];
    }

    // =========================
    // VALIDATION COMMUNE
    // =========================
    private static void validateCommon(
        String destination,
        Date startDate,
        Date endDate,
        Integer numberOfParticipants,
        Decimal totalCost
    ) {

        if (String.isBlank(destination)) {
            throw new TripException('Destination is required');
        }

        if (startDate == null) {
            throw new TripException('Start Date is required');
        }

        if (endDate == null) {
            throw new TripException('End Date is required');
        }

        if (endDate <= startDate) {
            throw new TripException('End Date must be after Start Date');
        }

        if (numberOfParticipants == null || numberOfParticipants <= 0) {
            throw new TripException('Number of participants must be greater than 0');
        }

        if (totalCost != null && totalCost < 0) {
            throw new TripException('Total Cost cannot be negative');
        }
    }
}
