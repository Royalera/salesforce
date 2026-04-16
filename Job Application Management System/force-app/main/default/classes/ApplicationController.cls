public with sharing class ApplicationController {
    @AuraEnabled
    public static Id createApplication(Id jobId, String name, String email, String phone) {
        try {
            if (jobId == null) {
                throw new AuraHandledException('Job ID is missing.');
            }

            Candidate__c candidate = new Candidate__c(
                Name = name,
                Email__c = email,
                Phone__c = phone
            );
            insert candidate;

            Application__c application = new Application__c(
                Job__c = jobId,
                Candidate__c = candidate.Id,
                Status__c = 'Applied'
            );

            // Optional Interview Date auto-fill
            try {
                Schema.SObjectField field = Application__c.SObjectType.getDescribe().fields.getMap().get('Interview_Date__c');
                if (field != null) {
                    Schema.DisplayType type = field.getDescribe().getType();
                    if (type == Schema.DisplayType.Date) {
                        application.put('Interview_Date__c', Date.today());
                    } else if (type == Schema.DisplayType.DateTime) {
                        application.put('Interview_Date__c', System.now());
                    }
                }
            } catch (Exception e1) {
                System.debug('Interview date not set: ' + e1.getMessage());
            }

            insert application;
            return application.Id;

        } catch (Exception e) {
            System.debug('❌ Error: ' + e.getMessage());
            throw new AuraHandledException('Error while submitting application: ' + e.getMessage());
        }
    }
}
