@IsTest
private class AccountManagerTest {
    @TestSetup
    static void setupTestData() {
        Account testAccount = new Account(
            Name = 'Compte Test',
            Phone = '0102030405'
        );
        insert testAccount;
    }

// Test de création d'un compte
@IsTest
static void testCreateAccount() {
    Test.startTest();
    AccountManager.createAccount('Nouveau Compte', '0601020304');
    Test.stopTest();

    Account result = [
        SELECT Id, Name, Phone
        FROM Account
        WHERE Name = 'Nouveau Compte'
        LIMIT 1
    ];

    System.assertEquals('Nouveau Compte', result.Name);
    System.assertEquals('0601020304', result.Phone);
}

// Test de récupération d'un compte par son ID
@IsTest
static void testGetAccountById() {
    Account existingAccount = [
        SELECT Id FROM Account
        WHERE Name = 'Compte Test'
        LIMIT 1
    ];

    Test.startTest();
    Account result = AccountManager.getAccountById(existingAccount.Id);
    Test.stopTest();

    System.assertEquals(existingAccount.Id, result.Id);
    System.assertEquals('Compte Test', result.Name);
    System.assertEquals('0102030405', result.Phone);
}

// Test de modification d'un compte
@IsTest
static void testUpdateAccount() {
    Account existingAccount = [
        SELECT Id FROM Account
        WHERE Name = 'Compte Test'
        LIMIT 1
    ];

    Test.startTest();
    AccountManager.updateAccount(
        existingAccount.Id,
        'Compte Modifie',
        '0708091011'
    );
    Test.stopTest();

    Account updatedAccount = [
        SELECT Name, Phone
        FROM Account
        WHERE Id = :existingAccount.Id
    ];

    System.assertEquals('Compte Modifie', updatedAccount.Name);
    System.assertEquals('0708091011', updatedAccount.Phone);
}

// Test de suppression d'un compte
@IsTest
static void testDeleteAccount() {
    Account existingAccount = [
        SELECT Id FROM Account
        WHERE Name = 'Compte Test'
        LIMIT 1
    ];

    Test.startTest();
    AccountManager.deleteAccount(existingAccount.Id);
    Test.stopTest();

    List<Account> deletedAccounts = [
        SELECT Id
        FROM Account
        WHERE Id = :existingAccount.Id
    ];

    System.assertEquals(0, deletedAccounts.size());
}

// Test : création avec un nom vide
@IsTest
static void testCreateAccountWithBlankName() {
    try {
        AccountManager.createAccount('', '0601020304');
        System.assert(false, 'Une exception aurait dû être déclenchée.');
    } catch (AccountManagerException e) {
        System.assertEquals('Account name is required', e.getMessage());
    }
}

// Test : création avec un téléphone vide
@IsTest
static void testCreateAccountWithBlankPhone() {
    try {
        AccountManager.createAccount('Compte Test', '');
        System.assert(false, 'Une exception aurait dû être déclenchée.');
    } catch (AccountManagerException e) {
        System.assertEquals('Account phone is required', e.getMessage());
    }
}

// Test : modification avec un ID nul
@IsTest
static void testUpdateAccountWithNullId() {
    try {
        AccountManager.updateAccount(null, 'Compte Modifie', '0601020304');
        System.assert(false, 'Une exception aurait dû être déclenchée.');
    } catch (AccountManagerException e) {
        System.assertEquals('Account ID is required', e.getMessage());
    }
}

// Test : suppression avec un ID nul
@IsTest
static void testDeleteAccountWithNullId() {
    try {
        AccountManager.deleteAccount(null);
        System.assert(false, 'Une exception aurait dû être déclenchée.');
    } catch (AccountManagerException e) {
        System.assertEquals('Account ID is required', e.getMessage());
    }
}

// Test : récupération avec un ID nul
@IsTest
static void testGetAccountWithNullId() {
    try {
        AccountManager.getAccountById(null);
        System.assert(false, 'Une exception aurait dû être déclenchée.');
    } catch (AccountManagerException e) {
        System.assertEquals('Account ID is required', e.getMessage());
    }
}

// Test : récupération d'un compte inexistant
@IsTest
static void testGetAccountNotFound() {
    Account temporaryAccount = new Account(Name = 'Compte Temporaire');
    insert temporaryAccount;
    delete temporaryAccount;

    try {
        AccountManager.getAccountById(temporaryAccount.Id);
        System.assert(false, 'Une exception aurait dû être déclenchée.');
    } catch (AccountManagerException e) {
        System.assertEquals('Account not found', e.getMessage());
    }
}
 }