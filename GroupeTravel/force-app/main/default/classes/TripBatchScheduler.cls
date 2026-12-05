global with sharing class TripBatchScheduler implements Schedulable {

    global void execute(SchedulableContext context) {
        // Les deux traitements sont quotidiens ; le batch de statut ignore
        // les voyages annulés pour ne pas annuler la décision métier.
        Database.executeBatch(new CancelTripsBatch(), 200);
        Database.executeBatch(new UpdateTripStatusBatch(), 200);
    }
}
