public with sharing class OpportunityTriggerHandler {

    private static final String STAGE_CLOSED_WON = 'Closed Won';
    private static final String TRIP_STATUS_UPCOMING = 'A venir';

    // Crée un Trip (Trip Name en auto-numéro) pour chaque Opportunity qui passe à Closed Won
    public static void createTripsForWonOpportunities(
        List<Opportunity> newList,
        Map<Id, Opportunity> oldMap
    ) {
        List<Opportunity> wonOpps = new List<Opportunity>();
        for (Opportunity opp : newList) {
            if (
                opp.StageName == STAGE_CLOSED_WON &&
                oldMap.get(opp.Id).StageName != STAGE_CLOSED_WON
            ) {
                wonOpps.add(opp);
            }
        }
        if (wonOpps.isEmpty()) {
            return;
        }

        // Évite les doublons : un seul Trip par Opportunity
        Set<Id> oppsWithTrip = new Set<Id>();
        Set<Id> wonOppIds = new Map<Id, Opportunity>(wonOpps).keySet();
        for (Trip__c existing : [
            SELECT Opportunity__c
            FROM Trip__c
            WHERE Opportunity__c IN :wonOppIds
            WITH USER_MODE
        ]) {
            oppsWithTrip.add(existing.Opportunity__c);
        }

        List<Trip__c> trips = new List<Trip__c>();
        for (Opportunity opp : wonOpps) {
            if (oppsWithTrip.contains(opp.Id)) {
                continue;
            }
            trips.add(new Trip__c(
                Status__c = TRIP_STATUS_UPCOMING,
                Destination__c = opp.Destination__c,
                StartDate__c = opp.StartDate__c,
                EndDate__c = opp.EndDate__c,
                NumberOfParticipant__c = opp.NumberOfParticipant__c,
                TotalCost__c = opp.Amount,
                Account__c = opp.AccountId,
                Opportunity__c = opp.Id
            ));
        }
        // USER_MODE : respecte les droits CRUD/FLS de l'utilisateur
        Database.insert(trips, AccessLevel.USER_MODE);
    }
}
