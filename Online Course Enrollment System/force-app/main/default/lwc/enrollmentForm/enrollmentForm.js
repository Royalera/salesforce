import { LightningElement, api, track } from 'lwc';
import enrollStudent from '@salesforce/apex/EnrollmentController.enrollStudent';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class EnrollmentForm extends LightningElement {
    @api courseId;

    @track studentName = '';
    @track email = '';
    @track phone = '';
    @track age;      // added
    @track city = ''; // added

    handleNameChange(event) { this.studentName = event.target.value; }
    handleEmailChange(event) { this.email = event.target.value; }
    handlePhoneChange(event) { this.phone = event.target.value; }
    handleAgeChange(event) { this.age = parseInt(event.target.value, 10); } // added
    handleCityChange(event) { this.city = event.target.value; } // added

    handleSubmit() {
        enrollStudent({ 
            courseId: this.courseId, 
            studentName: this.studentName, 
            email: this.email, 
            phone: this.phone,
            age: this.age,           // added
            city: this.city          // added
        })
        .then(result => {
            this.dispatchEvent(new ShowToastEvent({
                title: 'Success',
                message: result,
                variant: 'success'
            }));
        })
        .catch(error => {
            this.dispatchEvent(new ShowToastEvent({
                title: 'Error',
                message: error.body ? error.body.message : error.message,
                variant: 'error'
            }));
        });
    }
}
