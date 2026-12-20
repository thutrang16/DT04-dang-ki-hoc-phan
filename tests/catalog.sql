SET NOCOUNT ON;
IF DB_NAME() <> N'DT04' OR CONVERT(int,SERVERPROPERTY('ProductMajorVersion')) <> 16
    THROW 51000,'Expected SQL Server 2022 / DT04',1;
DECLARE @sid int=SCHEMA_ID('dt04');
SELECT COUNT(*) AS business_tables FROM sys.tables WHERE schema_id=@sid;
SELECT t.name AS table_name,c.column_id,c.name AS column_name,ty.name AS type_name,
 CASE WHEN ty.name IN ('nvarchar','nchar') AND c.max_length>0 THEN c.max_length/2 ELSE c.max_length END AS max_length,
 c.precision,c.scale,c.is_nullable,c.is_identity,d.name AS default_name,d.definition
FROM sys.tables t JOIN sys.columns c ON c.object_id=t.object_id JOIN sys.types ty ON c.user_type_id=ty.user_type_id
LEFT JOIN sys.default_constraints d ON d.object_id=c.default_object_id
WHERE t.schema_id=@sid ORDER BY t.name,c.column_id;
SELECT t.name AS table_name,i.name,i.is_primary_key,i.is_unique_constraint,i.filter_definition,
 c.name AS column_name,k.key_ordinal,k.is_included_column,i.is_disabled
FROM sys.tables t JOIN sys.indexes i ON t.object_id=i.object_id
JOIN sys.index_columns k ON i.object_id=k.object_id AND i.index_id=k.index_id
JOIN sys.columns c ON k.object_id=c.object_id AND k.column_id=c.column_id
WHERE t.schema_id=@sid AND i.is_unique=1 ORDER BY t.name,i.name,k.index_column_id;
SELECT f.name,OBJECT_NAME(f.parent_object_id) AS child_table,COL_NAME(f.parent_object_id,k.parent_column_id) AS child_column,
 OBJECT_SCHEMA_NAME(f.referenced_object_id) AS target_schema,OBJECT_NAME(f.referenced_object_id) AS parent_table,
 COL_NAME(f.referenced_object_id,k.referenced_column_id) AS parent_column,
 f.delete_referential_action_desc,f.update_referential_action_desc,f.is_disabled,f.is_not_trusted
FROM sys.foreign_keys f JOIN sys.foreign_key_columns k ON f.object_id=k.constraint_object_id
WHERE f.schema_id=@sid ORDER BY f.name,k.constraint_column_id;
SELECT OBJECT_NAME(parent_object_id) AS table_name,name,definition,is_disabled,is_not_trusted
FROM sys.check_constraints WHERE schema_id=@sid;
SELECT t.name AS missing_pk FROM sys.tables t WHERE t.schema_id=@sid
 AND NOT EXISTS(SELECT 1 FROM sys.indexes i WHERE i.object_id=t.object_id AND i.is_primary_key=1);
IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id=@sid)<12
    THROW 51001,'Incomplete business schema: expected at least 12 tables',1;
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS, ALL_ERRORMSGS;
