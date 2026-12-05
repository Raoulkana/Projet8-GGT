public with sharing class GlobalSearchManager {

    /**
     * Recherche globale dans les objets Account et Trip__c.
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

        // 4. Préparation du terme de recherche
        String searchTerm = '*' + cleanedKeyword + '*';

        // 5. Recherche SOSL
        try {

            List<List<SObject>> searchResults = [
                FIND :searchTerm IN ALL FIELDS
                RETURNING
                    Account(
                        Id,
                        Name,
                        Phone
                        ORDER BY Name
                        LIMIT 50
                    ),
                    Trip__c(
                        Id,
                        Name
                        ORDER BY Name
                        LIMIT 50
                    )
            ];

            return searchResults;

        } catch (Exception e) {

            throw new AuraHandledException(
                'Une erreur est survenue pendant la recherche : '
                + e.getMessage()
            );
        }
    }
}