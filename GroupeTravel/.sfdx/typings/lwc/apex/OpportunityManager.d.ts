declare module "@salesforce/apex/OpportunityManager.createOpportunity" {
  export default function createOpportunity(param: {accountId: any, opportunityName: any, stageName: any, closeDate: any, destination: any, startDate: any, endDate: any, numberOfParticipants: any}): Promise<any>;
}
declare module "@salesforce/apex/OpportunityManager.updateOpportunity" {
  export default function updateOpportunity(param: {opportunityId: any, opportunityName: any, stageName: any, closeDate: any, destination: any, startDate: any, endDate: any, numberOfParticipants: any}): Promise<any>;
}
declare module "@salesforce/apex/OpportunityManager.deleteOpportunity" {
  export default function deleteOpportunity(param: {opportunityId: any}): Promise<any>;
}
declare module "@salesforce/apex/OpportunityManager.getOpportunityById" {
  export default function getOpportunityById(param: {opportunityId: any}): Promise<any>;
}
declare module "@salesforce/apex/OpportunityManager.getOpportunitiesById" {
  export default function getOpportunitiesById(param: {opportunityIds: any}): Promise<any>;
}
declare module "@salesforce/apex/OpportunityManager.getMyOpportunities" {
  export default function getMyOpportunities(): Promise<any>;
}
