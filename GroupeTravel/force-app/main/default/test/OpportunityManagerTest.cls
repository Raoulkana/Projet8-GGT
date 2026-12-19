@IsTest
private class OpportunityManagerTest {
// ==========================================
// TEST DATA
// ==========================================

@TestSetup
static void setupTestData() {

    Account acc = new Account(
        Name = 'Account GroupeTravel Test'
    );

    insert acc;

    Opportunity opp = new Opportunity(
        Name = 'Voyage Paris Test',
        AccountId = acc.Id,
        StageName = 'Prospecting',
        CloseDate = Date.today().addDays(30),
        Amount = 2500,
        Discount_Percent__c = 0
    );

    insert opp;
}


// ==========================================
// HELPER: GET TEST ACCOUNT
// ==========================================

private static Account getTestAccount() {

    return [
        SELECT Id, Name
        FROM Account
        WHERE Name = 'Account GroupeTravel Test'
        LIMIT 1
    ];
}


// ==========================================
// HELPER: GET TEST OPPORTUNITY
// ==========================================

private static Opportunity getTestOpportunity() {

    return [
        SELECT Id,
               Name,
               AccountId,
               StageName,
               CloseDate,
               Amount,
               Discount_Percent__c,
               CreatedById
        FROM Opportunity
        WHERE Name = 'Voyage Paris Test'
        LIMIT 1
    ];
}


// ==========================================
// TEST CREATE OPPORTUNITY
// ==========================================

@IsTest
static void testCreateOpportunity() {

    Account acc = getTestAccount();

    Date newCloseDate = Date.today().addDays(45);

    Test.startTest();

    Opportunity createdOpp =
        OpportunityManager.createOpportunity(
            acc.Id,
            'Voyage Londres',
            'Prospecting',
            String.valueOf(newCloseDate),
            null,
            null,
            null,
            null
        );

    Test.stopTest();

    System.assertNotEquals(
        null,
        createdOpp,
        'An opportunity must be returned.'
    );

    System.assertNotEquals(
        null,
        createdOpp.Id,
        'The opportunity must be created.'
    );

    System.assertEquals(
        'Voyage Londres',
        createdOpp.Name,
        'The opportunity name must be correct.'
    );

    System.assertEquals(
        acc.Id,
        createdOpp.AccountId,
        'The associated account must be correct.'
    );

    System.assertEquals(
        'Prospecting',
        createdOpp.StageName,
        'The sales stage must be correct.'
    );

    System.assertEquals(
        newCloseDate,
        createdOpp.CloseDate,
        'The close date must be correct.'
    );

    System.assertEquals(
        0,
        createdOpp.Discount_Percent__c,
        'The discount percentage must be initialized to zero.'
    );
}


// ==========================================
// TEST UPDATE OPPORTUNITY
// ==========================================

@IsTest
static void testUpdateOpportunity() {

    Opportunity originalOpp = getTestOpportunity();

    Date newCloseDate = Date.today().addDays(60);

    Test.startTest();

    Opportunity updatedOpp =
        OpportunityManager.updateOpportunity(
            originalOpp.Id,
            'Voyage Rome Modifié',
            'Qualification',
            String.valueOf(newCloseDate),
            null,
            null,
            null,
            null
        );

    Test.stopTest();

    System.assertEquals(
        originalOpp.Id,
        updatedOpp.Id,
        'The opportunity ID must remain unchanged.'
    );

    System.assertEquals(
        'Voyage Rome Modifié',
        updatedOpp.Name,
        'The opportunity name must be updated.'
    );

    System.assertEquals(
        'Qualification',
        updatedOpp.StageName,
        'The sales stage must be updated.'
    );

    System.assertEquals(
        newCloseDate,
        updatedOpp.CloseDate,
        'The close date must be updated.'
    );

    System.assertEquals(
        0,
        updatedOpp.Discount_Percent__c,
        'The discount percentage must remain unchanged.'
    );
}


// ==========================================
// TEST DELETE OPPORTUNITY
// ==========================================

@IsTest
static void testDeleteOpportunity() {

    Opportunity opp = getTestOpportunity();

    Test.startTest();

    OpportunityManager.deleteOpportunity(opp.Id);

    Test.stopTest();

    List<Opportunity> deletedOpps = [
        SELECT Id, IsDeleted
        FROM Opportunity
        WHERE Id = :opp.Id
        ALL ROWS
    ];

    System.assertEquals(
        1,
        deletedOpps.size(),
        'The deleted opportunity must remain accessible in the Recycle Bin.'
    );

    System.assertEquals(
        true,
        deletedOpps[0].IsDeleted,
        'The opportunity must be marked as deleted.'
    );
}


// ==========================================
// TEST GET OPPORTUNITY BY ID
// ==========================================

@IsTest
static void testGetOpportunityById() {

    Opportunity originalOpp = getTestOpportunity();

    Test.startTest();

    Opportunity result =
        OpportunityManager.getOpportunityById(
            originalOpp.Id
        );

    Test.stopTest();

    System.assertNotEquals(
        null,
        result,
        'An opportunity must be returned.'
    );

    System.assertEquals(
        originalOpp.Id,
        result.Id,
        'The opportunity ID must match.'
    );

    System.assertEquals(
        'Voyage Paris Test',
        result.Name,
        'The opportunity name must be correct.'
    );

    System.assertEquals(
        originalOpp.AccountId,
        result.AccountId,
        'The associated account must be correct.'
    );

    System.assertEquals(
        0,
        result.Discount_Percent__c,
        'The discount percentage must be correct.'
    );
}


// ==========================================
// TEST GET OPPORTUNITIES BY IDS
// ==========================================

@IsTest
static void testGetOpportunitiesById() {

    Opportunity originalOpp = getTestOpportunity();

    Test.startTest();

    List<Opportunity> results =
        OpportunityManager.getOpportunitiesById(
            new List<Id>{ originalOpp.Id }
        );

    Test.stopTest();

    System.assertEquals(
        1,
        results.size(),
        'One opportunity must be returned.'
    );

    System.assertEquals(
        originalOpp.Id,
        results[0].Id,
        'The returned opportunity must match.'
    );
}


// ==========================================
// TEST GET OPPORTUNITIES BY EMPTY IDS
// ==========================================

@IsTest
static void testGetOpportunitiesByEmptyIds() {

    Test.startTest();

    List<Opportunity> results =
        OpportunityManager.getOpportunitiesById(
            new List<Id>()
        );

    Test.stopTest();

    System.assertEquals(
        0,
        results.size(),
        'The returned list must be empty.'
    );
}


// ==========================================
// TEST GET MY OPPORTUNITIES
// ==========================================

@IsTest
static void testGetMyOpportunities() {

    Id currentUserId = UserInfo.getUserId();

    Test.startTest();

    List<Opportunity> results =
        OpportunityManager.getMyOpportunities();

    Test.stopTest();

    System.assert(
        results.size() > 0,
        'The current user must retrieve their opportunities.'
    );

    Boolean opportunityFound = false;

    for (Opportunity opp : results) {

        System.assertEquals(
            currentUserId,
            opp.CreatedById,
            'Only opportunities created by the current user must be returned.'
        );

        if (opp.Name == 'Voyage Paris Test') {
            opportunityFound = true;
        }
    }

    System.assertEquals(
        true,
        opportunityFound,
        'The test opportunity must be present in the results.'
    );
}


// ==========================================
// TEST CREATE WITHOUT ACCOUNT
// ==========================================

@IsTest
static void testCreateWithoutAccount() {

    Boolean exceptionThrown = false;

    Test.startTest();

    try {

        OpportunityManager.createOpportunity(
            null,
            'Voyage Test',
            'Prospecting',
            String.valueOf(Date.today().addDays(30)),
            null,
            null,
            null,
            null
        );

    } catch (AuraHandledException e) {

        exceptionThrown = true;
    }

    Test.stopTest();

    System.assertEquals(
        true,
        exceptionThrown,
        'Creating an opportunity without an account must be rejected.'
    );
}


// ==========================================
// TEST CREATE WITHOUT NAME
// ==========================================

@IsTest
static void testCreateWithoutName() {

    Account acc = getTestAccount();

    Boolean exceptionThrown = false;

    Test.startTest();

    try {

        OpportunityManager.createOpportunity(
            acc.Id,
            null,
            'Prospecting',
            String.valueOf(Date.today().addDays(30)),
            null,
            null,
            null,
            null
        );

    } catch (AuraHandledException e) {

        exceptionThrown = true;
    }

    Test.stopTest();

    System.assertEquals(
        true,
        exceptionThrown,
        'Creating an opportunity without a name must be rejected.'
    );
}


// ==========================================
// TEST CREATE WITHOUT STAGE
// ==========================================

@IsTest
static void testCreateWithoutStage() {

    Account acc = getTestAccount();

    Boolean exceptionThrown = false;

    Test.startTest();

    try {

        OpportunityManager.createOpportunity(
            acc.Id,
            'Voyage Test',
            null,
            String.valueOf(Date.today().addDays(30)),
            null,
            null,
            null,
            null
        );

    } catch (AuraHandledException e) {

        exceptionThrown = true;
    }

    Test.stopTest();

    System.assertEquals(
        true,
        exceptionThrown,
        'Creating an opportunity without a stage must be rejected.'
    );
}


// ==========================================
// TEST CREATE WITH INVALID DATE
// ==========================================

@IsTest
static void testCreateWithInvalidDate() {

    Account acc = getTestAccount();

    Boolean exceptionThrown = false;

    Test.startTest();

    try {

        OpportunityManager.createOpportunity(
            acc.Id,
            'Voyage Test',
            'Prospecting',
            'DateInvalide',
            null,
            null,
            null,
            null
        );

    } catch (AuraHandledException e) {

        exceptionThrown = true;
    }

    Test.stopTest();

    System.assertEquals(
        true,
        exceptionThrown,
        'An invalid date must be rejected.'
    );
}


// ==========================================
// TEST UPDATE WITHOUT ID
// ==========================================

@IsTest
static void testUpdateWithoutId() {

    Boolean exceptionThrown = false;

    Test.startTest();

    try {

        OpportunityManager.updateOpportunity(
            null,
            'Voyage Test',
            'Prospecting',
            String.valueOf(Date.today().addDays(30)),
            null,
            null,
            null,
            null
        );

    } catch (AuraHandledException e) {

        exceptionThrown = true;
    }

    Test.stopTest();

    System.assertEquals(
        true,
        exceptionThrown,
        'Updating without an opportunity ID must be rejected.'
    );
}


// ==========================================
// TEST DELETE WITHOUT ID
// ==========================================

@IsTest
static void testDeleteWithoutId() {

    Boolean exceptionThrown = false;

    Test.startTest();

    try {

        OpportunityManager.deleteOpportunity(null);

    } catch (AuraHandledException e) {

        exceptionThrown = true;
    }

    Test.stopTest();

    System.assertEquals(
        true,
        exceptionThrown,
        'Deleting without an opportunity ID must be rejected.'
    );
}


// ==========================================
// TEST GET WITHOUT ID
// ==========================================

@IsTest
static void testGetOpportunityWithoutId() {

    Boolean exceptionThrown = false;

    Test.startTest();

    try {

        OpportunityManager.getOpportunityById(null);

    } catch (AuraHandledException e) {

        exceptionThrown = true;
    }

    Test.stopTest();

    System.assertEquals(
        true,
        exceptionThrown,
        'Retrieving without an opportunity ID must be rejected.'
    );
}


// ==========================================
// TEST GET OPPORTUNITIES BY NULL IDS
// ==========================================

@IsTest
static void testGetOpportunitiesByNullIds() {

    Test.startTest();

    List<Opportunity> results =
        OpportunityManager.getOpportunitiesById(null);

    Test.stopTest();

    System.assertEquals(
        0,
        results.size(),
        'A null ID list must return an empty list.'
    );
}


// ==========================================
// TEST UPDATE WITHOUT NAME
// ==========================================

@IsTest
static void testUpdateWithoutName() {

    Opportunity opp = getTestOpportunity();

    Boolean exceptionThrown = false;

    Test.startTest();

    try {

        OpportunityManager.updateOpportunity(
            opp.Id,
            null,
            'Prospecting',
            String.valueOf(Date.today().addDays(30)),
            null,
            null,
            null,
            null
        );

    } catch (AuraHandledException e) {

        exceptionThrown = true;
    }

    Test.stopTest();

    System.assertEquals(
        true,
        exceptionThrown,
        'Updating without a name must be rejected.'
    );
}


// ==========================================
// TEST UPDATE WITH INVALID DATE
// ==========================================

@IsTest
static void testUpdateWithInvalidDate() {

    Opportunity opp = getTestOpportunity();

    Boolean exceptionThrown = false;

    Test.startTest();

    try {

        OpportunityManager.updateOpportunity(
            opp.Id,
            'Voyage Modifié',
            'Prospecting',
            'InvalidDate',
            null,
            null,
            null,
            null
        );

    } catch (AuraHandledException e) {

        exceptionThrown = true;
    }

    Test.stopTest();

    System.assertEquals(
        true,
        exceptionThrown,
        'Updating with an invalid date must be rejected.'
    );
}


// ==========================================
// TEST CREATE WITH TRIP INFORMATION
// ==========================================

@IsTest
static void testCreateWithTripInformation() {

    Account acc = getTestAccount();

    Test.startTest();

    Opportunity created =
        OpportunityManager.createOpportunity(
            acc.Id,
            'Voyage Madrid',
            'Prospecting',
            String.valueOf(Date.today().addDays(30)),
            'Espagne',
            String.valueOf(Date.today().addDays(40)),
            String.valueOf(Date.today().addDays(45)),
            12
        );

    Test.stopTest();

    System.assertEquals('Espagne', created.Destination__c);
    System.assertEquals(Date.today().addDays(40), created.StartDate__c);
    System.assertEquals(Date.today().addDays(45), created.EndDate__c);
    System.assertEquals(12, created.NumberOfParticipant__c);
}


// ==========================================
// TEST CREATE WITH INVALID TRIP DATES
// ==========================================

@IsTest
static void testCreateWithEndBeforeStart() {

    Account acc = getTestAccount();

    Boolean exceptionThrown = false;

    try {

        OpportunityManager.createOpportunity(
            acc.Id,
            'Voyage Invalide',
            'Prospecting',
            String.valueOf(Date.today().addDays(30)),
            'Italie',
            String.valueOf(Date.today().addDays(45)),
            String.valueOf(Date.today().addDays(40)),
            10
        );

    } catch (AuraHandledException e) {

        exceptionThrown = true;
    }

    System.assertEquals(
        true,
        exceptionThrown,
        'An end date before the start date must be rejected.'
    );
}


// ==========================================
// TEST CLOSED WON WITHOUT TRIP INFORMATION
// (règle de validation TripInfo_Required_When_Won)
// ==========================================

@IsTest
static void testClosedWonWithoutTripInformation() {

    Opportunity opp = getTestOpportunity();

    Boolean exceptionThrown = false;

    try {

        OpportunityManager.updateOpportunity(
            opp.Id,
            opp.Name,
            'Closed Won',
            String.valueOf(opp.CloseDate),
            null,
            null,
            null,
            null
        );

    } catch (AuraHandledException e) {

        exceptionThrown = true;
    }

    System.assertEquals(
        true,
        exceptionThrown,
        'Closed Won without trip information must be rejected.'
    );
}

}
