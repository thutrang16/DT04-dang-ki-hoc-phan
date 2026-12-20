CREATE TABLE dt04.roles (
    role_id INT IDENTITY(1,1) NOT NULL,
    role_code VARCHAR(30) NOT NULL,
    role_name NVARCHAR(100) NOT NULL,
    description NVARCHAR(255) NULL,

    CONSTRAINT PK_roles
        PRIMARY KEY (role_id),

    CONSTRAINT UQ_roles_role_code
        UNIQUE (role_code)
);
GO

-- 2. Tao bang users
CREATE TABLE dt04.users (
    user_id INT IDENTITY(1,1) NOT NULL,
    role_id INT NOT NULL,
    username VARCHAR(50) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    email VARCHAR(254) NOT NULL,
    phone VARCHAR(15) NULL,
    address NVARCHAR(255) NULL,
    is_active BIT NOT NULL DEFAULT 1,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_users
        PRIMARY KEY (user_id),

    CONSTRAINT UQ_users_username
        UNIQUE (username),

    CONSTRAINT UQ_users_email
        UNIQUE (email),

    CONSTRAINT FK_users_roles
        FOREIGN KEY (role_id)
        REFERENCES dt04.roles(role_id)
        ON DELETE NO ACTION
);
GO

-- 3. Tao bang faculties
CREATE TABLE dt04.faculties (
    faculty_id INT IDENTITY(1,1) NOT NULL,
    faculty_code VARCHAR(20) NOT NULL,
    faculty_name NVARCHAR(150) NOT NULL,
    is_active BIT NOT NULL DEFAULT 1,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_faculties
        PRIMARY KEY (faculty_id),

    CONSTRAINT UQ_faculties_faculty_code
        UNIQUE (faculty_code)
);
GO

-- 4. Tao bang majors
CREATE TABLE dt04.majors (
    major_id INT IDENTITY(1,1) NOT NULL,
    faculty_id INT NOT NULL,
    major_code VARCHAR(20) NOT NULL,
    major_name NVARCHAR(150) NOT NULL,
    is_active BIT NOT NULL DEFAULT 1,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_majors
        PRIMARY KEY (major_id),

    CONSTRAINT UQ_majors_major_code
        UNIQUE (major_code),

    CONSTRAINT FK_majors_faculties
        FOREIGN KEY (faculty_id)
        REFERENCES dt04.faculties(faculty_id)
        ON DELETE NO ACTION
);
GO

-- 5. Tao bang students
CREATE TABLE dt04.students (
    student_id INT IDENTITY(1,1) NOT NULL,
    user_id INT NOT NULL,
    major_id INT NOT NULL,
    student_code VARCHAR(20) NOT NULL,
    full_name NVARCHAR(150) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender NVARCHAR(10) NULL,
    enrollment_year INT NOT NULL,
    is_final_year BIT NOT NULL DEFAULT 0,
    is_active BIT NOT NULL DEFAULT 1,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_students
        PRIMARY KEY (student_id),

    CONSTRAINT UQ_students_user_id
        UNIQUE (user_id),

    CONSTRAINT UQ_students_student_code
        UNIQUE (student_code),

    CONSTRAINT FK_students_users
        FOREIGN KEY (user_id)
        REFERENCES dt04.users(user_id)
        ON DELETE NO ACTION,

    CONSTRAINT FK_students_majors
        FOREIGN KEY (major_id)
        REFERENCES dt04.majors(major_id)
        ON DELETE NO ACTION
);
GO
-- 6. Tao bang lecturers
CREATE TABLE dt04.lecturers (
    lecturer_id INT IDENTITY(1,1) NOT NULL,
    user_id INT NOT NULL,
    faculty_id INT NOT NULL,
    lecturer_code VARCHAR(20) NOT NULL,
    full_name NVARCHAR(150) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender NVARCHAR(10) NULL,
    is_active BIT NOT NULL DEFAULT 1,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_lecturers
        PRIMARY KEY (lecturer_id),

    CONSTRAINT UQ_lecturers_user_id
        UNIQUE (user_id),

    CONSTRAINT UQ_lecturers_lecturer_code
        UNIQUE (lecturer_code),

    CONSTRAINT FK_lecturers_users
        FOREIGN KEY (user_id)
        REFERENCES dt04.users(user_id)
        ON DELETE NO ACTION,

    CONSTRAINT FK_lecturers_faculties
        FOREIGN KEY (faculty_id)
        REFERENCES dt04.faculties(faculty_id)
        ON DELETE NO ACTION
);
GO

