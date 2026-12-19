@IsTest
private class TripTriggerHandlerTest {

    private static Trip__c buildTrip(Integer startOffset, Integer endOffset) {
        return new Trip__c(
            StartDate__c = Date.today().addDays(startOffset),
            EndDate__c = Date.today().addDays(endOffset)
        );
    }

    @IsTest
    static void insertValidDatesSucceeds() {
        Trip__c trip = buildTrip(5, 10);
        insert trip;
        System.assertNotEquals(null, trip.Id);
    }

    @IsTest
    static void insertEndBeforeStartFails() {
        try {
            insert buildTrip(10, 5);
            System.assert(false, 'Une erreur était attendue');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('postérieure'), e.getMessage());
        }
    }

    @IsTest
    static void insertEndEqualsStartFails() {
        try {
            insert buildTrip(5, 5);
            System.assert(false, 'Une erreur était attendue');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('postérieure'), e.getMessage());
        }
    }

    @IsTest
    static void updateValidDatesSucceeds() {
        Trip__c trip = buildTrip(5, 10);
        insert trip;
        trip.EndDate__c = Date.today().addDays(12);
        update trip;
        System.assertEquals(Date.today().addDays(12), [SELECT EndDate__c FROM Trip__c WHERE Id = :trip.Id].EndDate__c);
    }

    @IsTest
    static void updateEndBeforeStartFails() {
        Trip__c trip = buildTrip(5, 10);
        insert trip;
        trip.EndDate__c = Date.today().addDays(1);
        try {
            update trip;
            System.assert(false, 'Une erreur était attendue');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('postérieure'), e.getMessage());
        }
    }
}
