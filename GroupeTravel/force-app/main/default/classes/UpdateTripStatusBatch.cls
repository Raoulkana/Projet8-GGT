global with sharing class UpdateTripStatusBatch
    implements Database.Batchable<Trip__c>, Database.Stateful {

    private static final String STATUS_UPCOMING = 'A venir';
    private static final String STATUS_IN_PROGRESS = 'En cours';
    private static final String STATUS_COMPLETED = 'Terminé';
    private static final String STATUS_CANCELLED = 'Annulé';

    global Integer updatedTripsCount = 0;
    global Integer errorCount = 0;

    // =========================================
    // START
    // =========================================

    global Iterable<Trip__c> start(Database.BatchableContext bc) {

        return [
            SELECT Id,
                   Start_Date__c,
                   End_Date__c,
                   Status__c
            FROM Trip__c
            WHERE Start_Date__c != NULL
            AND End_Date__c != NULL
        ];
    }

    // =========================================
    // EXECUTE
    // =========================================

    global void execute(
        Database.BatchableContext bc,
        List<Trip__c> scope
    ) {

        Date todayDate = Date.today();

        List<Trip__c> tripsToUpdate = new List<Trip__c>();

        for (Trip__c trip : scope) {

            // Never modify cancelled trips

            if (trip.Status__c == STATUS_CANCELLED) {
                continue;
            }

            String newStatus;

            if (todayDate < trip.Start_Date__c) {

                newStatus = STATUS_UPCOMING;

            } else if (todayDate <= trip.End_Date__c) {

                newStatus = STATUS_IN_PROGRESS;

            } else {

                newStatus = STATUS_COMPLETED;
            }

            if (trip.Status__c != newStatus) {

                trip.Status__c = newStatus;

                tripsToUpdate.add(trip);
            }
        }

        // Update records

        if (!tripsToUpdate.isEmpty()) {

            Database.SaveResult[] results =
                Database.update(tripsToUpdate, false);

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

    // =========================================
    // FINISH
    // =========================================

    global void finish(Database.BatchableContext bc) {

        System.debug(
            'UpdateTripStatusBatch completed. ' +
            'Updated trips: ' + updatedTripsCount +
            '. Errors: ' + errorCount
        );
    }
}