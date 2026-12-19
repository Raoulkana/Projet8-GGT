public with sharing class GlobalSearchManager {

    /**
     * Recherche globale dans les objets Account et Trip__c (SOSL en USER_MODE).
     *
     * @param keyword Mot-clé recherché
     * @return Liste des enregistrements trouvés
     */
    @AuraEnabled(cacheable=true)
    public static List<List<SObject>> searchRecords(String keyword) {

        // 1. Vérification du mot-clé
        if (String.isBlank(keyword)) {
            throw new AuraHandledException(
                'Le mot-clé de recherche est obligatoire.'
            );
        }

        // 2. Nettoyage du mot-clé
        String cleanedKeyword = keyword.trim();

        // 3. Vérification de la longueur
        if (cleanedKeyword.length() < 2) {
            throw new AuraHandledException(
                'Le mot-clé doit contenir au moins 2 caractères.'
            );
        }

        if (cleanedKeyword.length() > 100) {
            throw new AuraHandledException(
                'Le mot-clé ne doit pas dépasser 100 caractères.'
            );
        }

        // 4. Préparation du terme de recherche (caractères spéciaux SOSL échappés)
        String searchTerm = '*' + escapeSosl(cleanedKeyword) + '*';

        // 5. Recherche SOSL dynamique exécutée en USER_MODE
        //    (droits CRUD et FLS de l'utilisateur respectés)
        String searchQuery =
            'FIND \'' + searchTerm + '\' IN ALL FIELDS RETURNING ' +
            'Account(Id, Name, Phone ORDER BY Name LIMIT 50), ' +
            'Trip__c(Id, Name, Destination__c, Status__c, StartDate__c, ' +
            'EndDate__c ORDER BY Name LIMIT 50)';

        try {

            return Search.query(searchQuery, AccessLevel.USER_MODE);

        } catch (Exception e) {

            throw new AuraHandledException(
                'Une erreur est survenue pendant la recherche : '
                + e.getMessage()
            );
        }
    }

    // Échappe les caractères réservés SOSL pour éviter toute injection
    @TestVisible
    private static String escapeSosl(String value) {

        String result = '';

        for (Integer i = 0; i < value.length(); i++) {

            String c = value.substring(i, i + 1);

            if ('\\?&|!{}[]()^~*:"\'+-'.contains(c)) {
                result += '\\' + c;
            } else {
                result += c;
            }
        }

        return result;
    }
}
