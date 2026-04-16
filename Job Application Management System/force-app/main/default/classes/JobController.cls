public with sharing class JobController {
    @AuraEnabled(cacheable=true)
    public static List<Job__c> getOpenJobs() {
        try {
            return [
                SELECT Id, Title__c, Department__c, Location__c
                FROM Job__c
                WHERE Status__c = 'Open'
                ORDER BY CreatedDate DESC
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching jobs: ' + e.getMessage());
        }
    }
}
