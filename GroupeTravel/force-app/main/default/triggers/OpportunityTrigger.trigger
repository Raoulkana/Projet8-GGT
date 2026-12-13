trigger OpportunityTrigger on Opportunity (after update) {
    OpportunityTriggerHandler.createTripsForWonOpportunities(Trigger.new, Trigger.oldMap);
}
