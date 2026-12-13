declare module "@salesforce/apex/ContractManager.createContract" {
  export default function createContract(param: {accountId: any, contractName: any, startDate: any, endDate: any}): Promise<any>;
}
declare module "@salesforce/apex/ContractManager.updateContract" {
  export default function updateContract(param: {contractId: any, contractName: any, startDate: any, endDate: any}): Promise<any>;
}
declare module "@salesforce/apex/ContractManager.deleteContract" {
  export default function deleteContract(param: {contractId: any}): Promise<any>;
}
declare module "@salesforce/apex/ContractManager.getContractById" {
  export default function getContractById(param: {contractId: any}): Promise<any>;
}
declare module "@salesforce/apex/ContractManager.getContractsById" {
  export default function getContractsById(param: {contractIds: any}): Promise<any>;
}
