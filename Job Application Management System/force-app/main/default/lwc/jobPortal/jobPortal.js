import { LightningElement, track } from 'lwc';

export default class JobPortal extends LightningElement {
    @track showForm = false;
    @track selectedJobId;

    handleApply(event) {
        this.selectedJobId = event.detail;
        this.showForm = true;
        console.log('Selected Job ID:', this.selectedJobId);
    }

    handleBack() {
        this.showForm = false;
        this.selectedJobId = null;
    }
}
