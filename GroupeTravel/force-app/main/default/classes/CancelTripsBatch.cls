global with sharing class CancelTripsBatch
    implements Database.Batchable<SObject>, Database.Stateful {

    private static final Integer DAYS_BEFORE_TRIP = 7;
    private static final Integer MIN_PARTICIPANTS = 10;
    private static final String STATUS_CANCELLED = 'Annulé';
    private static final String STATUS_PENDING = 'A venir';

    global Integer cancelledTripsCount = 0;
    global Integer errorCount = 0;

    // Récupération des voyages à annuler
    global Database.QueryLocator start(Database.BatchableContext bc) {

        Date todayDate = Date.today();
        Date latestStartDate = todayDate.addDays(DAYS_BEFORE_TRIP);

        return Database.getQueryLocator([
            SELECT Id, Name, StartDate__c,
                   EndDate__c, NumberOfParticipant__c, Status__c
            FROM Trip__c
            WHERE StartDate__c >= :todayDate
              AND StartDate__c <= :latestStartDate
              AND NumberOfParticipant__c < :MIN_PARTICIPANTS
              AND Status__c = :STATUS_PENDING
            WITH USER_MODE
        ]);
    }

    // Annulation des voyages sélectionnés
    global void execute(
        Database.BatchableContext bc,
        List<SObject> scope
    ) {

        List<Trip__c> tripsToUpdate = new List<Trip__c>();

        for (SObject record : scope) {
            Trip__c trip = (Trip__c) record;

            trip.Status__c = STATUS_CANCELLED;
            tripsToUpdate.add(trip);
        }

        if (!tripsToUpdate.isEmpty()) {

            Database.SaveResult[] results =
                Database.update(tripsToUpdate, false, AccessLevel.USER_MODE);

            for (Database.SaveResult result : results) {

                if (result.isSuccess()) {
                    cancelledTripsCount++;

                } else {
                    errorCount++;

                    for (Database.Error err : result.getErrors()) {
                        System.debug(
                            LoggingLevel.ERROR,
                            'Erreur : ' +
                            err.getStatusCode() +
                            ' - ' +
                            err.getMessage()
                        );
                    }
                }
            }
        }
    }

    // Fin du traitement
    global void finish(Database.BatchableContext bc) {

        System.debug('====================================');
        System.debug('CANCEL TRIPS BATCH TERMINÉ');
        System.debug(
            'Voyages annulés : ' + cancelledTripsCount
        );
        System.debug(
            'Nombre d’erreurs : ' + errorCount
        );
        System.debug('====================================');
    }
}