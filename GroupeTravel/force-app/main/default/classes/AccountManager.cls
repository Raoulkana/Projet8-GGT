public with sharing class AccountManager {

    // =========================
    // CREATE ACCOUNT
    // =========================
    public static void createAccount(String name, String phone) {

        // Vérification des paramètres
        validateAccount(name, phone);

        // Création du compte
        Account newAccount = new Account(
            Name = name,
            Phone = phone
        );

        Database.insert(newAccount, AccessLevel.USER_MODE);
    }

    // =========================
    // UPDATE ACCOUNT
    // =========================
    public static void updateAccount(
        Id accountId,
        String name,
        String phone
    ) {

        // Vérification des paramètres
        if (accountId == null) {
            throw new AccountManagerException(
                'Account ID is required'
            );
        }

        validateAccount(name, phone);

        // Récupération du compte
        Account account = getAccountById(accountId);

        // Mise à jour
        account.Name = name;
        account.Phone = phone;

        Database.update(account, AccessLevel.USER_MODE);
    }

    // =========================
    // DELETE ACCOUNT
    // =========================
    public static void deleteAccount(Id accountId) {

        if (accountId == null) {
            throw new AccountManagerException(
                'Account ID is required'
            );
        }

        Account account = getAccountById(accountId);

        Database.delete(account, AccessLevel.USER_MODE);
    }

    // =========================
    // GET ACCOUNT BY ID
    // =========================
    public static Account getAccountById(Id accountId) {

        if (accountId == null) {
            throw new AccountManagerException(
                'Account ID is required'
            );
        }

        List<Account> accounts = [
            SELECT Id, Name, Phone
            FROM Account
            WHERE Id = :accountId
            WITH USER_MODE
            LIMIT 1
        ];

        if (accounts.isEmpty()) {
            throw new AccountManagerException(
                'Account not found'
            );
        }

        return accounts[0];
    }

    // =========================
    // VALIDATION
    // =========================
    private static void validateAccount(
        String name,
        String phone
    ) {

        if (String.isBlank(name)) {
            throw new AccountManagerException(
                'Account name is required'
            );
        }

        if (String.isBlank(phone)) {
            throw new AccountManagerException(
                'Account phone is required'
            );
        }
    }
}