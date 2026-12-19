public with sharing class OpportunityManager {
// ==========================================
// CREATE OPPORTUNITY
// Les informations du voyage (destination, dates, participants) sont
// facultatives à la création mais exigées par la règle de validation
// TripInfo_Required_When_Won au passage à Closed Won.
// ==========================================

@AuraEnabled
public static Opportunity createOpportunity(
    Id accountId,
    String opportunityName,
    String stageName,
    String closeDate,
    String destination,
    String startDate,
    String endDate,
    Integer numberOfParticipants
) {

    validateOpportunityInputs(
        accountId,
        opportunityName,
        stageName,
        closeDate
    );

    Date parsedStart = parseOptionalDate(startDate);
    Date parsedEnd = parseOptionalDate(endDate);
    validateTripInfo(parsedStart, parsedEnd, numberOfParticipants);

    Opportunity opp = new Opportunity(
        AccountId = accountId,
        Name = opportunityName.trim(),
        StageName = stageName,
        CloseDate = parseDate(closeDate),
        Destination__c = destination,
        StartDate__c = parsedStart,
        EndDate__c = parsedEnd,
        NumberOfParticipant__c = numberOfParticipants,
        Discount_Percent__c = 0
    );

    try {
        Database.insert(opp, AccessLevel.USER_MODE);
    } catch (DmlException e) {
        throwException(e.getDmlMessage(0));
    }

    return getOpportunityById(opp.Id);
}


// ==========================================
// UPDATE OPPORTUNITY
// ==========================================

@AuraEnabled
public static Opportunity updateOpportunity(
    Id opportunityId,
    String opportunityName,
    String stageName,
    String closeDate,
    String destination,
    String startDate,
    String endDate,
    Integer numberOfParticipants
) {

    if (opportunityId == null) {
        throwException('Opportunity ID is required');
    }

    validateOpportunityFields(
        opportunityName,
        stageName,
        closeDate
    );

    Date parsedStart = parseOptionalDate(startDate);
    Date parsedEnd = parseOptionalDate(endDate);
    validateTripInfo(parsedStart, parsedEnd, numberOfParticipants);

    Opportunity opp = getOpportunityById(opportunityId);

    opp.Name = opportunityName.trim();
    opp.StageName = stageName;
    opp.CloseDate = parseDate(closeDate);
    opp.Destination__c = destination;
    opp.StartDate__c = parsedStart;
    opp.EndDate__c = parsedEnd;
    opp.NumberOfParticipant__c = numberOfParticipants;

    try {
        Database.update(opp, AccessLevel.USER_MODE);
    } catch (DmlException e) {
        throwException(e.getDmlMessage(0));
    }

    return getOpportunityById(opp.Id);
}


// ==========================================
// DELETE OPPORTUNITY
// ==========================================

@AuraEnabled
public static void deleteOpportunity(
    Id opportunityId
) {

    if (opportunityId == null) {
        throwException('Opportunity ID is required');
    }

    Opportunity opp = getOpportunityById(opportunityId);

    Database.delete(
        opp,
        AccessLevel.USER_MODE
    );
}


// ==========================================
// GET OPPORTUNITY BY ID
// ==========================================

@AuraEnabled(cacheable=true)
public static Opportunity getOpportunityById(
    Id opportunityId
) {

    if (opportunityId == null) {
        throwException('Opportunity ID is required');
    }

    List<Opportunity> opportunities = [

        SELECT Id,
               Name,
               AccountId,
               Account.Name,
               StageName,
               CloseDate,
               Amount,
               Discount_Percent__c,
               Destination__c,
               StartDate__c,
               EndDate__c,
               NumberOfParticipant__c,
               OwnerId,
               Owner.Name,
               CreatedById,
               CreatedDate,
               LastModifiedById,
               LastModifiedDate

        FROM Opportunity

        WHERE Id = :opportunityId

        WITH USER_MODE

        LIMIT 1
    ];

    if (opportunities.isEmpty()) {
        throwException('Opportunity not found');
    }

    return opportunities[0];
}


// ==========================================
// GET OPPORTUNITIES BY IDS
// ==========================================

@AuraEnabled(cacheable=true)
public static List<Opportunity> getOpportunitiesById(
    List<Id> opportunityIds
) {

    if (
        opportunityIds == null ||
        opportunityIds.isEmpty()
    ) {
        return new List<Opportunity>();
    }

    return [

        SELECT Id,
               Name,
               AccountId,
               Account.Name,
               StageName,
               CloseDate,
               Amount,
               Discount_Percent__c,
               Destination__c,
               StartDate__c,
               EndDate__c,
               NumberOfParticipant__c,
               OwnerId,
               Owner.Name,
               CreatedById,
               CreatedDate,
               LastModifiedDate

        FROM Opportunity

        WHERE Id IN :opportunityIds

        WITH USER_MODE

        ORDER BY LastModifiedDate DESC
    ];
}


// ==========================================
// GET MY OPPORTUNITIES
// ==========================================

@AuraEnabled(cacheable=true)
public static List<Opportunity> getMyOpportunities() {

    Id currentUserId = UserInfo.getUserId();

    return [

        SELECT Id,
               Name,
               AccountId,
               Account.Name,
               StageName,
               CloseDate,
               Amount,
               Discount_Percent__c,
               Destination__c,
               StartDate__c,
               EndDate__c,
               NumberOfParticipant__c,
               OwnerId,
               Owner.Name,
               CreatedById,
               CreatedDate,
               LastModifiedById,
               LastModifiedDate

        FROM Opportunity

        WHERE CreatedById = :currentUserId

        WITH USER_MODE

        ORDER BY CreatedDate DESC

        LIMIT 200
    ];
}


// ==========================================
// VALIDATION CREATE
// ==========================================

private static void validateOpportunityInputs(
    Id accountId,
    String opportunityName,
    String stageName,
    String closeDate
) {

    if (accountId == null) {
        throwException('Account ID is required');
    }

    validateOpportunityFields(
        opportunityName,
        stageName,
        closeDate
    );
}


// ==========================================
// VALIDATION UPDATE
// ==========================================

private static void validateOpportunityFields(
    String opportunityName,
    String stageName,
    String closeDate
) {

    if (String.isBlank(opportunityName)) {
        throwException('Opportunity Name is required');
    }

    if (String.isBlank(stageName)) {
        throwException('Stage Name is required');
    }

    if (String.isBlank(closeDate)) {
        throwException('Close Date is required');
    }

    parseDate(closeDate);
}


// ==========================================
// TRIP INFO VALIDATION (dates et participants)
// ==========================================

private static void validateTripInfo(
    Date startDate,
    Date endDate,
    Integer numberOfParticipants
) {

    if (startDate != null && endDate != null && endDate <= startDate) {
        throwException('End Date must be after Start Date');
    }

    if (numberOfParticipants != null && numberOfParticipants <= 0) {
        throwException('Number of participants must be greater than 0');
    }
}


// ==========================================
// OPTIONAL DATE PARSER
// ==========================================

private static Date parseOptionalDate(String dateValue) {

    if (String.isBlank(dateValue)) {
        return null;
    }

    return parseDate(dateValue);
}


// ==========================================
// DATE PARSER
// ==========================================

private static Date parseDate(String dateValue) {

    try {

        return Date.valueOf(dateValue);

    } catch (Exception e) {

        throwException('Invalid date format');

        return null;
    }
}


// ==========================================
// EXCEPTION HANDLER
// ==========================================

private static void throwException(String message) {

    AuraHandledException ex =
        new AuraHandledException(message);

    ex.setMessage(message);

    throw ex;
}
}