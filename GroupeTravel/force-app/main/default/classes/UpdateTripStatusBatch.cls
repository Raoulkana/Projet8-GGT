global with sharing class UpdateTripStatusBatch
    implements Database.Batchable<Trip__c>, Database.Stateful {
private static final String STATUS_UPCOMING = 'A venir';
private static final String STATUS_IN_PROGRESS = 'En cours';
private static final String STATUS_COMPLETED = 'Terminé';
private static final String STATUS_CANCELLED = 'Annulé';

global Integer updatedTripsCount = 0;
global Integer errorCount = 0;

// START
global Iterable<Trip__c> start(Database.BatchableContext bc) {

    return [
        SELECT Id,
               StartDate__c,
               EndDate__c,
               Status__c
        FROM Trip__c
        WHERE StartDate__c != NULL
        AND EndDate__c != NULL
        WITH USER_MODE
    ];
}

// EXECUTE
global void execute(
    Database.BatchableContext bc,
    List<Trip__c> scope
) {

    Date todayDate = Date.today();

    List<Trip__c> tripsToUpdate = new List<Trip__c>();

    for (Trip__c trip : scope) {

        // Ne jamais modifier les voyages annulés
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

            tripsToUpdate.add(new Trip__c(
                Id = trip.Id,
                Status__c = newStatus
            ));
        }
    }

    // Mise à jour des voyages
    if (!tripsToUpdate.isEmpty()) {

        Database.SaveResult[] results =
            Database.update(tripsToUpdate, false, AccessLevel.USER_MODE);

        for (Database.SaveResult result : results) {

            if (result.isSuccess()) {

                updatedTripsCount++;

            } else {

                errorCount++;

                for (Database.Error err : result.getErrors()) {

                    System.debug(
                        LoggingLevel.ERROR,
                        err.getMessage()
                    );
                }
            }
        }
    }
}

// FINISH
global void finish(Database.BatchableContext bc) {

    System.debug(
        'UpdateTripStatusBatch completed. ' +
        'Updated trips: ' + updatedTripsCount +
        '. Errors: ' + errorCount
    );
}
   
}