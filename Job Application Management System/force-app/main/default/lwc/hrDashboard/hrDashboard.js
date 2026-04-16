import { LightningElement, wire } from 'lwc';
import getApplications from '@salesforce/apex/HRController.getApplications';

export default class HrDashboard extends LightningElement {
    applications;
    columns = [
        { label: 'Candidate', fieldName: 'CandidateName', type: 'text' },
        { label: 'Job Title', fieldName: 'JobTitle', type: 'text' },
        { label: 'Status', fieldName: 'Status__c', type: 'text' },
        { label: 'Interview Date', fieldName: 'Interview_Date__c', type: 'date' }
    ];

    @wire(getApplications)
    wiredApps({ data, error }) {
        if (data) {
            // Flatten nested relationship fields for datatable display
            this.applications = data.map(app => ({
                ...app,
                CandidateName: app.Candidate__r ? app.Candidate__r.Name : '',
                JobTitle: app.Job__r ? app.Job__r.Title__c : ''
            }));
        } else if (error) {
            console.error('Error fetching applications:', error);
        }
    }
}
