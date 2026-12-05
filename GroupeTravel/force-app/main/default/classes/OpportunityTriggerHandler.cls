public with sharing class OpportunityTriggerHandler {

    private static final String STAGE_CLOSED_WON = 'Closed Won';
    private static final String TRIP_STATUS_UPCOMING = 'A venir';

    public static void beforeInsert(List<Opportunity> newList) {
        validateList(newList);
    }

    public static void beforeUpdate(
        List<Opportunity> newList,
        Map<Id, Opportunity> oldMap
    ) {
        validateList(newList);
    }

    public static void afterUpdate(
        List<Opportunity> newList,
        Map<Id, Opportunity> oldMap
    ) {
        handleTripCreation(newList, oldMap);
    }

    private static void validateList(List<Opportunity> oppList) {
        if (oppList == null || oppList.isEmpty()) {
            return;
        }

        Map<String, Schema.SObjectField> opportunityFields =
            Opportunity.SObjectType.getDescribe().fields.getMap();

        for (Opportunity opp : oppList) {
            if (opp == null) {
                continue;
            }

            if (String.isBlank(opp.Name)) {
                opp.addError('Le nom de l’opportunité est obligatoire.');
            }

            if (String.isBlank(opp.StageName)) {
                opp.addError('L’étape de l’opportunité est obligatoire.');
            }

            if (opp.CloseDate == null) {
                opp.addError('La date de clôture est obligatoire.');
            }

            // Une date de clôture passée reste autorisée : une vente en retard
            // doit pouvoir être corrigée puis gagnée pour déclencher GGT-02.
            Date startDate = getDateValue(
                opp, opportunityFields,
                new List<String>{ 'StartDate__c', 'TripStartDate__c' }
            );
            Date endDate = getDateValue(
                opp, opportunityFields,
                new List<String>{ 'EndDate__c', 'TripEndDate__c' }
            );

            if (startDate != null && endDate != null && endDate <= startDate) {
                opp.addError('La date de fin du voyage doit être postérieure à la date de début.');
            }
        }
    }

    public static void handleTripCreation(
        List<Opportunity> newList,
        Map<Id, Opportunity> oldMap
    ) {
        if (newList == null || newList.isEmpty() || oldMap == null) {
            return;
        }

        Map<String, Schema.SObjectField> opportunityFields =
            Opportunity.SObjectType.getDescribe().fields.getMap();

        Set<Id> wonOpportunityIds = new Set<Id>();

        for (Opportunity opp : newList) {
            Opportunity oldOpp = oldMap.get(opp.Id);

            if (oldOpp != null &&
                oldOpp.StageName != STAGE_CLOSED_WON &&
                opp.StageName == STAGE_CLOSED_WON) {
                wonOpportunityIds.add(opp.Id);
            }
        }

        if (wonOpportunityIds.isEmpty()) {
            return;
        }

        // La relation Opportunity__c sert aussi de garde-fou si une opportunité
        // est rouverte puis repasse à Closed Won : un second voyage n'est pas créé.
        Set<Id> opportunityIdsWithTrip = new Set<Id>();
        for (Trip__c existingTrip : [
            SELECT Id, Opportunity__c
            FROM Trip__c
            WHERE Opportunity__c IN :wonOpportunityIds
        ]) {
            opportunityIdsWithTrip.add(existingTrip.Opportunity__c);
        }

        List<Trip__c> tripsToInsert = new List<Trip__c>();

        for (Opportunity opp : newList) {
            if (!wonOpportunityIds.contains(opp.Id) ||
                opportunityIdsWithTrip.contains(opp.Id)) {
                continue;
            }

            String destinationField = findField(
                opportunityFields,
                new List<String>{ 'Destination__c' }
            );
            String startDateField = findField(
                opportunityFields,
                new List<String>{ 'StartDate__c', 'TripStartDate__c' }
            );
            String endDateField = findField(
                opportunityFields,
                new List<String>{ 'EndDate__c', 'TripEndDate__c' }
            );
            String participantsField = findField(
                opportunityFields,
                new List<String>{
                    'NumberOfParticipant__c',
                    'NumberOfParticipants__c'
                }
            );

            if (destinationField == null ||
                startDateField == null ||
                endDateField == null ||
                participantsField == null) {
                opp.addError(
                    'Création du voyage impossible : vérifiez sur Opportunity les champs ' +
                    'Destination, date de début, date de fin et nombre de participants.'
                );
                continue;
            }

            String destination = (String) opp.get(destinationField);
            Date startDate = (Date) opp.get(startDateField);
            Date endDate = (Date) opp.get(endDateField);
            Object participants = opp.get(participantsField);

            if (String.isBlank(destination) ||
                startDate == null ||
                endDate == null ||
                participants == null ||
                endDate <= startDate) {
                opp.addError(
                    'Création du voyage impossible : destination, dates et nombre de participants ' +
                    'doivent être renseignés, avec une date de fin postérieure à la date de début.'
                );
                continue;
            }

            Trip__c trip = new Trip__c();
            trip.Name = opp.Name.length() > 80 ? opp.Name.substring(0, 80) : opp.Name;
            trip.Status__c = TRIP_STATUS_UPCOMING;
            trip.Destination__c = destination;
            trip.StartDate__c = startDate;
            trip.EndDate__c = endDate;
            trip.NumberOfParticipant__c = Decimal.valueOf(String.valueOf(participants));
            trip.TotalCost__c = opp.Amount;
            trip.Account__c = opp.AccountId;
            trip.Opportunity__c = opp.Id;

            tripsToInsert.add(trip);
        }

        // Un seul DML en dehors de la boucle pour respecter les limites Apex.
        if (!tripsToInsert.isEmpty()) {
            insert tripsToInsert;
        }
    }

    private static String findField(
        Map<String, Schema.SObjectField> fields,
        List<String> candidates
    ) {
        for (String candidate : candidates) {
            if (fields.containsKey(candidate)) {
                return candidate;
            }
        }
        return null;
    }

    private static Date getDateValue(
        Opportunity opp,
        Map<String, Schema.SObjectField> fields,
        List<String> candidates
    ) {
        String fieldName = findField(fields, candidates);
        return fieldName == null ? null : (Date) opp.get(fieldName);
    }
}
