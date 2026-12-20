-- SQL Server 2022, read only. Run after the reviewed schema has been deployed.
SET NOCOUNT ON;
IF DB_NAME() <> N'DT04' THROW 51010, 'Expected DT04', 1;
IF CONVERT(int,SERVERPROPERTY('ProductMajorVersion')) <> 16 THROW 51011, 'Expected SQL Server 2022', 1;

-- 1. BR04: duplicate effective registrations, including different sections.
SELECT e.student_id,s.course_id,s.semester_id,COUNT_BIG(*) AS active_count
FROM dt04.enrollments AS e JOIN dt04.course_sections AS s ON s.section_id=e.section_id
WHERE e.status='REGISTERED'
GROUP BY e.student_id,s.course_id,s.semester_id HAVING COUNT_BIG(*)>1;

-- 2. BR02/10: retain empty sections in reconciliation.
WITH counts AS (
 SELECT section_id,COUNT_BIG(*) AS registered FROM dt04.enrollments
 WHERE status='REGISTERED' GROUP BY section_id
)
SELECT s.section_id,s.current_students,s.max_students,COALESCE(c.registered,0) AS actual
FROM dt04.course_sections AS s LEFT JOIN counts AS c ON c.section_id=s.section_id
WHERE s.current_students IS NULL OR s.max_students IS NULL OR s.max_students NOT BETWEEN 30 AND 120
 OR s.current_students NOT BETWEEN 0 AND s.max_students OR s.current_students<>COALESCE(c.registered,0);

-- 3. UC08/13: cancellation consistency.
SELECT e.enrollment_id,e.status,e.cancelled_at,g.grade_id
FROM dt04.enrollments AS e LEFT JOIN dt04.grades AS g ON e.enrollment_id=g.enrollment_id
WHERE (e.status='CANCELLED' AND (g.grade_id IS NOT NULL OR e.cancelled_at IS NULL OR e.cancelled_at<e.registered_at))
 OR (e.status='REGISTERED' AND e.cancelled_at IS NOT NULL) OR e.registered_at IS NULL
 OR e.status IS NULL OR e.status NOT IN ('REGISTERED','CANCELLED');

-- 4. BR11: NULL pending grades are distinct from zero.
SELECT grade_id FROM dt04.grades
WHERE attendance_score NOT BETWEEN 0 AND 10 OR midterm_score NOT BETWEEN 0 AND 10
 OR exam_score NOT BETWEEN 0 AND 10 OR final_score NOT BETWEEN 0 AND 10
 OR grade_point NOT BETWEEN 0 AND 4;

-- 5. UC03: diagnostic only. Include historical curricula.
SELECT s.student_id,s.major_id,s.enrollment_year,COUNT(c.curriculum_id) AS candidate_count
FROM dt04.students AS s LEFT JOIN dt04.curricula AS c
 ON s.major_id=c.major_id AND s.enrollment_year=c.enrollment_year
GROUP BY s.student_id,s.major_id,s.enrollment_year HAVING COUNT(c.curriculum_id)<>1;

-- 6. BR07/12/13: invalid intervals or capacity.
SELECT a.schedule_id FROM dt04.schedules AS a
JOIN dt04.course_sections AS s ON s.section_id=a.section_id
JOIN dt04.rooms AS r ON r.room_id=a.room_id
WHERE a.is_active=1 AND (a.day_of_week NOT BETWEEN 2 AND 7 OR a.start_period NOT BETWEEN 1 AND 12
 OR a.end_period NOT BETWEEN a.start_period AND 15 OR s.max_students>r.capacity);

-- 7. BR07: overlapping active room or lecturer assignments.
WITH slots AS (
 SELECT a.schedule_id,a.room_id,a.day_of_week,a.start_period,a.end_period,s.semester_id,s.lecturer_id
 FROM dt04.schedules AS a JOIN dt04.course_sections AS s ON a.section_id=s.section_id
 WHERE a.is_active=1 AND s.is_active=1
)
SELECT a.schedule_id,b.schedule_id AS conflicting_schedule FROM slots AS a JOIN slots AS b
 ON a.schedule_id<b.schedule_id AND a.semester_id=b.semester_id AND a.day_of_week=b.day_of_week
 AND a.start_period<=b.end_period AND b.start_period<=a.end_period
 AND (a.room_id=b.room_id OR a.lecturer_id=b.lecturer_id);
