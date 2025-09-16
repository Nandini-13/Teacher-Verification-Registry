module MyModule::TeacherVerification {

    use aptos_framework::signer;

    /// Struct representing a teacher's verified experience record.
    struct TeacherRecord has store, key {
        years_of_experience: u64,     // Total years of teaching experience
        subject_specialization: u64,  // Subject code (e.g., 1=Math, 2=Science, 3=English)
        verification_timestamp: u64,  // When the record was created/verified
        is_verified: bool,            // Verification status
    }

    /// Error codes
    const E_TEACHER_ALREADY_REGISTERED: u64 = 1;
    const E_TEACHER_NOT_FOUND: u64 = 2;
    const E_INVALID_EXPERIENCE: u64 = 3;

    /// Function to register a new teacher with their experience details.
    /// Only the teacher themselves can register their own record.
    public fun register_teacher(
        teacher: &signer, 
        years_of_experience: u64, 
        subject_specialization: u64
    ) {
        let teacher_addr = signer::address_of(teacher);
        
        // Ensure teacher is not already registered
        assert!(!exists<TeacherRecord>(teacher_addr), E_TEACHER_ALREADY_REGISTERED);
        
        // Validate experience (must be reasonable, e.g., less than 50 years)
        assert!(years_of_experience > 0 && years_of_experience <= 50, E_INVALID_EXPERIENCE);

        let teacher_record = TeacherRecord {
            years_of_experience,
            subject_specialization,
            verification_timestamp: 0, // In real implementation, use timestamp::now_seconds()
            is_verified: true,
        };
        
        move_to(teacher, teacher_record);
    }

    /// Function to verify and retrieve a teacher's experience record.
    /// Returns the teacher's experience details if they are registered.
    public fun get_teacher_experience(teacher_address: address): (u64, u64, bool) acquires TeacherRecord {
        // Ensure teacher record exists
        assert!(exists<TeacherRecord>(teacher_address), E_TEACHER_NOT_FOUND);
        
        let teacher_record = borrow_global<TeacherRecord>(teacher_address);
        
        (
            teacher_record.years_of_experience,
            teacher_record.subject_specialization,
            teacher_record.is_verified
        )
    }
}