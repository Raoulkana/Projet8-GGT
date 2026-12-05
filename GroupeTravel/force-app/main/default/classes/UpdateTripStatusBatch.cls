global with sharing class UpdateTripStatusBatch
    implements Database.Batchable<Trip__c>, Database.Stateful {

    private static final String STATUS_UPCOMING = 'A venir';
    private static final String STATUS_IN_PROGRESS = 'En cours';
    private static final String STATUS_COMPLETED = 'Terminé';
    private static final String STATUS_CANCELLED = 'Annulé';

    global Integer updatedTripsCount = 0;
    global Integer errorCount = 0;

    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, StartDate__c, EndDate__c, Status__c
            FROM Trip__c
            WHERE StartDate__c != NULL
              AND EndDate__c != NULL
              AND (Status__c = NULL OR Status__c != :STATUS_CANCELLED)
        ]);
    }

    global void execute(
        Database.BatchableContext bc,
        List<Trip__c> scope
    ) {
        Date todayDate = Date.today();
        List<Trip__c> tripsToUpdate = new List<Trip__c>();

        for (Trip__c trip : scope) {
            // Une annulation métier ne doit jamais être écrasée par le batch de statut.
            if (trip.Status__c == STATUS_CANCELLED) {
                continue;
            }

            String newStatus;
            if (todayDate < trip.StartDate__c) {
                newStatus = STATUS_UPCOMING;
            } else if (todayDate <= trip.EndDate__c) {
                newStatus = STATUS_IN_PROGRESS;
            } else {
                newStatus = STATUS_COMPLETED;
            }

            if (trip.Status__c != newStatus) {
                trip.Status__c = newStatus;
                tripsToUpdate.add(trip);
            }
        }

        if (!tripsToUpdate.isEmpty()) {
            Database.SaveResult[] results = Database.update(tripsToUpdate, false);
            for (Database.SaveResult result : results) {
                if (result.isSuccess()) {
                    updatedTripsCount++;
                } else {
                    errorCount++;
                    for (Database.Error err : result.getErrors()) {
                        System.debug(LoggingLevel.ERROR, err.getMessage());
                    }
                }
            }
        }
    }

    global void finish(Database.BatchableContext bc) {
        System.debug('UpdateTripStatusBatch terminé. Voyages mis à jour : ' +
            updatedTripsCount + '. Erreurs : ' + errorCount + '.');
    }
}
