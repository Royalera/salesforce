import { LightningElement, wire, track } from 'lwc';
import getAvailableCourses from '@salesforce/apex/EnrollmentController.getAvailableCourses';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class CourseList extends LightningElement {
    @track courses;
    @track error;

    columns = [
        { label: 'Course Name', fieldName: 'Name' },
        { label: 'Description', fieldName: 'Description__c' },
        { label: 'Price', fieldName: 'Price__c', type: 'currency' },
        { label: 'Duration (Days)', fieldName: 'Duration__c' },
        { label: 'Seats', fieldName: 'Available_Seats__c' },
        {
            type: 'button', 
            typeAttributes: {
                label: 'Enroll',
                name: 'enroll',
                variant: 'brand'
            }
        }
    ];

    @wire(getAvailableCourses)
    wiredCourses({ data, error }) {
        if (data) {
            this.courses = data;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.courses = undefined;
        }
    }

    handleEnroll(event) {
        const courseId = event.detail.row.Id;
        const enrollEvent = new CustomEvent('enrollclick', { detail: { courseId } });
        this.dispatchEvent(enrollEvent);
    }
}
