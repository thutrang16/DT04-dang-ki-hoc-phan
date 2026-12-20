-- Lớp nào đang mở và còn bao nhiêu chỗ theo từng học kỳ?
SELECT s.semester_code, c.course_code, cs.section_code,
       cs.max_students - cs.current_students AS available_seats
FROM dt04.course_sections cs
JOIN dt04.courses c ON c.course_id=cs.course_id
JOIN dt04.semesters s ON s.semester_id=cs.semester_id
WHERE cs.status='OPEN' AND cs.is_active=1 AND s.is_active=1 AND c.is_active=1
ORDER BY s.semester_code, c.course_code, cs.section_code;
