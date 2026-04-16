import { LightningElement, track } from 'lwc';

export default class CourseApp extends LightningElement {
    @track selectedCourse;
    @track showForm = false;

    handleEnroll(event) {
        this.selectedCourse = event.detail.courseId;
        this.showForm = true;
    }
}
