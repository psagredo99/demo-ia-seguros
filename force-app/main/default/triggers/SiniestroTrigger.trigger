trigger SiniestroTrigger on Siniestro__c(before insert, before update) {
    SiniestroTriggerHandler.handle(Trigger.operationType, Trigger.new, Trigger.oldMap);
}
