public with sharing class ContractManager {

    @AuraEnabled
    public static Contract createContract(
        Id accountId,
        String contractName,
        String startDate,
        String endDate
    ) {

        if (accountId == null) {
            throw new IllegalArgumentException('Account ID is required');
        }

        validateContractName(contractName);

        Integer contractTerm = calculateContractTerm(startDate, endDate);

        Contract c = new Contract(
            AccountId = accountId,
            Name = contractName,
            StartDate = Date.valueOf(startDate),
            ContractTerm = contractTerm,
            Status = 'Draft'
        );

        Database.insert(c, AccessLevel.USER_MODE);

        return getContractById(c.Id);
    }

    @AuraEnabled
    public static Contract updateContract(
        Id contractId,
        String contractName,
        String startDate,
        String endDate
    ) {

        if (contractId == null) {
            throw new IllegalArgumentException('Contract ID is required');
        }

        validateContractName(contractName);

        Integer contractTerm = calculateContractTerm(startDate, endDate);

        Contract c = getContractById(contractId);

        if (c == null) {
            throw new IllegalArgumentException('Contract not found');
        }

        c.Name = contractName;
        c.StartDate = Date.valueOf(startDate);
        c.ContractTerm = contractTerm;

        Database.update(c, AccessLevel.USER_MODE);

        return getContractById(c.Id);
    }

    @AuraEnabled
    public static void deleteContract(Id contractId) {

        if (contractId == null) {
            throw new IllegalArgumentException('Contract ID is required');
        }

        Contract c = getContractById(contractId);

        if (c == null) {
            throw new IllegalArgumentException('Contract not found');
        }

        Database.delete(c, AccessLevel.USER_MODE);
    }

    @AuraEnabled(cacheable=true)
    public static Contract getContractById(Id contractId) {

        if (contractId == null) {
            throw new IllegalArgumentException('Contract ID is required');
        }

        List<Contract> contracts = [
            SELECT Id, Name, AccountId, StartDate, EndDate,
                   ContractTerm, Status
            FROM Contract
            WHERE Id = :contractId
            WITH USER_MODE
            LIMIT 1
        ];

        if (contracts.isEmpty()) {
            return null;
        }

        return contracts[0];
    }

    @AuraEnabled(cacheable=true)
    public static List<Contract> getContractsById(List<Id> contractIds) {

        if (contractIds == null || contractIds.isEmpty()) {
            return new List<Contract>();
        }

        return [
            SELECT Id, Name, AccountId, StartDate, EndDate,
                   ContractTerm, Status
            FROM Contract
            WHERE Id IN :contractIds
            WITH USER_MODE
        ];
    }

    private static void validateContractName(String contractName) {

        if (String.isBlank(contractName)) {
            throw new IllegalArgumentException('Contract Name is required');
        }
    }

    private static Integer calculateContractTerm(
        String startDate,
        String endDate
    ) {

        if (String.isBlank(startDate)) {
            throw new IllegalArgumentException('Start Date is required');
        }

        if (String.isBlank(endDate)) {
            throw new IllegalArgumentException('End Date is required');
        }

        Date start;
        Date endD;

        try {
            start = Date.valueOf(startDate);
            endD = Date.valueOf(endDate);
        } catch (Exception e) {
            throw new IllegalArgumentException('Invalid date format');
        }

        if (start >= endD) {
            throw new IllegalArgumentException(
                'Start Date must be before End Date'
            );
        }

        Integer months =
            (endD.year() - start.year()) * 12
            + (endD.month() - start.month()) + 1;

        Date calculatedEndDate = start.addMonths(months).addDays(-1);

        if (calculatedEndDate != endD) {
            throw new IllegalArgumentException(
                'End Date must correspond to a whole number of contract months'
            );
        }

        return months;
    }
}