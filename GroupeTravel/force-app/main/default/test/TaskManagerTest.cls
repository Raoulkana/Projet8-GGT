@IsTest
private class TaskManagerTest {

    @TestSetup
    static void setupTestData() {
        insert new Account(Name = 'Compte Task Test', Phone = '0102030405');
    }

    private static Account getAccount() {
        return [SELECT Id FROM Account WHERE Name = 'Compte Task Test' LIMIT 1];
    }

    @IsTest
    static void testCreateTask() {
        Account acc = getAccount();

        Test.startTest();
        Task created = TaskManager.createTask(
            acc.Id, 'Appel de suivi', Date.today().addDays(3), null, null
        );
        Test.stopTest();

        System.assertNotEquals(null, created.Id);
        System.assertEquals('Appel de suivi', created.Subject);
        System.assertEquals('Not Started', created.Status);
        System.assertEquals('Normal', created.Priority);
        System.assertEquals(acc.Id, created.WhatId);
        System.assertEquals(UserInfo.getUserId(), created.OwnerId);
    }

    @IsTest
    static void testCreateTaskWithoutSubject() {
        try {
            TaskManager.createTask(getAccount().Id, ' ', null, null, null);
            System.assert(false, 'Une exception était attendue');
        } catch (TaskManagerException e) {
            System.assert(e.getMessage().contains('subject'));
        }
    }

    @IsTest
    static void testUpdateTask() {
        Task created = TaskManager.createTask(
            getAccount().Id, 'Rendez-vous', Date.today().addDays(1), null, null
        );

        Test.startTest();
        Task updated = TaskManager.updateTask(
            created.Id, 'Rendez-vous client', Date.today().addDays(5), 'Completed', 'High'
        );
        Test.stopTest();

        System.assertEquals('Rendez-vous client', updated.Subject);
        System.assertEquals('Completed', updated.Status);
        System.assertEquals('High', updated.Priority);
    }

    @IsTest
    static void testUpdateTaskWithoutId() {
        try {
            TaskManager.updateTask(null, 'Sujet', null, null, null);
            System.assert(false, 'Une exception était attendue');
        } catch (TaskManagerException e) {
            System.assert(e.getMessage().contains('Task ID'));
        }
    }

    @IsTest
    static void testDeleteTask() {
        Task created = TaskManager.createTask(
            getAccount().Id, 'À supprimer', null, null, null
        );

        Test.startTest();
        TaskManager.deleteTask(created.Id);
        Test.stopTest();

        System.assertEquals(0, [SELECT COUNT() FROM Task WHERE Id = :created.Id]);
    }

    @IsTest
    static void testDeleteTaskWithoutId() {
        try {
            TaskManager.deleteTask(null);
            System.assert(false, 'Une exception était attendue');
        } catch (TaskManagerException e) {
            System.assert(e.getMessage().contains('Task ID'));
        }
    }

    @IsTest
    static void testGetTasksByWhatId() {
        Account acc = getAccount();
        TaskManager.createTask(acc.Id, 'Tâche 1', Date.today(), null, null);
        TaskManager.createTask(acc.Id, 'Tâche 2', Date.today().addDays(2), null, null);

        List<Task> tasks = TaskManager.getTasksByWhatId(acc.Id);

        System.assertEquals(2, tasks.size());
    }

    @IsTest
    static void testGetTaskByIdNotFoundOrNull() {
        try {
            TaskManager.getTaskById(null);
            System.assert(false, 'Une exception était attendue');
        } catch (TaskManagerException e) {
            System.assert(e.getMessage().contains('Task ID'));
        }
        try {
            TaskManager.getTasksByWhatId(null);
            System.assert(false, 'Une exception était attendue');
        } catch (TaskManagerException e) {
            System.assert(e.getMessage().contains('Related record'));
        }
    }
}
