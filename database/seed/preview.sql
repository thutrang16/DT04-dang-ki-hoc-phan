-- Preview only. Fixed seed 404. No writes.
;WITH d(n) AS (SELECT n FROM (VALUES(0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) v(n)),
seq AS (SELECT 1+a.n+10*b.n+100*c.n+1000*d1.n+10000*e.n AS n
 FROM d a CROSS JOIN d b CROSS JOIN d c CROSS JOIN d d1 CROSS JOIN d e)
SELECT n, CONCAT(N'Sinh viên mô phỏng ',1+(n-1)%5000) AS display_name,
 1+(n-1)/25000 AS term_no,1+(n-1)/5000 AS course_no,
 CAST(((n*37+404)%101)/10.0 AS decimal(3,1)) AS component_score
FROM seq ORDER BY n;
