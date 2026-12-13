public with sharing class OpportunityTriggerHandler {

    private static final String STAGE_CLOSED_WON = 'Closed Won';
    private static final String TRIP_STATUS_UPCOMING = 'A venir';

    // Crée un Trip pour chaque Opportunity qui passe à Closed Won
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
        for (Trip__c existing : [
            SELECT Opportunity__c
            FROM Trip__c
            WHERE Opportunity__c IN :new Map<Id, Opportunity>(wonOpps).keySet()
        ]) {
            oppsWithTrip.add(existing.Opportunity__c);
        }

        List<Trip__c> trips = new List<Trip__c>();
        for (Opportunity opp : wonOpps) {
            if (oppsWithTrip.contains(opp.Id)) {
                continue;
            }
            trips.add(new Trip__c(
                Trip_Title__c = opp.Name,
                Status__c = TRIP_STATUS_UPCOMING,
                Destination__c = opp.Destination__c,
                Start_Date__c = opp.StartDate__c,
                End_Date__c = opp.EndDate__c,
                NumberOfParticipant__c = opp.NumberOfParticipant__c,
                TotalCost__c = opp.Amount,
                Account__c = opp.AccountId,
                Opportunity__c = opp.Id
            ));
        }
        insert trips;
    }
}