-- 7. Tao bang courses
CREATE TABLE dt04.courses (
    course_id INT IDENTITY(1,1) NOT NULL,
    faculty_id INT NOT NULL,
    course_code VARCHAR(20) NOT NULL,
    course_name NVARCHAR(150) NOT NULL,
    credits INT NOT NULL,
    theory_periods INT NOT NULL DEFAULT 0,
    practice_periods INT NOT NULL DEFAULT 0,
    description NVARCHAR(500) NULL,
    is_active BIT NOT NULL DEFAULT 1,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_courses
        PRIMARY KEY (course_id),

    CONSTRAINT UQ_courses_course_code
        UNIQUE (course_code),

    CONSTRAINT FK_courses_faculties
        FOREIGN KEY (faculty_id)
        REFERENCES dt04.faculties(faculty_id)
        ON DELETE NO ACTION,

    CONSTRAINT CK_courses_credits
        CHECK (credits > 0),

    CONSTRAINT CK_courses_theory_periods
        CHECK (theory_periods >= 0),

    CONSTRAINT CK_courses_practice_periods
        CHECK (practice_periods >= 0)
);
GO
-- 8. Tao bang prerequisites
CREATE TABLE dt04.prerequisites (
    course_id INT NOT NULL,
    prerequisite_course_id INT NOT NULL,
    is_active BIT NOT NULL DEFAULT 1,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_prerequisites
        PRIMARY KEY (course_id, prerequisite_course_id),

    CONSTRAINT FK_prerequisites_courses
        FOREIGN KEY (course_id)
        REFERENCES dt04.courses(course_id)
        ON DELETE NO ACTION,

    CONSTRAINT FK_prerequisites_required_courses
        FOREIGN KEY (prerequisite_course_id)
        REFERENCES dt04.courses(course_id)
        ON DELETE NO ACTION,

    CONSTRAINT CK_prerequisites_no_self
        CHECK (course_id <> prerequisite_course_id)
);
GO
--kiem tra cac bang da tao
SELECT name AS table_name
FROM sys.tables
ORDER BY name;

-- 9. Tao bang curricula
CREATE TABLE dt04.curricula (
    curriculum_id INT IDENTITY(1,1) NOT NULL,
    major_id INT NOT NULL,
    curriculum_code VARCHAR(20) NOT NULL,
    curriculum_name NVARCHAR(150) NOT NULL,
    enrollment_year INT NOT NULL,
    total_credits INT NOT NULL,
    is_active BIT NOT NULL DEFAULT 1,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_curricula
        PRIMARY KEY (curriculum_id),

    CONSTRAINT UQ_curricula_curriculum_code
        UNIQUE (curriculum_code),

    CONSTRAINT FK_curricula_majors
        FOREIGN KEY (major_id)
        REFERENCES dt04.majors(major_id)
        ON DELETE NO ACTION,

    CONSTRAINT CK_curricula_total_credits
        CHECK (total_credits > 0)
);
GO

-- 10. Tao bang curriculum_courses
CREATE TABLE dt04.curriculum_courses (
    curriculum_id INT NOT NULL,
    course_id INT NOT NULL,
    semester_no INT NOT NULL,
    is_required BIT NOT NULL DEFAULT 1,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_curriculum_courses
        PRIMARY KEY (curriculum_id, course_id),

    CONSTRAINT FK_curriculum_courses_curricula
        FOREIGN KEY (curriculum_id)
        REFERENCES dt04.curricula(curriculum_id)
        ON DELETE NO ACTION,

    CONSTRAINT FK_curriculum_courses_courses
        FOREIGN KEY (course_id)
        REFERENCES dt04.courses(course_id)
        ON DELETE NO ACTION,

    CONSTRAINT CK_curriculum_courses_semester_no
        CHECK (semester_no > 0)
);
GO

