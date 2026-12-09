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

    // =========================================
    // VALIDATION OPPORTUNITY
    // =========================================

    private static void validateList(List<Opportunity> oppList) {

        if (oppList == null || oppList.isEmpty()) {
            return;
        }

        Map<String, Schema.SObjectField> fields =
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

            Date startDate = getDateValue(
                opp, fields,
                new List<String>{'StartDate__c', 'TripStartDate__c'}
            );

            Date endDate = getDateValue(
                opp, fields,
                new List<String>{'EndDate__c', 'TripEndDate__c'}
            );

            if (
                startDate != null &&
                endDate != null &&
                endDate <= startDate
            ) {
                opp.addError(
                    'La date de fin du voyage doit être postérieure à la date de début.'
                );
            }
        }
    }

    // =========================================
    // CREATE TRIP WHEN OPPORTUNITY IS WON
    // =========================================

    public static void handleTripCreation(
        List<Opportunity> newList,
        Map<Id, Opportunity> oldMap
    ) {

        if (newList == null || newList.isEmpty() || oldMap == null) {
            return;
        }

        Map<String, Schema.SObjectField> fields =
            Opportunity.SObjectType.getDescribe().fields.getMap();

        Set<Id> wonOpportunityIds = new Set<Id>();

        for (Opportunity opp : newList) {

            Opportunity oldOpp = oldMap.get(opp.Id);

            if (
                oldOpp != null &&
                oldOpp.StageName != STAGE_CLOSED_WON &&
                opp.StageName == STAGE_CLOSED_WON
            ) {
                wonOpportunityIds.add(opp.Id);
            }
        }

        if (wonOpportunityIds.isEmpty()) {
            return;
        }

        // Prevent duplicate trips

        Set<Id> existingOpportunityIds = new Set<Id>();

        for (Trip__c existingTrip : [
            SELECT Id, Opportunity__c
            FROM Trip__c
            WHERE Opportunity__c IN :wonOpportunityIds
        ]) {

            existingOpportunityIds.add(existingTrip.Opportunity__c);
        }

        List<Trip__c> tripsToInsert = new List<Trip__c>();

        String destinationField = findField(
            fields,
            new List<String>{'Destination__c'}
        );

        String startDateField = findField(
            fields,
            new List<String>{'StartDate__c', 'TripStartDate__c'}
        );

        String endDateField = findField(
            fields,
            new List<String>{'EndDate__c', 'TripEndDate__c'}
        );

        String participantsField = findField(
            fields,
            new List<String>{
                'NumberOfParticipant__c',
                'NumberOfParticipants__c'
            }
        );

        if (
            destinationField == null ||
            startDateField == null ||
            endDateField == null ||
            participantsField == null
        ) {

            for (Opportunity opp : newList) {

                if (wonOpportunityIds.contains(opp.Id)) {

                    opp.addError(
                        'Champs obligatoires manquants sur Opportunity pour créer le voyage.'
                    );
                }
            }

            return;
        }

        for (Opportunity opp : newList) {

            if (
                !wonOpportunityIds.contains(opp.Id) ||
                existingOpportunityIds.contains(opp.Id)
            ) {
                continue;
            }

            String destination =
                (String) opp.get(destinationField);

            Date startDate =
                (Date) opp.get(startDateField);

            Date endDate =
                (Date) opp.get(endDateField);

            Object participants =
                opp.get(participantsField);

            if (
                String.isBlank(destination) ||
                startDate == null ||
                endDate == null ||
                participants == null ||
                endDate <= startDate
            ) {

                opp.addError(
                    'Destination, dates et nombre de participants obligatoires.'
                );

                continue;
            }

            Trip__c trip = new Trip__c();

            // IMPORTANT: Name is not writable
            trip.Trip_Title__c = opp.Name;

            trip.Status__c = TRIP_STATUS_UPCOMING;

            trip.Destination__c = destination;

            // Correct field API names

            trip.Start_Date__c = startDate;
            trip.End_Date__c = endDate;

            trip.NumberOfParticipant__c =
                Decimal.valueOf(String.valueOf(participants));

            trip.TotalCost__c = opp.Amount;

            trip.Account__c = opp.AccountId;

            trip.Opportunity__c = opp.Id;

            tripsToInsert.add(trip);
        }

        // Single DML operation

        if (!tripsToInsert.isEmpty()) {
            insert tripsToInsert;
        }
    }

    // =========================================
    // FIND FIELD
    // =========================================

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

    // =========================================
    // GET DATE VALUE
    // =========================================

    private static Date getDateValue(
        Opportunity opp,
        Map<String, Schema.SObjectField> fields,
        List<String> candidates
    ) {

        String fieldName = findField(fields, candidates);

        return fieldName == null
            ? null
            : (Date) opp.get(fieldName);
    }
}