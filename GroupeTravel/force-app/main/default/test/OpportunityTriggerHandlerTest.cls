@IsTest
private class OpportunityTriggerHandlerTest {

    private static Opportunity createOpportunity() {
        Account acc = new Account(Name = 'GlobalGroupTravel Test');
        insert acc;
        Opportunity opp = new Opportunity(
            Name = 'Voyage Test',
            AccountId = acc.Id,
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Amount = 5000,
            Destination__c = 'France',
            StartDate__c = Date.today().addDays(10),
            EndDate__c = Date.today().addDays(20),
            NumberOfParticipant__c = 10,
            Discount_Percent__c = 5
        );
        insert opp;
        return opp;
    }

    @IsTest
    static void closedWonCreatesTrip() {
        Opportunity opp = createOpportunity();

        Test.startTest();
        opp.StageName = 'Closed Won';
        update opp;
        Test.stopTest();

        List<Trip__c> trips = [
            SELECT Trip_Title__c, Status__c, Destination__c, Start_Date__c, End_Date__c,
                   NumberOfParticipant__c, TotalCost__c, Account__c
            FROM Trip__c
            WHERE Opportunity__c = :opp.Id
        ];
        System.assertEquals(1, trips.size());
        System.assertEquals('Voyage Test', trips[0].Trip_Title__c);
        System.assertEquals('A venir', trips[0].Status__c);
        System.assertEquals('France', trips[0].Destination__c);
        System.assertEquals(opp.StartDate__c, trips[0].Start_Date__c);
        System.assertEquals(opp.EndDate__c, trips[0].End_Date__c);
        System.assertEquals(10, trips[0].NumberOfParticipant__c);
        System.assertEquals(5000, trips[0].TotalCost__c);
        System.assertEquals(opp.AccountId, trips[0].Account__c);
    }

    @IsTest
    static void otherStageDoesNotCreateTrip() {
        Opportunity opp = createOpportunity();

        opp.StageName = 'Negotiation/Review';
        update opp;

        System.assertEquals(0, [SELECT COUNT() FROM Trip__c WHERE Opportunity__c = :opp.Id]);
    }

    @IsTest
    static void noDuplicateTripWhenReopenedAndWonAgain() {
        Opportunity opp = createOpportunity();

        opp.StageName = 'Closed Won';
        update opp;
        opp.StageName = 'Negotiation/Review';
        update opp;
        opp.StageName = 'Closed Won';
        update opp;

        System.assertEquals(1, [SELECT COUNT() FROM Trip__c WHERE Opportunity__c = :opp.Id]);
    }

    @IsTest
    static void validationRuleBlocksInvalidDates() {
        Opportunity opp = createOpportunity();
        opp.EndDate__c = opp.StartDate__c.addDays(-1);
        try {
            update opp;
            System.assert(false, 'La règle de validation devait bloquer la sauvegarde');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('postérieure'), e.getMessage());
        }
    }

    @IsTest
    static void validationRuleRequiresTripInfoWhenWon() {
        Opportunity opp = createOpportunity();
        opp.Destination__c = null;
        opp.StageName = 'Closed Won';
        try {
            update opp;
            System.assert(false, 'La règle de validation devait bloquer la sauvegarde');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('obligatoires'), e.getMessage());
        }
    }
}
