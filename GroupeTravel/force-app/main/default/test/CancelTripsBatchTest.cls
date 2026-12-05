@isTest
public class CancelTripsBatchTest {
/**

 * Test 1 :

 * Vérifie que les voyages ayant moins de 10 participants

 * sont annulés lorsqu'ils commencent dans les 7 prochains jours.

 */

@IsTest

static void testCancelTripsWithInsufficientParticipants() {

    Date todayDate = Date.today();

    Trip__c trip1 = new Trip__c(

        Name = 'Voyage Rome',

        Destination__c = 'Rome',

        StartDate__c = todayDate.addDays(3),

        EndDate__c = todayDate.addDays(6),

        NumberOfParticipant__c = 5,

        Status__c = 'A venir'

    );

    Trip__c trip2 = new Trip__c(

        Name = 'Voyage Paris',

        Destination__c = 'Paris',

        StartDate__c = todayDate.addDays(7),

        EndDate__c = todayDate.addDays(10),

        NumberOfParticipant__c = 8,

        Status__c = 'A venir'

    );

    insert new List<Trip__c>{trip1, trip2};

    Test.startTest();

    Database.executeBatch(new CancelTripsBatch(), 200);

    Test.stopTest();

    List<Trip__c> updatedTrips = [

        SELECT Id, Status__c

        FROM Trip__c

        WHERE Id IN :new Set<Id>{trip1.Id, trip2.Id}

    ];

    System.assertEquals(2, updatedTrips.size());

    for (Trip__c trip : updatedTrips) {

        System.assertEquals(

            'Annulé',

            trip.Status__c,

            'Le voyage aurait dû être annulé.'

        );

    }

}

/**

 * Test 2 :

 * Vérifie qu'un voyage ayant au moins 10 participants

 * n'est pas annulé.

 */

@IsTest

static void testTripsWithEnoughParticipants() {

    Trip__c trip = new Trip__c(

        Name = 'Voyage Madrid',

        Destination__c = 'Madrid',

        StartDate__c = Date.today().addDays(5),

        EndDate__c = Date.today().addDays(8),

        NumberOfParticipant__c = 15,

        Status__c = 'A venir'

    );

    insert trip;

    Test.startTest();

    Database.executeBatch(new CancelTripsBatch(), 200);

    Test.stopTest();

    trip = [

        SELECT Status__c

        FROM Trip__c

        WHERE Id = :trip.Id

    ];

    System.assertEquals(

        'A venir',

        trip.Status__c,

        'Un voyage ayant suffisamment de participants ne doit pas être annulé.'

    );

}

/**

 * Test 3 :

 * Vérifie qu'un voyage déjà annulé

 * conserve son statut.

 */

@IsTest

static void testAlreadyCancelledTrip() {

    Trip__c trip = new Trip__c(

        Name = 'Voyage Berlin',

        Destination__c = 'Berlin',

        StartDate__c = Date.today().addDays(4),

        EndDate__c = Date.today().addDays(7),

        NumberOfParticipant__c = 3,

        Status__c = 'Annulé'

    );

    insert trip;

    Test.startTest();

    Database.executeBatch(new CancelTripsBatch(), 200);

    Test.stopTest();

    trip = [

        SELECT Status__c

        FROM Trip__c

        WHERE Id = :trip.Id

    ];

    System.assertEquals(

        'Annulé',

        trip.Status__c,

        'Le statut du voyage doit rester Annulé.'

    );

}

/**

 * Test 4 :

 * Vérifie qu'un voyage dont le départ est après J+7

 * n'est pas annulé.

 */

@IsTest

static void testTripOutsideDateRange() {

    Trip__c trip = new Trip__c(

        Name = 'Voyage Tokyo',

        Destination__c = 'Tokyo',

        StartDate__c = Date.today().addDays(10),

        EndDate__c = Date.today().addDays(15),

        NumberOfParticipant__c = 2,

        Status__c = 'A venir'

    );

    insert trip;

    Test.startTest();

    Database.executeBatch(new CancelTripsBatch(), 200);

    Test.stopTest();

    trip = [

        SELECT Status__c

        FROM Trip__c

        WHERE Id = :trip.Id

    ];

    System.assertEquals(

        'A venir',

        trip.Status__c,

        'Un voyage hors de la plage de 7 jours ne doit pas être annulé.'

    );

}
}