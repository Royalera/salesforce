public with sharing class HRController {
    @AuraEnabled(cacheable=true)
    public static List<Application__c> getApplications() {
        try {
            return [
                SELECT Id, Status__c, Interview_Date__c,
                       Candidate__r.Name,
                       Job__r.Title__c
                FROM Application__c
                ORDER BY CreatedDate DESC
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error loading applications: ' + e.getMessage());
        }
    }
}
