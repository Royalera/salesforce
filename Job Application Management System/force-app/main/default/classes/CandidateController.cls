public with sharing class CandidateController {
    @AuraEnabled(cacheable=true)
    public static List<Candidate__c> getAllCandidates() {
        try {
            return [
                SELECT Id, Name, Email__c, Phone__c
                FROM Candidate__c
                ORDER BY CreatedDate DESC
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching candidates: ' + e.getMessage());
        }
    }
}
