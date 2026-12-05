@IsTest
private class TripBatchSchedulerTest {

    // TEST 1 : Vérifier l'exécution du Scheduler
    @IsTest
    static void testSchedulerExecution() {

        Test.startTest();

        // Planification du Scheduler
        String jobId = System.schedule(
            'Test Trip Batch Scheduler',
            '0 0 2 * * ?',
            new TripBatchScheduler()
        );

        Test.stopTest();

        // Vérification de la planification
        System.assertNotEquals(
            null,
            jobId,
            'Le Scheduler doit être correctement planifié.'
        );

        // Vérification de l'existence du CronTrigger
        CronTrigger scheduledJob = [
            SELECT Id, CronExpression, State
            FROM CronTrigger
            WHERE Id = :jobId
        ];

        System.assertEquals(
            '0 0 2 * * ?',
            scheduledJob.CronExpression,
            'L\'expression CRON doit correspondre à la planification quotidienne.'
        );
    }


    // TEST 2 : Vérifier que le Scheduler peut être exécuté plusieurs fois
    @IsTest
    static void testMultipleSchedulerExecutions() {

        Test.startTest();

        String jobId1 = System.schedule(
            'Test Scheduler 1',
            '0 0 3 * * ?',
            new TripBatchScheduler()
        );

        String jobId2 = System.schedule(
            'Test Scheduler 2',
            '0 0 4 * * ?',
            new TripBatchScheduler()
        );

        Test.stopTest();

        System.assertNotEquals(
            null,
            jobId1,
            'Le premier Scheduler doit être planifié.'
        );

        System.assertNotEquals(
            null,
            jobId2,
            'Le deuxième Scheduler doit être planifié.'
        );

        System.assertNotEquals(
            jobId1,
            jobId2,
            'Chaque planification doit avoir son propre identifiant.'
        );
    }
}