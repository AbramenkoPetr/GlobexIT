DECLARE @t1 DATETIME;
DECLARE @t2 DATETIME;
SET @t1 = GETDATE();

USE testdb;
DROP TABLE IF EXISTS #result;
CREATE TABLE #result (
    id			  BIGINT,
    name		  VARCHAR (50),
    sub_name      VARCHAR (30),
    sub_id		  BIGINT,
	sub_level	  INT,
	colls_count	  INT
);
DECLARE @division_id INT;
DECLARE @division_name VARCHAR(30);
SELECT @division_id =  subdivision_id FROM collaborators WHERE id = 710253;
PRINT 'division_id = '+ TRY_CONVERT(varchar,  @division_id)
SELECT @division_name =  name FROM subdivisions WHERE id = @division_id;
SELECT @division_name = REPLACE(@division_name, 'Главное ', '')
PRINT 'division_name = '+ @division_name;

INSERT INTO #result (id, name, sub_name, sub_id/*, sub_level*/) SELECT id, name, (SELECT name FROM subdivisions WHERE id = collaborators.subdivision_id),
subdivision_id FROM collaborators WHERE (SELECT name FROM subdivisions WHERE id = collaborators.subdivision_id) LIKE /*'%'+*/@division_name+'%'
AND age < 40 AND subdivision_id != 100055 AND subdivision_id != 100059;


UPDATE #result
	/*SELECT @sub_name = #result.sub_name;*/
    SET sub_level = ((datalength(sub_name) - datalength(replace(sub_name, '.', '')))) + 1,
	colls_count = (SELECT COUNT(*) FROM collaborators WHERE (SELECT name FROM subdivisions WHERE id = collaborators.subdivision_id) LIKE sub_name + '%' 
AND (SELECT name FROM subdivisions WHERE id = collaborators.subdivision_id) != sub_name	) +1;

SELECT * FROM #result;

SET @t2 = GETDATE();
PRINT 'Время выполнения запроса ' + TRY_CONVERT(varchar,  DATEDIFF(millisecond,@t1,@t2)) + ' ms';