-- 11. Tao bang semesters
CREATE TABLE dt04.semesters (
    semester_id INT IDENTITY(1,1) NOT NULL,
    semester_code VARCHAR(20) NOT NULL,
    semester_name NVARCHAR(100) NOT NULL,
    academic_year VARCHAR(9) NOT NULL,
    semester_type VARCHAR(10) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    reg_start_time DATETIME2 NOT NULL,
    reg_end_time DATETIME2 NOT NULL,
    status VARCHAR(10) NOT NULL DEFAULT 'CLOSED',
    is_active BIT NOT NULL DEFAULT 1,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_semesters
        PRIMARY KEY (semester_id),

    CONSTRAINT UQ_semesters_semester_code
        UNIQUE (semester_code),

    CONSTRAINT CK_semesters_semester_type
        CHECK (semester_type IN ('MAIN', 'SUMMER')),

    CONSTRAINT CK_semesters_dates
        CHECK (start_date < end_date),

    CONSTRAINT CK_semesters_registration_time
        CHECK (reg_start_time < reg_end_time),

    CONSTRAINT CK_semesters_status
        CHECK (status IN ('OPEN', 'CLOSED'))
);
GO

-- 12. Tao bang rooms
CREATE TABLE dt04.rooms (
    room_id INT IDENTITY(1,1) NOT NULL,
    room_code VARCHAR(20) NOT NULL,
    room_name NVARCHAR(100) NOT NULL,
    building NVARCHAR(100) NOT NULL,
    capacity INT NOT NULL,
    is_active BIT NOT NULL DEFAULT 1,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_rooms
        PRIMARY KEY (room_id),

    CONSTRAINT UQ_rooms_room_code
        UNIQUE (room_code),

    CONSTRAINT CK_rooms_capacity
        CHECK (capacity > 0)
);
GO

-- 13. Tao bang course_sections
CREATE TABLE dt04.course_sections (
    section_id INT IDENTITY(1,1) NOT NULL,
    course_id INT NOT NULL,
    semester_id INT NOT NULL,
    lecturer_id INT NOT NULL,
    section_code VARCHAR(20) NOT NULL,
    max_students INT NOT NULL,
    current_students INT NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'OPEN',
    is_active BIT NOT NULL DEFAULT 1,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_course_sections
        PRIMARY KEY (section_id),

    CONSTRAINT UQ_course_sections_section_code
        UNIQUE (section_code),

    CONSTRAINT FK_course_sections_courses
        FOREIGN KEY (course_id)
        REFERENCES dt04.courses(course_id)
        ON DELETE NO ACTION,

    CONSTRAINT FK_course_sections_semesters
        FOREIGN KEY (semester_id)
        REFERENCES dt04.semesters(semester_id)
        ON DELETE NO ACTION,

    CONSTRAINT FK_course_sections_lecturers
        FOREIGN KEY (lecturer_id)
        REFERENCES dt04.lecturers(lecturer_id)
        ON DELETE NO ACTION,

    CONSTRAINT CK_course_sections_max_students
        CHECK (max_students BETWEEN 30 AND 120),

    CONSTRAINT CK_course_sections_current_students
        CHECK (current_students BETWEEN 0 AND max_students),

    CONSTRAINT CK_course_sections_status
        CHECK (status IN ('OPEN', 'CLOSED', 'CANCELLED'))
);
GO

-- 14. Tao bang schedules
CREATE TABLE dt04.schedules (
    schedule_id INT IDENTITY(1,1) NOT NULL,
    section_id INT NOT NULL,
    room_id INT NOT NULL,
    day_of_week INT NOT NULL,
    start_period INT NOT NULL,
    end_period INT NOT NULL,
    is_active BIT NOT NULL DEFAULT 1,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_schedules
        PRIMARY KEY (schedule_id),

    CONSTRAINT FK_schedules_course_sections
        FOREIGN KEY (section_id)
        REFERENCES dt04.course_sections(section_id)
        ON DELETE NO ACTION,

    CONSTRAINT FK_schedules_rooms
        FOREIGN KEY (room_id)
        REFERENCES dt04.rooms(room_id)
        ON DELETE NO ACTION,

    CONSTRAINT CK_schedules_day_of_week
        CHECK (day_of_week BETWEEN 2 AND 7),

    CONSTRAINT CK_schedules_start_period
        CHECK (start_period BETWEEN 1 AND 12),

    CONSTRAINT CK_schedules_end_period
        CHECK (end_period BETWEEN start_period AND 15)
);
GO

