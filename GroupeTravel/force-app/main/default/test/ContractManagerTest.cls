@IsTest
private class ContractManagerTest {
@TestSetup
static void setupTestData() {
    Account testAccount = new Account(
        Name = 'Compte Test Contrat'
    );
    insert testAccount;
}

// Récupération du compte de test
private static Id getTestAccountId() {
    return [
        SELECT Id
        FROM Account
        WHERE Name = 'Compte Test Contrat'
        LIMIT 1
    ].Id;
}

// Création d'un contrat
@IsTest
static void testCreateContract() {

    Id accountId = getTestAccountId();

    Test.startTest();

    Contract result = ContractManager.createContract(
        accountId,
        'Contrat Test',
        '2026-01-01',
        '2026-01-31'
    );

    Test.stopTest();

    System.assertNotEquals(null, result.Id);
    System.assertEquals('Contrat Test', result.Name);
    System.assertEquals(accountId, result.AccountId);
    System.assertEquals(Date.newInstance(2026, 1, 1), result.StartDate);
    System.assertEquals(Date.newInstance(2026, 1, 31), result.EndDate);
    System.assertEquals(1, result.ContractTerm);
    System.assertEquals('Draft', result.Status);
}

// Modification d'un contrat
@IsTest
static void testUpdateContract() {

    Id accountId = getTestAccountId();

    Contract createdContract = ContractManager.createContract(
        accountId,
        'Ancien Contrat',
        '2026-01-01',
        '2026-01-31'
    );

    Test.startTest();

    Contract updatedContract = ContractManager.updateContract(
        createdContract.Id,
        'Contrat Modifie',
        '2026-02-01',
        '2026-03-31'
    );

    Test.stopTest();

    System.assertEquals('Contrat Modifie', updatedContract.Name);
    System.assertEquals(
        Date.newInstance(2026, 2, 1),
        updatedContract.StartDate
    );
    System.assertEquals(
        Date.newInstance(2026, 3, 31),
        updatedContract.EndDate
    );
    System.assertEquals(2, updatedContract.ContractTerm);
}

// Suppression d'un contrat
@IsTest
static void testDeleteContract() {

    Id accountId = getTestAccountId();

    Contract createdContract = ContractManager.createContract(
        accountId,
        'Contrat A Supprimer',
        '2026-01-01',
        '2026-01-31'
    );

    Test.startTest();

    ContractManager.deleteContract(createdContract.Id);

    Test.stopTest();

    List<Contract> results = [
        SELECT Id
        FROM Contract
        WHERE Id = :createdContract.Id
    ];

    System.assertEquals(0, results.size());
}

// Récupération d'un contrat par son ID
@IsTest
static void testGetContractById() {

    Id accountId = getTestAccountId();

    Contract createdContract = ContractManager.createContract(
        accountId,
        'Contrat Recherche',
        '2026-01-01',
        '2026-01-31'
    );

    Test.startTest();

    Contract result = ContractManager.getContractById(
        createdContract.Id
    );

    Test.stopTest();

    System.assertEquals(createdContract.Id, result.Id);
    System.assertEquals('Contrat Recherche', result.Name);
}

// Récupération de plusieurs contrats
@IsTest
static void testGetContractsById() {

    Id accountId = getTestAccountId();

    Contract contract1 = ContractManager.createContract(
        accountId,
        'Contrat 1',
        '2026-01-01',
        '2026-01-31'
    );

    Contract contract2 = ContractManager.createContract(
        accountId,
        'Contrat 2',
        '2026-02-01',
        '2026-02-28'
    );

    List<Id> contractIds = new List<Id>{
        contract1.Id,
        contract2.Id
    };

    Test.startTest();

    List<Contract> results =
        ContractManager.getContractsById(contractIds);

    Test.stopTest();

    System.assertEquals(2, results.size());
}

// Gestion d'une liste vide
@IsTest
static void testGetContractsByIdEmpty() {

    Test.startTest();

    List<Contract> results =
        ContractManager.getContractsById(new List<Id>());

    Test.stopTest();

    System.assertEquals(0, results.size());
}

// Création avec un AccountId nul
@IsTest
static void testCreateContractWithoutAccount() {

    try {
        ContractManager.createContract(
            null,
            'Contrat Test',
            '2026-01-01',
            '2026-01-31'
        );

        System.assert(false, 'Une exception était attendue.');

    } catch (IllegalArgumentException e) {
        System.assertEquals(
            'Account ID is required',
            e.getMessage()
        );
    }
}

// Création avec un nom vide
@IsTest
static void testCreateContractWithoutName() {

    try {
        ContractManager.createContract(
            getTestAccountId(),
            '',
            '2026-01-01',
            '2026-01-31'
        );

        System.assert(false, 'Une exception était attendue.');

    } catch (IllegalArgumentException e) {
        System.assertEquals(
            'Contract Name is required',
            e.getMessage()
        );
    }
}

// Création avec une date de début vide
@IsTest
static void testCreateContractWithoutStartDate() {

    try {
        ContractManager.createContract(
            getTestAccountId(),
            'Contrat Test',
            '',
            '2026-01-31'
        );

        System.assert(false, 'Une exception était attendue.');

    } catch (IllegalArgumentException e) {
        System.assertEquals(
            'Start Date is required',
            e.getMessage()
        );
    }
}

// Création avec une date de fin vide
@IsTest
static void testCreateContractWithoutEndDate() {

    try {
        ContractManager.createContract(
            getTestAccountId(),
            'Contrat Test',
            '2026-01-01',
            ''
        );

        System.assert(false, 'Une exception était attendue.');

    } catch (IllegalArgumentException e) {
        System.assertEquals(
            'End Date is required',
            e.getMessage()
        );
    }
}

// Vérification du format des dates
@IsTest
static void testCreateContractInvalidDate() {

    try {
        ContractManager.createContract(
            getTestAccountId(),
            'Contrat Test',
            'date-invalide',
            '2026-01-31'
        );

        System.assert(false, 'Une exception était attendue.');

    } catch (IllegalArgumentException e) {
        System.assertEquals(
            'Invalid date format',
            e.getMessage()
        );
    }
}

// Vérification de l'ordre des dates
@IsTest
static void testCreateContractInvalidDateOrder() {

    try {
        ContractManager.createContract(
            getTestAccountId(),
            'Contrat Test',
            '2026-02-01',
            '2026-01-31'
        );

        System.assert(false, 'Une exception était attendue.');

    } catch (IllegalArgumentException e) {
        System.assertEquals(
            'Start Date must be before End Date',
            e.getMessage()
        );
    }
}

// Vérification d'une durée qui ne correspond pas à un mois complet
@IsTest
static void testCreateContractInvalidTerm() {

    try {
        ContractManager.createContract(
            getTestAccountId(),
            'Contrat Test',
            '2026-01-01',
            '2026-01-15'
        );

        System.assert(false, 'Une exception était attendue.');

    } catch (IllegalArgumentException e) {
        System.assertEquals(
            'End Date must correspond to a whole number of contract months',
            e.getMessage()
        );
    }
}

// Modification avec un ID nul
@IsTest
static void testUpdateContractNullId() {

    try {
        ContractManager.updateContract(
            null,
            'Contrat Modifie',
            '2026-01-01',
            '2026-01-31'
        );

        System.assert(false, 'Une exception était attendue.');

    } catch (IllegalArgumentException e) {
        System.assertEquals(
            'Contract ID is required',
            e.getMessage()
        );
    }
}

// Suppression avec un ID nul
@IsTest
static void testDeleteContractNullId() {

    try {
        ContractManager.deleteContract(null);

        System.assert(false, 'Une exception était attendue.');

    } catch (IllegalArgumentException e) {
        System.assertEquals(
            'Contract ID is required',
            e.getMessage()
        );
    }
}

// Recherche avec un ID nul
@IsTest
static void testGetContractNullId() {

    try {
        ContractManager.getContractById(null);

        System.assert(false, 'Une exception était attendue.');

    } catch (IllegalArgumentException e) {
        System.assertEquals(
            'Contract ID is required',
            e.getMessage()
        );
    }
}

// Recherche d'un contrat inexistant
@IsTest
static void testGetContractNotFound() {

    Id accountId = getTestAccountId();

    Contract temporaryContract = ContractManager.createContract(
        accountId,
        'Contrat Temporaire',
        '2026-01-01',
        '2026-01-31'
    );

    ContractManager.deleteContract(temporaryContract.Id);

    Test.startTest();

    Contract result = ContractManager.getContractById(
        temporaryContract.Id
    );

    Test.stopTest();

    System.assertEquals(null, result);
}
}