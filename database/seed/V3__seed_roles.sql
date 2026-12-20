INSERT INTO dt04.roles(role_code,role_name)
SELECT v.code,v.title FROM (VALUES ('ADMIN',N'Quản trị viên'),('STUDENT',N'Sinh viên'),('LECTURER',N'Giảng viên')) v(code,title)
WHERE NOT EXISTS (SELECT 1 FROM dt04.roles r WHERE r.role_code=v.code);
