@IsTest
private class UpdateTripStatusBatchTest {

    // Création d'un voyage pour les tests
    private static Trip__c createTrip(
        String name,
        Date startDate,
        Date endDate,
        String status
    ) {
        Trip__c trip = new Trip__c();

        trip.Name = name;
        trip.StartDate__c = startDate;
        trip.EndDate__c = endDate;
        trip.Status__c = status;
        trip.Destination__c = 'France';
        trip.NumberOfParticipant__c = 10;

        return trip;
    }


    // TEST 1 : Voyage à venir
    @IsTest
    static void testUpcomingTrip() {

        Trip__c trip = createTrip(
            'Voyage Futur',
            Date.today().addDays(10),
            Date.today().addDays(20),
            'En cours'
        );

        insert trip;

        Test.startTest();

        UpdateTripStatusBatch batch = new UpdateTripStatusBatch();

        Database.executeBatch(batch, 200);

        Test.stopTest();

        Trip__c result = [
            SELECT Status__c
            FROM Trip__c
            WHERE Id = :trip.Id
        ];

        System.assertEquals(
            'A venir',
            result.Status__c,
            'Un voyage dont la date de début est future doit être A venir.'
        );
    }


    // TEST 2 : Voyage en cours
    @IsTest
    static void testInProgressTrip() {

        Trip__c trip = createTrip(
            'Voyage Actuel',
            Date.today().addDays(-2),
            Date.today().addDays(5),
            'A venir'
        );

        insert trip;

        Test.startTest();

        Database.executeBatch(
            new UpdateTripStatusBatch(),
            200
        );

        Test.stopTest();

        Trip__c result = [
            SELECT Status__c
            FROM Trip__c
            WHERE Id = :trip.Id
        ];

        System.assertEquals(
            'En cours',
            result.Status__c,
            'Un voyage dont la date actuelle est comprise entre début et fin doit être En cours.'
        );
    }


    // TEST 3 : Voyage terminé
    @IsTest
    static void testCompletedTrip() {

        Trip__c trip = createTrip(
            'Voyage Terminé',
            Date.today().addDays(-20),
            Date.today().addDays(-5),
            'En cours'
        );

        insert trip;

        Test.startTest();

        Database.executeBatch(
            new UpdateTripStatusBatch(),
            200
        );

        Test.stopTest();

        Trip__c result = [
            SELECT Status__c
            FROM Trip__c
            WHERE Id = :trip.Id
        ];

        System.assertEquals(
            'Terminé',
            result.Status__c,
            'Un voyage dont la date de fin est passée doit être Terminé.'
        );
    }


    // TEST 4 : Un voyage annulé ne doit jamais être modifié
    @IsTest
    static void testCancelledTrip() {

        Trip__c trip = createTrip(
            'Voyage Annulé',
            Date.today().addDays(-10),
            Date.today().addDays(-5),
            'Annulé'
        );

        insert trip;

        Test.startTest();

        Database.executeBatch(
            new UpdateTripStatusBatch(),
            200
        );

        Test.stopTest();

        Trip__c result = [
            SELECT Status__c
            FROM Trip__c
            WHERE Id = :trip.Id
        ];

        System.assertEquals(
            'Annulé',
            result.Status__c,
            'Un voyage annulé doit conserver son statut Annulé.'
        );
    }


    // TEST 5 : Un voyage sans changement de statut
    @IsTest
    static void testNoStatusChange() {

        Trip__c trip = createTrip(
            'Voyage Stable',
            Date.today().addDays(10),
            Date.today().addDays(20),
            'A venir'
        );

        insert trip;

        Test.startTest();

        Database.executeBatch(
            new UpdateTripStatusBatch(),
            200
        );

        Test.stopTest();

        Trip__c result = [
            SELECT Status__c
            FROM Trip__c
            WHERE Id = :trip.Id
        ];

        System.assertEquals(
            'A venir',
            result.Status__c,
            'Le statut doit rester A venir si aucune modification est nécessaire.'
        );
    }


    // TEST 6 : Plusieurs voyages traités simultanément
    @IsTest
    static void testMultipleTrips() {

        List<Trip__c> trips = new List<Trip__c>();

        trips.add(createTrip(
            'Voyage Futur Multiple',
            Date.today().addDays(15),
            Date.today().addDays(25),
            'En cours'
        ));

        trips.add(createTrip(
            'Voyage Actuel Multiple',
            Date.today().addDays(-2),
            Date.today().addDays(5),
            'A venir'
        ));

        trips.add(createTrip(
            'Voyage Passé Multiple',
            Date.today().addDays(-20),
            Date.today().addDays(-10),
            'En cours'
        ));

        trips.add(createTrip(
            'Voyage Annulé Multiple',
            Date.today().addDays(-10),
            Date.today().addDays(-5),
            'Annulé'
        ));

        insert trips;

        Test.startTest();

        UpdateTripStatusBatch batch = new UpdateTripStatusBatch();

        Database.executeBatch(batch, 200);

        Test.stopTest();

        Map<String, Trip__c> results = new Map<String, Trip__c>();

        for (Trip__c trip : [
            SELECT Name, Status__c
            FROM Trip__c
            WHERE Id IN :trips
        ]) {
            results.put(trip.Name, trip);
        }

        System.assertEquals(
            'A venir',
            results.get('Voyage Futur Multiple').Status__c
        );

        System.assertEquals(
            'En cours',
            results.get('Voyage Actuel Multiple').Status__c
        );

        System.assertEquals(
            'Terminé',
            results.get('Voyage Passé Multiple').Status__c
        );

        System.assertEquals(
            'Annulé',
            results.get('Voyage Annulé Multiple').Status__c
        );
    }


    // TEST 7 : Vérifier les limites exactes des dates
    @IsTest
    static void testDateBoundaries() {

        List<Trip__c> trips = new List<Trip__c>();

        // Le voyage commence aujourd'hui.
        trips.add(createTrip(
            'Début Aujourd hui',
            Date.today(),
            Date.today().addDays(5),
            'A venir'
        ));

        // Le voyage se termine aujourd'hui.
        trips.add(createTrip(
            'Fin Aujourd hui',
            Date.today().addDays(-5),
            Date.today(),
            'Terminé'
        ));

        insert trips;

        Test.startTest();

        Database.executeBatch(
            new UpdateTripStatusBatch(),
            200
        );

        Test.stopTest();

        List<Trip__c> results = [
            SELECT Name, Status__c
            FROM Trip__c
            WHERE Id IN :trips
        ];

        for (Trip__c trip : results) {

            if (trip.Name == 'Début Aujourd hui') {
                System.assertEquals(
                    'En cours',
                    trip.Status__c,
                    'Un voyage qui commence aujourd hui doit être En cours.'
                );
            }

            if (trip.Name == 'Fin Aujourd hui') {
                System.assertEquals(
                    'En cours',
                    trip.Status__c,
                    'Un voyage qui se termine aujourd hui doit être En cours.'
                );
            }
        }
    }
}