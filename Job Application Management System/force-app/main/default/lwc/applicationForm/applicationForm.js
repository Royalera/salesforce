import { LightningElement, api, track } from 'lwc';
import createApplication from '@salesforce/apex/ApplicationController.createApplication';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ApplicationForm extends LightningElement {
    @api jobId;
    @track name = '';
    @track email = '';
    @track phone = '';
    @track recordId;
    @track uploadedFiles = [];

    handleChange(event) {
        this[event.target.name] = event.target.value;
    }

    handleSubmit() {
        if (!this.name || !this.email || !this.phone) {
            this.showToast('Missing Information', 'Please fill in all fields before submitting.', 'warning');
            return;
        }

        if (!this.jobId) {
            this.showToast('Error', 'Job ID is missing. Please go back and select a job.', 'error');
            return;
        }

        createApplication({
            jobId: this.jobId,
            name: this.name,
            email: this.email,
            phone: this.phone
        })
            .then(result => {
                this.recordId = result;
                this.showToast('Success', 'Application submitted successfully!', 'success');
            })
            .catch(error => {
                console.error('Application submission failed:', error);
                this.showToast('Error', 'Application submission failed: ' + error.body.message, 'error');
            });
    }

    handleUploadFinished(event) {
        const files = event.detail.files.map(file => ({
            name: file.name,
            documentId: file.documentId,
            downloadUrl: `/sfc/servlet.shepherd/document/download/${file.documentId}`
        }));

        this.uploadedFiles = [...this.uploadedFiles, ...files];
        this.showToast('File Uploaded', `${files.length} file(s) uploaded successfully.`, 'success');
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}
