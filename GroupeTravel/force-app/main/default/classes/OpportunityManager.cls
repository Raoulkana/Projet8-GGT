public with sharing class OpportunityManager {

    // ==========================================
    // CREATE OPPORTUNITY
    // ==========================================

    @AuraEnabled
    public static Opportunity createOpportunity(
        Id accountId,
        String opportunityName,
        String stageName,
        String closeDate
    ) {

        validateOpportunityInputs(
            accountId,
            opportunityName,
            stageName,
            closeDate
        );

        Opportunity opp = new Opportunity(
            AccountId = accountId,
            Name = opportunityName.trim(),
            StageName = stageName,
            CloseDate = parseDate(closeDate)
        );

        // Secure creation: CRUD + FLS
        Database.insert(
            opp,
            AccessLevel.USER_MODE
        );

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
        String closeDate
    ) {

        if (opportunityId == null) {
            throwException('Opportunity ID is required');
        }

        validateOpportunityFields(
            opportunityName,
            stageName,
            closeDate
        );

        Opportunity opp = getOpportunityById(opportunityId);

        opp.Name = opportunityName.trim();
        opp.StageName = stageName;
        opp.CloseDate = parseDate(closeDate);

        // Secure update: CRUD + FLS
        Database.update(
            opp,
            AccessLevel.USER_MODE
        );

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

        // Secure deletion: CRUD + FLS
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
    // OPPORTUNITIES CREATED BY CURRENT USER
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