@isTest
private class GlobalSearchManagerTest {

    @testSetup
    static void setupTestData() {

        // Création d'un compte
        Account acc = new Account(
            Name = 'Global Travel Paris',
            Phone = '0102030405'
        );
        insert acc;

        // Création d'un voyage
       Trip__c trip = new Trip__c(
    StartDate__c = Date.today().addDays(10),
    EndDate__c = Date.today().addDays(20),
    Status__c = 'A venir',
    Destination__c = 'France',
    NumberOfParticipant__c = 10
          );
          insert trip;
    }

    // Test de recherche d'un compte
    @isTest
    static void testSearchAccount() {

        // SOSL ne retourne rien dans un test sans résultats fixés
        Test.setFixedSearchResults(new List<Id>{
            [SELECT Id FROM Account WHERE Name = 'Global Travel Paris' LIMIT 1].Id
        });

        Test.startTest();

        List<List<SObject>> results =
            GlobalSearchManager.searchRecords('Global Travel');

        Test.stopTest();

        System.assertNotEquals(null, results);
        System.assertEquals(2, results.size());

        System.assert(
            results[0].size() > 0,
            'Un compte doit être trouvé.'
        );

        Account acc = (Account) results[0][0];

        System.assertEquals(
            'Global Travel Paris',
            acc.Name
        );
    }

    // Test de recherche d'un voyage
    @isTest
    static void testSearchTrip() {

        // SOSL ne retourne rien dans un test sans résultats fixés
        Test.setFixedSearchResults(new List<Id>{
            [SELECT Id FROM Trip__c LIMIT 1].Id
        });

        Test.startTest();

        List<List<SObject>> results =
            GlobalSearchManager.searchRecords('Voyage Paris');

        Test.stopTest();

        System.assertNotEquals(null, results);
        System.assertEquals(2, results.size());

        System.assert(
            results[1].size() > 0,
            'Un voyage doit être trouvé.'
        );

        Trip__c trip = (Trip__c) results[1][0];

        System.assertEquals(
             'France',
             trip.Destination__c
            );
    }

    // Test avec un mot-clé vide
    @isTest
    static void testSearchEmptyKeyword() {

        try {

            GlobalSearchManager.searchRecords('');

            System.assert(
                false,
                'Une exception aurait dû être déclenchée.'
            );

        } catch (AuraHandledException e) {

            System.assert(true);
        }
    }

    // Test avec un mot-clé contenant uniquement des espaces
    @isTest
    static void testSearchBlankKeyword() {

        try {

            GlobalSearchManager.searchRecords('   ');

            System.assert(
                false,
                'Une exception aurait dû être déclenchée.'
            );

        } catch (AuraHandledException e) {

            System.assert(true);
        }
    }

    // Test avec un mot-clé trop court
    @isTest
    static void testSearchShortKeyword() {

        try {

            GlobalSearchManager.searchRecords('A');

            System.assert(
                false,
                'Une exception aurait dû être déclenchée.'
            );

        } catch (AuraHandledException e) {

            System.assert(true);
        }
    }

    // Test avec un mot-clé trop long
    @isTest
    static void testSearchLongKeyword() {

        String longKeyword = '';

        for (Integer i = 0; i < 101; i++) {
            longKeyword += 'A';
        }

        try {

            GlobalSearchManager.searchRecords(longKeyword);

            System.assert(
                false,
                'Une exception aurait dû être déclenchée.'
            );

        } catch (AuraHandledException e) {

            System.assert(true);
        }
    }

    // Test de l'échappement des caractères réservés SOSL
    @isTest
    static void testEscapeSosl() {

        System.assertEquals('Paris', GlobalSearchManager.escapeSosl('Paris'));
        System.assertEquals('a\\*b', GlobalSearchManager.escapeSosl('a*b'));
        System.assertEquals('o\\\'brien', GlobalSearchManager.escapeSosl('o\'brien'));
    }
}
