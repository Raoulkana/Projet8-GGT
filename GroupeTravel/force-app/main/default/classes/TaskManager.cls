/**
 * CRUD sécurisé sur l'objet Task (suivi des interactions clients).
 * Une tâche est rattachée à un Account, une Opportunity ou un Trip__c via WhatId
 * et attribuée à un utilisateur via OwnerId.
 * Toutes les opérations s'exécutent en USER_MODE.
 */
public with sharing class TaskManager {

    private static final String DEFAULT_STATUS = 'Not Started';
    private static final String DEFAULT_PRIORITY = 'Normal';
    private static final Integer MAX_TASKS = 200;

    // =========================
    // CREATE TASK
    // =========================
    @AuraEnabled
    public static Task createTask(
        Id whatId,
        String subject,
        Date activityDate,
        String status,
        String priority
    ) {

        validateSubject(subject);

        Task task = new Task(
            WhatId = whatId,
            Subject = subject.trim(),
            ActivityDate = activityDate,
            Status = String.isBlank(status) ? DEFAULT_STATUS : status,
            Priority = String.isBlank(priority) ? DEFAULT_PRIORITY : priority,
            OwnerId = UserInfo.getUserId()
        );

        Database.insert(task, AccessLevel.USER_MODE);

        return getTaskById(task.Id);
    }

    // =========================
    // UPDATE TASK
    // =========================
    @AuraEnabled
    public static Task updateTask(
        Id taskId,
        String subject,
        Date activityDate,
        String status,
        String priority
    ) {

        if (taskId == null) {
            throw new TaskManagerException('Task ID is required');
        }

        validateSubject(subject);

        Task task = getTaskById(taskId);

        task.Subject = subject.trim();
        task.ActivityDate = activityDate;

        if (String.isNotBlank(status)) {
            task.Status = status;
        }
        if (String.isNotBlank(priority)) {
            task.Priority = priority;
        }

        Database.update(task, AccessLevel.USER_MODE);

        return getTaskById(task.Id);
    }

    // =========================
    // DELETE TASK
    // =========================
    @AuraEnabled
    public static void deleteTask(Id taskId) {

        if (taskId == null) {
            throw new TaskManagerException('Task ID is required');
        }

        Database.delete(getTaskById(taskId), AccessLevel.USER_MODE);
    }

    // =========================
    // GET TASK BY ID
    // =========================
    @AuraEnabled(cacheable=true)
    public static Task getTaskById(Id taskId) {

        if (taskId == null) {
            throw new TaskManagerException('Task ID is required');
        }

        List<Task> tasks = [
            SELECT Id, Subject, Status, Priority, ActivityDate, WhatId, OwnerId
            FROM Task
            WHERE Id = :taskId
            WITH USER_MODE
            LIMIT 1
        ];

        if (tasks.isEmpty()) {
            throw new TaskManagerException('Task not found');
        }

        return tasks[0];
    }

    // =========================
    // GET TASKS OF A RECORD (Account, Opportunity ou Trip__c)
    // =========================
    @AuraEnabled(cacheable=true)
    public static List<Task> getTasksByWhatId(Id whatId) {

        if (whatId == null) {
            throw new TaskManagerException('Related record ID is required');
        }

        return [
            SELECT Id, Subject, Status, Priority, ActivityDate, WhatId, OwnerId
            FROM Task
            WHERE WhatId = :whatId
            WITH USER_MODE
            ORDER BY ActivityDate DESC NULLS LAST
            LIMIT :MAX_TASKS
        ];
    }

    // =========================
    // VALIDATION
    // =========================
    private static void validateSubject(String subject) {

        if (String.isBlank(subject)) {
            throw new TaskManagerException('Task subject is required');
        }
    }
}