-- 15. Tao bang enrollments
CREATE TABLE dt04.enrollments (
    enrollment_id INT IDENTITY(1,1) NOT NULL,
    student_id INT NOT NULL,
    section_id INT NOT NULL,
    enrollment_type VARCHAR(20) NOT NULL DEFAULT 'NEW',
    status VARCHAR(20) NOT NULL DEFAULT 'REGISTERED',
    registered_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    cancelled_at DATETIME2 NULL,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_enrollments
        PRIMARY KEY (enrollment_id),

    CONSTRAINT FK_enrollments_students
        FOREIGN KEY (student_id)
        REFERENCES dt04.students(student_id)
        ON DELETE NO ACTION,

    CONSTRAINT FK_enrollments_course_sections
        FOREIGN KEY (section_id)
        REFERENCES dt04.course_sections(section_id)
        ON DELETE NO ACTION,

    CONSTRAINT CK_enrollments_type
        CHECK (enrollment_type IN ('NEW', 'REPEAT', 'IMPROVE')),

    CONSTRAINT CK_enrollments_status
        CHECK (status IN ('REGISTERED', 'CANCELLED')),

    CONSTRAINT CK_enrollments_cancelled_at
        CHECK (
            (status = 'REGISTERED' AND cancelled_at IS NULL)
            OR
            (status = 'CANCELLED' AND cancelled_at IS NOT NULL
             AND cancelled_at >= registered_at)
        )
);
GO

-- Ngan sinh vien dang ky trung lop hoc phan
CREATE UNIQUE INDEX UX_enrollments_active
ON dt04.enrollments (student_id, section_id)
WHERE status = 'REGISTERED';
GO

-- 16. Tao bang grades
CREATE TABLE dt04.grades (
    grade_id INT IDENTITY(1,1) NOT NULL,
    enrollment_id INT NOT NULL,
    attendance_score DECIMAL(3,1) NULL,
    midterm_score DECIMAL(3,1) NULL,
    exam_score DECIMAL(3,1) NULL,
    final_score DECIMAL(3,1) NULL,
    letter_grade VARCHAR(2) NULL,
    grade_point DECIMAL(3,2) NULL,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_grades
        PRIMARY KEY (grade_id),

    CONSTRAINT UQ_grades_enrollment_id
        UNIQUE (enrollment_id),

    CONSTRAINT FK_grades_enrollments
        FOREIGN KEY (enrollment_id)
        REFERENCES dt04.enrollments(enrollment_id)
        ON DELETE NO ACTION,

    CONSTRAINT CK_grades_attendance_score
        CHECK (attendance_score BETWEEN 0 AND 10),

    CONSTRAINT CK_grades_midterm_score
        CHECK (midterm_score BETWEEN 0 AND 10),

    CONSTRAINT CK_grades_exam_score
        CHECK (exam_score BETWEEN 0 AND 10),

    CONSTRAINT CK_grades_final_score
        CHECK (final_score BETWEEN 0 AND 10),

    CONSTRAINT CK_grades_grade_point
        CHECK (grade_point BETWEEN 0 AND 4)
);
GO

-- 17. Tao bang audit_logs
CREATE TABLE dt04.audit_logs (
    audit_id BIGINT IDENTITY(1,1) NOT NULL,
    user_id INT NOT NULL,
    action VARCHAR(50) NOT NULL,
    table_name VARCHAR(100) NOT NULL,
    record_id VARCHAR(100) NOT NULL,
    old_data NVARCHAR(MAX) NULL,
    new_data NVARCHAR(MAX) NULL,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_audit_logs
        PRIMARY KEY (audit_id),

    CONSTRAINT FK_audit_logs_users
        FOREIGN KEY (user_id)
        REFERENCES dt04.users(user_id)
        ON DELETE NO ACTION,

    CONSTRAINT CK_audit_logs_old_data
        CHECK (old_data IS NULL OR ISJSON(old_data) = 1),

    CONSTRAINT CK_audit_logs_new_data
        CHECK (new_data IS NULL OR ISJSON(new_data) = 1)
);
GO