import { LightningElement, wire } from 'lwc';
import getOpenJobs from '@salesforce/apex/JobController.getOpenJobs';

export default class JobListing extends LightningElement {
    jobs;

    @wire(getOpenJobs)
    wiredJobs({ data, error }) {
        if (data) {
            this.jobs = data;
        } else if (error) {
            console.error('Error fetching jobs:', error);
        }
    }

    handleApply(event) {
        const jobId = event.target.dataset.id;
        console.log('Selected Job ID:', jobId);
        this.dispatchEvent(new CustomEvent('apply', { detail: jobId }));
    }
}
