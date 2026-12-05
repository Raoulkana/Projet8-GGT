@IsTest

private class OpportunityTriggerHandlerTest {

    // Création d'une opportunité de test

    private static Opportunity createOpportunity(Account acc) {

        Opportunity opp = new Opportunity(

            Name = 'Voyage Test GlobalGroupTravel',

            AccountId = acc.Id,

            StageName = 'Prospecting',

            CloseDate = Date.today().addDays(30),

            Amount = 5000

        );

        Map<String, Schema.SObjectField> fields =

            Opportunity.SObjectType.getDescribe().fields.getMap();

        if (fields.containsKey('Destination__c')) {

            opp.put('Destination__c', 'France');

        }

        if (fields.containsKey('StartDate__c')) {

            opp.put('StartDate__c', Date.today().addDays(10));

        } else if (fields.containsKey('TripStartDate__c')) {

            opp.put('TripStartDate__c', Date.today().addDays(10));

        }

        if (fields.containsKey('EndDate__c')) {

            opp.put('EndDate__c', Date.today().addDays(20));

        } else if (fields.containsKey('TripEndDate__c')) {

            opp.put('TripEndDate__c', Date.today().addDays(20));

        }

        if (fields.containsKey('NumberOfParticipant__c')) {

            opp.put('NumberOfParticipant__c', 10);

        } else if (fields.containsKey('NumberOfParticipants__c')) {

            opp.put('NumberOfParticipants__c', 10);

        }

        return opp;

    }

    // Création du compte de test

    private static Account createAccount() {

        Account acc = new Account(

            Name = 'GlobalGroupTravel Test'

        );

        insert acc;

        return acc;

    }

    // TEST 1 : Vérifier la validation avant insertion

    @IsTest

    static void testBeforeInsert() {

        Account acc = createAccount();

        Opportunity opp = createOpportunity(acc);

        Test.startTest();

        OpportunityTriggerHandler.beforeInsert(

            new List<Opportunity>{opp}

        );

        Test.stopTest();

        System.assertEquals(

            false,

            opp.hasErrors(),

            'Une opportunité correctement renseignée ne doit pas générer d’erreur.'

        );

    }

    // TEST 2 : Vérifier la validation avant modification

    @IsTest

    static void testBeforeUpdate() {

        Account acc = createAccount();

        Opportunity opp = createOpportunity(acc);

        insert opp;

        Opportunity oldOpp = opp.clone(true, true, false, false);

        opp.Name = 'Voyage Test Modifié';

        Test.startTest();

        OpportunityTriggerHandler.beforeUpdate(

            new List<Opportunity>{opp},

            new Map<Id, Opportunity>{opp.Id => oldOpp}

        );

        Test.stopTest();

        System.assertEquals(

            false,

            opp.hasErrors(),

            'La modification d’une opportunité valide doit être autorisée.'

        );

    }

    // TEST 3 : Vérifier la création automatique d'un voyage

    @IsTest

    static void testTripCreation() {

        Account acc = createAccount();

        Opportunity opp = createOpportunity(acc);

        insert opp;

        Opportunity oldOpp = opp.clone(true, true, false, false);

        Opportunity newOpp = opp.clone(true, true, false, false);

        newOpp.StageName = 'Closed Won';

        Test.startTest();

        OpportunityTriggerHandler.afterUpdate(

            new List<Opportunity>{newOpp},

            new Map<Id, Opportunity>{opp.Id => oldOpp}

        );

        Test.stopTest();

        List<Trip__c> trips = [

            SELECT Id, Name, Status__c, Destination__c,

                   StartDate__c, EndDate__c,

                   NumberOfParticipant__c, TotalCost__c,

                   Account__c, Opportunity__c

            FROM Trip__c

            WHERE Opportunity__c = :opp.Id

        ];

        System.assertEquals(

            1,

            trips.size(),

            'Un seul voyage doit être créé après le passage à Closed Won.'

        );

        System.assertEquals(

            'A venir',

            trips[0].Status__c,

            'Le statut initial du voyage doit être A venir.'

        );

        System.assertEquals(

            'France',

            trips[0].Destination__c,

            'La destination doit être récupérée depuis l’opportunité.'

        );

        System.assertEquals(

            acc.Id,

            trips[0].Account__c,

            'Le compte doit être associé au voyage.'

        );

    }

    // TEST 4 : Empêcher la création de voyages en double

    @IsTest

    static void testPreventDuplicateTrip() {

        Account acc = createAccount();

        Opportunity opp = createOpportunity(acc);

        insert opp;

        Opportunity oldOpp = opp.clone(true, true, false, false);

        Opportunity newOpp = opp.clone(true, true, false, false);

        newOpp.StageName = 'Closed Won';

        Test.startTest();

        OpportunityTriggerHandler.afterUpdate(

            new List<Opportunity>{newOpp},

            new Map<Id, Opportunity>{opp.Id => oldOpp}

        );

        // Deuxième appel : le voyage existe déjà

        Opportunity reopenedOpp = newOpp.clone(true, true, false, false);

        reopenedOpp.StageName = 'Negotiation';

        Opportunity reopenedOld = newOpp.clone(true, true, false, false);

        OpportunityTriggerHandler.afterUpdate(

            new List<Opportunity>{reopenedOpp},

            new Map<Id, Opportunity>{opp.Id => reopenedOld}

        );

        // Troisième appel : retour à Closed Won

        OpportunityHandlerCall(newOpp, reopenedOpp);

        Test.stopTest();

        Integer tripCount = [

            SELECT COUNT()

            FROM Trip__c

            WHERE Opportunity__c = :opp.Id

        ];

        System.assertEquals(

            1,

            tripCount,

            'Une opportunité ne doit jamais générer deux voyages.'

        );

    }

    // TEST 5 : Vérifier les dates invalides

    @IsTest

    static void testInvalidTripDates() {

        Account acc = createAccount();

        Opportunity opp = createOpportunity(acc);

        Map<String, Schema.SObjectField> fields =

            Opportunity.SObjectType.getDescribe().fields.getMap();

        if (fields.containsKey('StartDate__c')) {

            opp.put('StartDate__c', Date.today().addDays(20));

            opp.put('EndDate__c', Date.today().addDays(10));

        } else if (fields.containsKey('TripStartDate__c')) {

            opp.put('TripStartDate__c', Date.today().addDays(20));

            opp.put('TripEndDate__c', Date.today().addDays(10));

        }

        Test.startTest();

        OpportunityTriggerHandler.beforeInsert(

            new List<Opportunity>{opp}

        );

        Test.stopTest();

        System.assert(

            opp.hasErrors(),

            'Une date de fin antérieure à la date de début doit générer une erreur.'

        );

    }

    // Méthode utilitaire pour simuler la réouverture puis le retour à Closed Won

    private static void OpportunityHandlerCall(

        Opportunity wonOpp,

        Opportunity reopenedOpp

    ) {

        OpportunityTriggerHandler.afterUpdate(

            new List<Opportunity>{wonOpp},

            new Map<Id, Opportunity>{wonOpp.Id => reopenedOpp}

        );

    }

}