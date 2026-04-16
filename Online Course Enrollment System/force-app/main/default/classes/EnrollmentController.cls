public with sharing class EnrollmentController {

    // 1️⃣ Fetch all available courses
    @AuraEnabled(cacheable=true)
    public static List<Course__c> getAvailableCourses() {
        return [
            SELECT Id, Name, Description__c, Price__c, Duration__c, Available_Seats__c
            FROM Course__c
            WHERE Available_Seats__c > 0
            ORDER BY Name
        ];
    }

    // 2️⃣ Enroll a student in a course
    @AuraEnabled
    public static String enrollStudent(
        Id courseId, 
        String studentName, 
        String email, 
        String phone,
        Integer age, 
        String city
    ) {
        // 2a️⃣ Validate inputs
        if(courseId == null) return '⚠️ Course ID is required.';
        if(String.isBlank(studentName)) return '⚠️ Student Name is required.';
        if(String.isBlank(email)) return '⚠️ Email is required.';
        if(String.isBlank(phone)) return '⚠️ Phone is required.';
        if(age == null) return '⚠️ Age is required.';
        if(String.isBlank(city)) return '⚠️ City is required.';

        try {
            // 2b️⃣ Check if the course exists and seats are available
            List<Course__c> courseList = [
                SELECT Id, Name, Available_Seats__c
                FROM Course__c
                WHERE Id = :courseId
                LIMIT 1
            ];

            if(courseList.isEmpty()) return '⚠️ Course not found. Please check the course ID.';

            Course__c courseToUpdate = courseList[0];

            if(courseToUpdate.Available_Seats__c <= 0) return '⚠️ No available seats for this course.';

            // 2c️⃣ Check if student already exists (by email) to avoid duplicates
            List<Student__c> existingStudents = [
                SELECT Id 
                FROM Student__c 
                WHERE Email__c = :email 
                LIMIT 1
            ];

            Student__c student;
            if(!existingStudents.isEmpty()) {
                student = existingStudents[0];
            } else {
                // 2d️⃣ Create a new Student record
                student = new Student__c(
                    Name = studentName,
                    Email__c = email,
                    Phone__c = phone,
                    Age__c = age,
                    City__c = city
                );
                insert student;
            }

            // 2e️⃣ Check if the student is already enrolled in the course
            List<Enrollment__c> existingEnrollment = [
                SELECT Id 
                FROM Enrollment__c 
                WHERE Course__c = :courseId 
                  AND Student__c = :student.Id
                LIMIT 1
            ];

            if(!existingEnrollment.isEmpty()) return '⚠️ Student is already enrolled in this course.';

            // 2f️⃣ Create Enrollment record
            Enrollment__c enrollment = new Enrollment__c(
                Course__c = courseId,
                Student__c = student.Id,
                Payment_Status__c = 'Pending',
                Enrollment_Date__c = System.today()
            );
            insert enrollment;

            // 2g️⃣ Decrease available seats by 1
            courseToUpdate.Available_Seats__c -= 1;
            update courseToUpdate;

            return '✅ Enrollment created successfully for ' + studentName + '!';

        } catch(DmlException e) {
            return '⚠️ Salesforce DML error: ' + e.getMessage();
        } catch(Exception e) {
            return '⚠️ Unexpected error: ' + e.getMessage();
        }
    }
}
