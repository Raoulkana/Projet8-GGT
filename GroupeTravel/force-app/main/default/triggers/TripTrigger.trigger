trigger TripTrigger on Trip__c (before insert, before update) {
if (Trigger.isBefore && Trigger.isInsert) {

    TripTriggerHandler.beforeInsert(Trigger.new);

}

if (Trigger.isBefore && Trigger.isUpdate) {

    TripTriggerHandler.beforeUpdate(
        Trigger.new,
        Trigger.oldMap
    );

}
}