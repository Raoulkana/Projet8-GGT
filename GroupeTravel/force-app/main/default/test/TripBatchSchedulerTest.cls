@IsTest
private class TripBatchSchedulerTest {

    @IsTest
    static void testSchedulerExecution() {

        Test.startTest();

        String jobId = System.schedule(
            'Test Trip Batch Scheduler',
            '0 0 2 * * ?',
            new TripBatchScheduler()
        );

        Test.stopTest();

        System.assertNotEquals(null, jobId);

        CronTrigger scheduledJob = [
            SELECT Id, CronExpression, State
            FROM CronTrigger
            WHERE Id = :jobId
        ];

        System.assertEquals(
            '0 0 2 * * ?',
            scheduledJob.CronExpression
        );
    }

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

        System.assertNotEquals(null, jobId1);
        System.assertNotEquals(null, jobId2);
        System.assertNotEquals(jobId1, jobId2);
    }
}