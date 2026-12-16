USE ITI_Exam_DB;
GO

SET NOCOUNT ON;
BEGIN TRY
    BEGIN TRAN;
    IF (SELECT COUNT(DISTINCT Topic_Name) FROM Topic WHERE Topic_Name IN (N'Joins', N'Constraints', N'Data Types', N'Functions')) < 4
        THROW 50590, 'Run ITI_Exam_Seed.sql first: the topics were not found.', 1;
    IF EXISTS (SELECT 1 FROM Question WHERE Question_Text = N'Which join returns all rows from both tables, matching them where possible and filling the rest with NULLs?')
        THROW 50591, 'This seed was already loaded.', 1;

    DECLARE @FirstNewQ INT = ISNULL((SELECT MAX(Question_ID) FROM Question), 0);
    DECLARE @Q  TABLE (Question_Text NVARCHAR(1000), Grade INT, Type_Name NVARCHAR(50), Course_Name NVARCHAR(100), Topic_Name NVARCHAR(150));
    DECLARE @Ch TABLE (Question_Text NVARCHAR(1000), Choice_Text NVARCHAR(500));
    DECLARE @MA TABLE (Question_Text NVARCHAR(1000), Correct_Choice NVARCHAR(500));

    /* ============================================================
       1. Question
       ============================================================ */
    INSERT INTO @Q (Question_Text, Grade, Type_Name, Course_Name, Topic_Name)
    VALUES
            -- SQL Server / Joins
            (N'Which join returns all rows from both tables, matching them where possible and filling the rest with NULLs?',             2, N'MCQ',        N'SQL Server', N'Joins'),
            (N'A CROSS JOIN between a table of 4 rows and a table of 5 rows returns how many rows?',                                     2, N'MCQ',        N'SQL Server', N'Joins'),
            (N'Which keyword specifies the matching condition between two tables in an ANSI-style join?',                                2, N'MCQ',        N'SQL Server', N'Joins'),
            (N'Which join returns all rows from the right table and only the matching rows from the left table?',                        2, N'MCQ',        N'SQL Server', N'Joins'),
            (N'To list rows of table A that have no match in table B using a LEFT JOIN, which condition is added to the WHERE clause?',  2, N'MCQ',        N'SQL Server', N'Joins'),
            (N'A join of a table with itself is called a:',                                                                              2, N'MCQ',        N'SQL Server', N'Joins'),
            (N'Which join type does not use an ON clause?',                                                                              2, N'MCQ',        N'SQL Server', N'Joins'),
            (N'In a LEFT JOIN, what do the right table columns contain for a left row that has no match?',                               2, N'MCQ',        N'SQL Server', N'Joins'),
            (N'How many JOIN clauses are needed to join three tables in one query?',                                                     2, N'MCQ',        N'SQL Server', N'Joins'),
            (N'If you write only JOIN in SQL Server, which join type is used by default?',                                               2, N'MCQ',        N'SQL Server', N'Joins'),
            (N'Why do we use table aliases in a query that joins tables?',                                                               2, N'MCQ',        N'SQL Server', N'Joins'),
            (N'A student row has a NULL Dept_ID. What happens to it in an INNER JOIN with Department on Dept_ID?',                       2, N'MCQ',        N'SQL Server', N'Joins'),
            (N'An equi-join compares columns using which operator?',                                                                     2, N'MCQ',        N'SQL Server', N'Joins'),
            (N'Table A has 10 rows and each row matches exactly one row in table B. How many rows does A INNER JOIN B return?',          2, N'MCQ',        N'SQL Server', N'Joins'),
            (N'Which query lists all departments, even those that have no students?',                                                    2, N'MCQ',        N'SQL Server', N'Joins'),
            (N'A FULL OUTER JOIN returns matched rows plus unmatched rows from both tables.',                                            1, N'True/False', N'SQL Server', N'Joins'),
            (N'An INNER JOIN can return rows that have NULL in the join column.',                                                        1, N'True/False', N'SQL Server', N'Joins'),
            (N'In a LEFT JOIN, swapping the order of the two tables does not change the result.',                                        1, N'True/False', N'SQL Server', N'Joins'),
            (N'A CROSS JOIN does not use an ON clause.',                                                                                 1, N'True/False', N'SQL Server', N'Joins'),
            (N'A self join requires the use of table aliases.',                                                                          1, N'True/False', N'SQL Server', N'Joins'),
            (N'A RIGHT JOIN can give the same result as a LEFT JOIN if the table order is swapped.',                                     1, N'True/False', N'SQL Server', N'Joins'),
            (N'You can join more than two tables in a single SELECT statement.',                                                         1, N'True/False', N'SQL Server', N'Joins'),
            (N'In a join condition, NULL = NULL evaluates to true.',                                                                     1, N'True/False', N'SQL Server', N'Joins'),
            (N'An INNER JOIN that finds no matching rows raises an error.',                                                              1, N'True/False', N'SQL Server', N'Joins'),
            (N'Table aliases can be used inside the ON clause.',                                                                         1, N'True/False', N'SQL Server', N'Joins'),
            -- SQL Server / Constraints
            (N'Which constraint makes all values in a column different, but still allows a single NULL in SQL Server?',                  2, N'MCQ',        N'SQL Server', N'Constraints'),
            (N'Which constraint limits the values of a column using a condition such as Age > 18?',                                      2, N'MCQ',        N'SQL Server', N'Constraints'),
            (N'Which constraint supplies a value automatically when none is given in an INSERT?',                                        2, N'MCQ',        N'SQL Server', N'Constraints'),
            (N'How many PRIMARY KEY constraints can a table have?',                                                                      2, N'MCQ',        N'SQL Server', N'Constraints'),
            (N'What does the NOT NULL constraint do?',                                                                                   2, N'MCQ',        N'SQL Server', N'Constraints'),
            (N'A primary key made of two or more columns is called a:',                                                                  2, N'MCQ',        N'SQL Server', N'Constraints'),
            (N'Which constraint links a column in one table to the primary key of another table?',                                       2, N'MCQ',        N'SQL Server', N'Constraints'),
            (N'Which option makes SQL Server delete the child rows automatically when the parent row is deleted?',                       2, N'MCQ',        N'SQL Server', N'Constraints'),
            (N'By default (NO ACTION), what happens if you delete a parent row that still has child rows?',                              2, N'MCQ',        N'SQL Server', N'Constraints'),
            (N'Which statement adds a constraint to an existing table?',                                                                 2, N'MCQ',        N'SQL Server', N'Constraints'),
            (N'Which column property generates sequential numbers automatically?',                                                       2, N'MCQ',        N'SQL Server', N'Constraints'),
            (N'By default, which type of index does SQL Server create for a PRIMARY KEY?',                                               2, N'MCQ',        N'SQL Server', N'Constraints'),
            (N'You insert a row with a primary key value that already exists. Which constraint is violated?',                            2, N'MCQ',        N'SQL Server', N'Constraints'),
            (N'You insert a Student whose Dept_ID does not exist in Department. Which constraint is violated?',                          2, N'MCQ',        N'SQL Server', N'Constraints'),
            (N'Which statement removes a constraint from a table?',                                                                      2, N'MCQ',        N'SQL Server', N'Constraints'),
            (N'A table can have more than one UNIQUE constraint.',                                                                       1, N'True/False', N'SQL Server', N'Constraints'),
            (N'A PRIMARY KEY column can contain NULL values.',                                                                           1, N'True/False', N'SQL Server', N'Constraints'),
            (N'A FOREIGN KEY column can contain NULL values unless it is also defined as NOT NULL.',                                     1, N'True/False', N'SQL Server', N'Constraints'),
            (N'A CHECK constraint can compare two columns of the same row, such as End_Date > Start_Date.',                              1, N'True/False', N'SQL Server', N'Constraints'),
            (N'A DEFAULT constraint supplies a value only when no value is given in the INSERT.',                                        1, N'True/False', N'SQL Server', N'Constraints'),
            (N'A FOREIGN KEY must reference a column that has a PRIMARY KEY or UNIQUE constraint.',                                      1, N'True/False', N'SQL Server', N'Constraints'),
            (N'Constraints can be given custom names.',                                                                                  1, N'True/False', N'SQL Server', N'Constraints'),
            (N'Dropping a constraint from a table deletes the data in the table.',                                                       1, N'True/False', N'SQL Server', N'Constraints'),
            (N'By default, you can insert values manually into an IDENTITY column.',                                                     1, N'True/False', N'SQL Server', N'Constraints'),
            (N'A PRIMARY KEY constraint automatically enforces uniqueness.',                                                             1, N'True/False', N'SQL Server', N'Constraints'),
            -- Python Programming / Data Types
            (N'What is the data type of the value 3.14 in Python?',                                                                      2, N'MCQ',        N'Python Programming', N'Data Types'),
            (N'What is the data type of the value "5" (with quotes) in Python?',                                                         2, N'MCQ',        N'Python Programming', N'Data Types'),
            (N'Which of the following is a mutable data type?',                                                                          2, N'MCQ',        N'Python Programming', N'Data Types'),
            (N'What does len([1, 2, 3, 4]) return?',                                                                                     2, N'MCQ',        N'Python Programming', N'Data Types'),
            (N'What does "Python"[0] return?',                                                                                           2, N'MCQ',        N'Python Programming', N'Data Types'),
            (N'What is the result of 7 // 2 in Python?',                                                                                 2, N'MCQ',        N'Python Programming', N'Data Types'),
            (N'What is the result of 2 ** 3 in Python?',                                                                                 2, N'MCQ',        N'Python Programming', N'Data Types'),
            (N'Which data type stores key-value pairs?',                                                                                 2, N'MCQ',        N'Python Programming', N'Data Types'),
            (N'Which data type does not allow duplicate elements?',                                                                      2, N'MCQ',        N'Python Programming', N'Data Types'),
            (N'What does int("42") return?',                                                                                             2, N'MCQ',        N'Python Programming', N'Data Types'),
            (N'What is the result of [1, 2, 3] + [4]?',                                                                                  2, N'MCQ',        N'Python Programming', N'Data Types'),
            (N'Which expression creates an empty dictionary?',                                                                           2, N'MCQ',        N'Python Programming', N'Data Types'),
            (N'What is the result of "ab" * 3?',                                                                                         2, N'MCQ',        N'Python Programming', N'Data Types'),
            (N'What is the value of bool(0)?',                                                                                           2, N'MCQ',        N'Python Programming', N'Data Types'),
            (N'What type does 10 / 2 return in Python 3?',                                                                               2, N'MCQ',        N'Python Programming', N'Data Types'),
            (N'Strings in Python are immutable.',                                                                                        1, N'True/False', N'Python Programming', N'Data Types'),
            (N'Tuples can be modified after they are created.',                                                                          1, N'True/False', N'Python Programming', N'Data Types'),
            (N'A Python list can contain elements of different data types.',                                                             1, N'True/False', N'Python Programming', N'Data Types'),
            (N'The value None is the same as 0 in Python.',                                                                              1, N'True/False', N'Python Programming', N'Data Types'),
            (N'Keys in a Python dictionary must be unique.',                                                                             1, N'True/False', N'Python Programming', N'Data Types'),
            (N'int("3.5") returns 3.',                                                                                                   1, N'True/False', N'Python Programming', N'Data Types'),
            (N'The elements of a set can be accessed by their index.',                                                                   1, N'True/False', N'Python Programming', N'Data Types'),
            (N'Python variables must be declared with a data type before they are used.',                                                1, N'True/False', N'Python Programming', N'Data Types'),
            (N'The expression 5 == 5.0 evaluates to True.',                                                                              1, N'True/False', N'Python Programming', N'Data Types'),
            (N'A string can be sliced using the [start:stop] syntax.',                                                                   1, N'True/False', N'Python Programming', N'Data Types'),
            -- Python Programming / Functions
            (N'Which keyword sends a value back from a function to its caller?',                                                         2, N'MCQ',        N'Python Programming', N'Functions'),
            (N'What is *args used for in a function definition?',                                                                        2, N'MCQ',        N'Python Programming', N'Functions'),
            (N'What is **kwargs used for in a function definition?',                                                                     2, N'MCQ',        N'Python Programming', N'Functions'),
            (N'What is a lambda in Python?',                                                                                             2, N'MCQ',        N'Python Programming', N'Functions'),
            (N'Given def f(a, b=2): return a + b, what does f(3) return?',                                                               2, N'MCQ',        N'Python Programming', N'Functions'),
            (N'Which is the correct way to call a function named greet with the argument "Sara"?',                                       2, N'MCQ',        N'Python Programming', N'Functions'),
            (N'A variable defined inside a function has which scope?',                                                                   2, N'MCQ',        N'Python Programming', N'Functions'),
            (N'Which keyword lets a function modify a variable defined outside it at module level?',                                     2, N'MCQ',        N'Python Programming', N'Functions'),
            (N'What is a docstring?',                                                                                                    2, N'MCQ',        N'Python Programming', N'Functions'),
            (N'Given def f(a, b): ..., calling f(b=1, a=2) uses which kind of arguments?',                                               2, N'MCQ',        N'Python Programming', N'Functions'),
            (N'A function that calls itself is called:',                                                                                 2, N'MCQ',        N'Python Programming', N'Functions'),
            (N'What is the result of (lambda x: x * 2)(4)?',                                                                             2, N'MCQ',        N'Python Programming', N'Functions'),
            (N'Which symbol ends the first line (header) of a function definition?',                                                     2, N'MCQ',        N'Python Programming', N'Functions'),
            (N'In def add(a, b): return a + b, the names a and b are called:',                                                           2, N'MCQ',        N'Python Programming', N'Functions'),
            (N'Which of these is a valid Python function name?',                                                                         2, N'MCQ',        N'Python Programming', N'Functions'),
            (N'A function can return multiple values separated by commas, which Python packs into a tuple.',                             1, N'True/False', N'Python Programming', N'Functions'),
            (N'In a function definition, parameters with default values must come before parameters without defaults.',                  1, N'True/False', N'Python Programming', N'Functions'),
            (N'A function must always have at least one parameter.',                                                                     1, N'True/False', N'Python Programming', N'Functions'),
            (N'A function can be passed as an argument to another function.',                                                            1, N'True/False', N'Python Programming', N'Functions'),
            (N'The code inside a function runs when the function is defined.',                                                           1, N'True/False', N'Python Programming', N'Functions'),
            (N'A function can call another function.',                                                                                   1, N'True/False', N'Python Programming', N'Functions'),
            (N'A variable defined inside a function is accessible outside it by default.',                                               1, N'True/False', N'Python Programming', N'Functions'),
            (N'A lambda function can contain multiple statements.',                                                                      1, N'True/False', N'Python Programming', N'Functions'),
            (N'A return statement ends the execution of the function immediately.',                                                      1, N'True/False', N'Python Programming', N'Functions'),
            (N'Python allows defining a function inside another function.',                                                              1, N'True/False', N'Python Programming', N'Functions')
             ;

    IF EXISTS (SELECT 1 FROM @Q GROUP BY Question_Text HAVING COUNT(*) > 1)
        THROW 50597, 'The same question text appears twice in this script.', 1;

    INSERT INTO Question (Question_Text, Grade, Type_ID, Topic_ID)
    SELECT v.Question_Text, v.Grade, qt.Type_ID, t.Topic_ID
    FROM @Q v
    JOIN Course        c  ON c.Course_Name = v.Course_Name
    JOIN Topic         t  ON t.Topic_Name  = v.Topic_Name AND t.Course_ID = c.Course_ID
    JOIN Question_Type qt ON qt.Type_Name  = v.Type_Name;

    /* ============================================================
       2. Choice   
       ============================================================ */
    INSERT INTO @Ch (Question_Text, Choice_Text)
    VALUES
            (N'Which join returns all rows from both tables, matching them where possible and filling the rest with NULLs?',             N'CROSS JOIN'),
            (N'Which join returns all rows from both tables, matching them where possible and filling the rest with NULLs?',             N'INNER JOIN'),
            (N'Which join returns all rows from both tables, matching them where possible and filling the rest with NULLs?',             N'FULL OUTER JOIN'),
            (N'Which join returns all rows from both tables, matching them where possible and filling the rest with NULLs?',             N'SELF JOIN'),

            (N'A CROSS JOIN between a table of 4 rows and a table of 5 rows returns how many rows?',                                     N'20'),
            (N'A CROSS JOIN between a table of 4 rows and a table of 5 rows returns how many rows?',                                     N'45'),
            (N'A CROSS JOIN between a table of 4 rows and a table of 5 rows returns how many rows?',                                     N'9'),
            (N'A CROSS JOIN between a table of 4 rows and a table of 5 rows returns how many rows?',                                     N'25'),

            (N'Which keyword specifies the matching condition between two tables in an ANSI-style join?',                                N'ON'),
            (N'Which keyword specifies the matching condition between two tables in an ANSI-style join?',                                N'ORDER BY'),
            (N'Which keyword specifies the matching condition between two tables in an ANSI-style join?',                                N'GROUP BY'),
            (N'Which keyword specifies the matching condition between two tables in an ANSI-style join?',                                N'HAVING'),

            (N'Which join returns all rows from the right table and only the matching rows from the left table?',                        N'RIGHT JOIN'),
            (N'Which join returns all rows from the right table and only the matching rows from the left table?',                        N'INNER JOIN'),
            (N'Which join returns all rows from the right table and only the matching rows from the left table?',                        N'CROSS JOIN'),
            (N'Which join returns all rows from the right table and only the matching rows from the left table?',                        N'LEFT JOIN'),

            (N'To list rows of table A that have no match in table B using a LEFT JOIN, which condition is added to the WHERE clause?',  N'B.key IS NULL'),
            (N'To list rows of table A that have no match in table B using a LEFT JOIN, which condition is added to the WHERE clause?',  N'B.key IS NOT NULL'),
            (N'To list rows of table A that have no match in table B using a LEFT JOIN, which condition is added to the WHERE clause?',  N'B.key = NULL'),
            (N'To list rows of table A that have no match in table B using a LEFT JOIN, which condition is added to the WHERE clause?',  N'A.key IS NULL'),

            (N'A join of a table with itself is called a:',                                                                              N'Full join'),
            (N'A join of a table with itself is called a:',                                                                              N'Cross join'),
            (N'A join of a table with itself is called a:',                                                                              N'Self join'),
            (N'A join of a table with itself is called a:',                                                                              N'Recursive join'),

            (N'Which join type does not use an ON clause?',                                                                              N'FULL JOIN'),
            (N'Which join type does not use an ON clause?',                                                                              N'LEFT JOIN'),
            (N'Which join type does not use an ON clause?',                                                                              N'INNER JOIN'),
            (N'Which join type does not use an ON clause?',                                                                              N'CROSS JOIN'),

            (N'In a LEFT JOIN, what do the right table columns contain for a left row that has no match?',                               N'0'),
            (N'In a LEFT JOIN, what do the right table columns contain for a left row that has no match?',                               N'The row is removed'),
            (N'In a LEFT JOIN, what do the right table columns contain for a left row that has no match?',                               N'An empty string'),
            (N'In a LEFT JOIN, what do the right table columns contain for a left row that has no match?',                               N'NULL'),

            (N'How many JOIN clauses are needed to join three tables in one query?',                                                     N'2'),
            (N'How many JOIN clauses are needed to join three tables in one query?',                                                     N'3'),
            (N'How many JOIN clauses are needed to join three tables in one query?',                                                     N'4'),
            (N'How many JOIN clauses are needed to join three tables in one query?',                                                     N'1'),

            (N'If you write only JOIN in SQL Server, which join type is used by default?',                                               N'INNER JOIN'),
            (N'If you write only JOIN in SQL Server, which join type is used by default?',                                               N'FULL JOIN'),
            (N'If you write only JOIN in SQL Server, which join type is used by default?',                                               N'CROSS JOIN'),
            (N'If you write only JOIN in SQL Server, which join type is used by default?',                                               N'LEFT JOIN'),

            (N'Why do we use table aliases in a query that joins tables?',                                                               N'To shorten names and avoid ambiguous column names'),
            (N'Why do we use table aliases in a query that joins tables?',                                                               N'To increase the table storage'),
            (N'Why do we use table aliases in a query that joins tables?',                                                               N'To create a permanent copy of the table'),
            (N'Why do we use table aliases in a query that joins tables?',                                                               N'To enforce a foreign key'),

            (N'A student row has a NULL Dept_ID. What happens to it in an INNER JOIN with Department on Dept_ID?',                       N'The student row is not returned'),
            (N'A student row has a NULL Dept_ID. What happens to it in an INNER JOIN with Department on Dept_ID?',                       N'An error is raised'),
            (N'A student row has a NULL Dept_ID. What happens to it in an INNER JOIN with Department on Dept_ID?',                       N'It is returned with department 0'),
            (N'A student row has a NULL Dept_ID. What happens to it in an INNER JOIN with Department on Dept_ID?',                       N'It is returned with a NULL department'),

            (N'An equi-join compares columns using which operator?',                                                                     N'>'),
            (N'An equi-join compares columns using which operator?',                                                                     N'LIKE'),
            (N'An equi-join compares columns using which operator?',                                                                     N'='),
            (N'An equi-join compares columns using which operator?',                                                                     N'<>'),

            (N'Table A has 10 rows and each row matches exactly one row in table B. How many rows does A INNER JOIN B return?',          N'100'),
            (N'Table A has 10 rows and each row matches exactly one row in table B. How many rows does A INNER JOIN B return?',          N'0'),
            (N'Table A has 10 rows and each row matches exactly one row in table B. How many rows does A INNER JOIN B return?',          N'20'),
            (N'Table A has 10 rows and each row matches exactly one row in table B. How many rows does A INNER JOIN B return?',          N'10'),

            (N'Which query lists all departments, even those that have no students?',                                                    N'Student INNER JOIN Department'),
            (N'Which query lists all departments, even those that have no students?',                                                    N'Department LEFT JOIN Student'),
            (N'Which query lists all departments, even those that have no students?',                                                    N'Department INNER JOIN Student'),
            (N'Which query lists all departments, even those that have no students?',                                                    N'Department CROSS JOIN Student'),

            (N'A FULL OUTER JOIN returns matched rows plus unmatched rows from both tables.',                                            N'True'),
            (N'A FULL OUTER JOIN returns matched rows plus unmatched rows from both tables.',                                            N'False'),

            (N'An INNER JOIN can return rows that have NULL in the join column.',                                                        N'True'),
            (N'An INNER JOIN can return rows that have NULL in the join column.',                                                        N'False'),

            (N'In a LEFT JOIN, swapping the order of the two tables does not change the result.',                                        N'True'),
            (N'In a LEFT JOIN, swapping the order of the two tables does not change the result.',                                        N'False'),

            (N'A CROSS JOIN does not use an ON clause.',                                                                                 N'True'),
            (N'A CROSS JOIN does not use an ON clause.',                                                                                 N'False'),

            (N'A self join requires the use of table aliases.',                                                                          N'True'),
            (N'A self join requires the use of table aliases.',                                                                          N'False'),

            (N'A RIGHT JOIN can give the same result as a LEFT JOIN if the table order is swapped.',                                     N'True'),
            (N'A RIGHT JOIN can give the same result as a LEFT JOIN if the table order is swapped.',                                     N'False'),

            (N'You can join more than two tables in a single SELECT statement.',                                                         N'True'),
            (N'You can join more than two tables in a single SELECT statement.',                                                         N'False'),

            (N'In a join condition, NULL = NULL evaluates to true.',                                                                     N'True'),
            (N'In a join condition, NULL = NULL evaluates to true.',                                                                     N'False'),

            (N'An INNER JOIN that finds no matching rows raises an error.',                                                              N'True'),
            (N'An INNER JOIN that finds no matching rows raises an error.',                                                              N'False'),

            (N'Table aliases can be used inside the ON clause.',                                                                         N'True'),
            (N'Table aliases can be used inside the ON clause.',                                                                         N'False'),

            (N'Which constraint makes all values in a column different, but still allows a single NULL in SQL Server?',                  N'CHECK'),
            (N'Which constraint makes all values in a column different, but still allows a single NULL in SQL Server?',                  N'PRIMARY KEY'),
            (N'Which constraint makes all values in a column different, but still allows a single NULL in SQL Server?',                  N'FOREIGN KEY'),
            (N'Which constraint makes all values in a column different, but still allows a single NULL in SQL Server?',                  N'UNIQUE'),

            (N'Which constraint limits the values of a column using a condition such as Age > 18?',                                      N'UNIQUE'),
            (N'Which constraint limits the values of a column using a condition such as Age > 18?',                                      N'CHECK'),
            (N'Which constraint limits the values of a column using a condition such as Age > 18?',                                      N'PRIMARY KEY'),
            (N'Which constraint limits the values of a column using a condition such as Age > 18?',                                      N'DEFAULT'),

            (N'Which constraint supplies a value automatically when none is given in an INSERT?',                                        N'DEFAULT'),
            (N'Which constraint supplies a value automatically when none is given in an INSERT?',                                        N'NOT NULL'),
            (N'Which constraint supplies a value automatically when none is given in an INSERT?',                                        N'UNIQUE'),
            (N'Which constraint supplies a value automatically when none is given in an INSERT?',                                        N'CHECK'),

            (N'How many PRIMARY KEY constraints can a table have?',                                                                      N'Unlimited'),
            (N'How many PRIMARY KEY constraints can a table have?',                                                                      N'Only one'),
            (N'How many PRIMARY KEY constraints can a table have?',                                                                      N'Two'),
            (N'How many PRIMARY KEY constraints can a table have?',                                                                      N'One per column'),

            (N'What does the NOT NULL constraint do?',                                                                                   N'Links the column to another table'),
            (N'What does the NOT NULL constraint do?',                                                                                   N'Prevents duplicate values in the column'),
            (N'What does the NOT NULL constraint do?',                                                                                   N'Prevents NULL values in the column'),
            (N'What does the NOT NULL constraint do?',                                                                                   N'Makes the value greater than zero'),

            (N'A primary key made of two or more columns is called a:',                                                                  N'Foreign key'),
            (N'A primary key made of two or more columns is called a:',                                                                  N'Check key'),
            (N'A primary key made of two or more columns is called a:',                                                                  N'Default key'),
            (N'A primary key made of two or more columns is called a:',                                                                  N'Composite key'),

            (N'Which constraint links a column in one table to the primary key of another table?',                                       N'FOREIGN KEY'),
            (N'Which constraint links a column in one table to the primary key of another table?',                                       N'DEFAULT'),
            (N'Which constraint links a column in one table to the primary key of another table?',                                       N'UNIQUE'),
            (N'Which constraint links a column in one table to the primary key of another table?',                                       N'CHECK'),

            (N'Which option makes SQL Server delete the child rows automatically when the parent row is deleted?',                       N'WITH CHECK'),
            (N'Which option makes SQL Server delete the child rows automatically when the parent row is deleted?',                       N'ON DELETE NO ACTION'),
            (N'Which option makes SQL Server delete the child rows automatically when the parent row is deleted?',                       N'ON UPDATE CASCADE'),
            (N'Which option makes SQL Server delete the child rows automatically when the parent row is deleted?',                       N'ON DELETE CASCADE'),

            (N'By default (NO ACTION), what happens if you delete a parent row that still has child rows?',                              N'The child key is set to NULL'),
            (N'By default (NO ACTION), what happens if you delete a parent row that still has child rows?',                              N'The parent row is deleted silently'),
            (N'By default (NO ACTION), what happens if you delete a parent row that still has child rows?',                              N'The delete fails with an error'),
            (N'By default (NO ACTION), what happens if you delete a parent row that still has child rows?',                              N'The child rows are deleted'),

            (N'Which statement adds a constraint to an existing table?',                                                                 N'MODIFY TABLE ... ADD'),
            (N'Which statement adds a constraint to an existing table?',                                                                 N'UPDATE TABLE ... ADD'),
            (N'Which statement adds a constraint to an existing table?',                                                                 N'CREATE CONSTRAINT'),
            (N'Which statement adds a constraint to an existing table?',                                                                 N'ALTER TABLE ... ADD CONSTRAINT'),

            (N'Which column property generates sequential numbers automatically?',                                                       N'IDENTITY'),
            (N'Which column property generates sequential numbers automatically?',                                                       N'DEFAULT'),
            (N'Which column property generates sequential numbers automatically?',                                                       N'UNIQUE'),
            (N'Which column property generates sequential numbers automatically?',                                                       N'CHECK'),

            (N'By default, which type of index does SQL Server create for a PRIMARY KEY?',                                               N'Non-clustered index'),
            (N'By default, which type of index does SQL Server create for a PRIMARY KEY?',                                               N'Clustered index'),
            (N'By default, which type of index does SQL Server create for a PRIMARY KEY?',                                               N'No index'),
            (N'By default, which type of index does SQL Server create for a PRIMARY KEY?',                                               N'Columnstore index'),

            (N'You insert a row with a primary key value that already exists. Which constraint is violated?',                            N'DEFAULT'),
            (N'You insert a row with a primary key value that already exists. Which constraint is violated?',                            N'NOT NULL'),
            (N'You insert a row with a primary key value that already exists. Which constraint is violated?',                            N'PRIMARY KEY'),
            (N'You insert a row with a primary key value that already exists. Which constraint is violated?',                            N'CHECK'),

            (N'You insert a Student whose Dept_ID does not exist in Department. Which constraint is violated?',                          N'UNIQUE'),
            (N'You insert a Student whose Dept_ID does not exist in Department. Which constraint is violated?',                          N'PRIMARY KEY'),
            (N'You insert a Student whose Dept_ID does not exist in Department. Which constraint is violated?',                          N'CHECK'),
            (N'You insert a Student whose Dept_ID does not exist in Department. Which constraint is violated?',                          N'FOREIGN KEY'),

            (N'Which statement removes a constraint from a table?',                                                                      N'REMOVE CONSTRAINT'),
            (N'Which statement removes a constraint from a table?',                                                                      N'TRUNCATE CONSTRAINT'),
            (N'Which statement removes a constraint from a table?',                                                                      N'DELETE CONSTRAINT'),
            (N'Which statement removes a constraint from a table?',                                                                      N'ALTER TABLE ... DROP CONSTRAINT'),

            (N'A table can have more than one UNIQUE constraint.',                                                                       N'True'),
            (N'A table can have more than one UNIQUE constraint.',                                                                       N'False'),

            (N'A PRIMARY KEY column can contain NULL values.',                                                                           N'True'),
            (N'A PRIMARY KEY column can contain NULL values.',                                                                           N'False'),

            (N'A FOREIGN KEY column can contain NULL values unless it is also defined as NOT NULL.',                                     N'True'),
            (N'A FOREIGN KEY column can contain NULL values unless it is also defined as NOT NULL.',                                     N'False'),

            (N'A CHECK constraint can compare two columns of the same row, such as End_Date > Start_Date.',                              N'True'),
            (N'A CHECK constraint can compare two columns of the same row, such as End_Date > Start_Date.',                              N'False'),

            (N'A DEFAULT constraint supplies a value only when no value is given in the INSERT.',                                        N'True'),
            (N'A DEFAULT constraint supplies a value only when no value is given in the INSERT.',                                        N'False'),

            (N'A FOREIGN KEY must reference a column that has a PRIMARY KEY or UNIQUE constraint.',                                      N'True'),
            (N'A FOREIGN KEY must reference a column that has a PRIMARY KEY or UNIQUE constraint.',                                      N'False'),

            (N'Constraints can be given custom names.',                                                                                  N'True'),
            (N'Constraints can be given custom names.',                                                                                  N'False'),

            (N'Dropping a constraint from a table deletes the data in the table.',                                                       N'True'),
            (N'Dropping a constraint from a table deletes the data in the table.',                                                       N'False'),

            (N'By default, you can insert values manually into an IDENTITY column.',                                                     N'True'),
            (N'By default, you can insert values manually into an IDENTITY column.',                                                     N'False'),

            (N'A PRIMARY KEY constraint automatically enforces uniqueness.',                                                             N'True'),
            (N'A PRIMARY KEY constraint automatically enforces uniqueness.',                                                             N'False'),

            (N'What is the data type of the value 3.14 in Python?',                                                                      N'bool'),
            (N'What is the data type of the value 3.14 in Python?',                                                                      N'float'),
            (N'What is the data type of the value 3.14 in Python?',                                                                      N'int'),
            (N'What is the data type of the value 3.14 in Python?',                                                                      N'str'),

            (N'What is the data type of the value "5" (with quotes) in Python?',                                                         N'float'),
            (N'What is the data type of the value "5" (with quotes) in Python?',                                                         N'int'),
            (N'What is the data type of the value "5" (with quotes) in Python?',                                                         N'str'),
            (N'What is the data type of the value "5" (with quotes) in Python?',                                                         N'bool'),

            (N'Which of the following is a mutable data type?',                                                                          N'int'),
            (N'Which of the following is a mutable data type?',                                                                          N'list'),
            (N'Which of the following is a mutable data type?',                                                                          N'tuple'),
            (N'Which of the following is a mutable data type?',                                                                          N'str'),

            (N'What does len([1, 2, 3, 4]) return?',                                                                                     N'5'),
            (N'What does len([1, 2, 3, 4]) return?',                                                                                     N'3'),
            (N'What does len([1, 2, 3, 4]) return?',                                                                                     N'4'),
            (N'What does len([1, 2, 3, 4]) return?',                                                                                     N'1'),

            (N'What does "Python"[0] return?',                                                                                           N'y'),
            (N'What does "Python"[0] return?',                                                                                           N'n'),
            (N'What does "Python"[0] return?',                                                                                           N'Python'),
            (N'What does "Python"[0] return?',                                                                                           N'P'),

            (N'What is the result of 7 // 2 in Python?',                                                                                 N'4'),
            (N'What is the result of 7 // 2 in Python?',                                                                                 N'1'),
            (N'What is the result of 7 // 2 in Python?',                                                                                 N'3.5'),
            (N'What is the result of 7 // 2 in Python?',                                                                                 N'3'),

            (N'What is the result of 2 ** 3 in Python?',                                                                                 N'6'),
            (N'What is the result of 2 ** 3 in Python?',                                                                                 N'5'),
            (N'What is the result of 2 ** 3 in Python?',                                                                                 N'8'),
            (N'What is the result of 2 ** 3 in Python?',                                                                                 N'9'),

            (N'Which data type stores key-value pairs?',                                                                                 N'list'),
            (N'Which data type stores key-value pairs?',                                                                                 N'tuple'),
            (N'Which data type stores key-value pairs?',                                                                                 N'dict'),
            (N'Which data type stores key-value pairs?',                                                                                 N'set'),

            (N'Which data type does not allow duplicate elements?',                                                                      N'set'),
            (N'Which data type does not allow duplicate elements?',                                                                      N'list'),
            (N'Which data type does not allow duplicate elements?',                                                                      N'tuple'),
            (N'Which data type does not allow duplicate elements?',                                                                      N'str'),

            (N'What does int("42") return?',                                                                                             N'An error'),
            (N'What does int("42") return?',                                                                                             N'The text 42 (string)'),
            (N'What does int("42") return?',                                                                                             N'The decimal 42.0'),
            (N'What does int("42") return?',                                                                                             N'The integer 42'),

            (N'What is the result of [1, 2, 3] + [4]?',                                                                                  N'An error'),
            (N'What is the result of [1, 2, 3] + [4]?',                                                                                  N'[1, 2, 3, [4]]'),
            (N'What is the result of [1, 2, 3] + [4]?',                                                                                  N'[5, 6, 7]'),
            (N'What is the result of [1, 2, 3] + [4]?',                                                                                  N'[1, 2, 3, 4]'),

            (N'Which expression creates an empty dictionary?',                                                                           N'{}'),
            (N'Which expression creates an empty dictionary?',                                                                           N'[]'),
            (N'Which expression creates an empty dictionary?',                                                                           N'<>'),
            (N'Which expression creates an empty dictionary?',                                                                           N'()'),

            (N'What is the result of "ab" * 3?',                                                                                         N'ababab'),
            (N'What is the result of "ab" * 3?',                                                                                         N'An error'),
            (N'What is the result of "ab" * 3?',                                                                                         N'ab3'),
            (N'What is the result of "ab" * 3?',                                                                                         N'ab ab ab'),

            (N'What is the value of bool(0)?',                                                                                           N'None'),
            (N'What is the value of bool(0)?',                                                                                           N'False'),
            (N'What is the value of bool(0)?',                                                                                           N'0'),
            (N'What is the value of bool(0)?',                                                                                           N'True'),

            (N'What type does 10 / 2 return in Python 3?',                                                                               N'str'),
            (N'What type does 10 / 2 return in Python 3?',                                                                               N'bool'),
            (N'What type does 10 / 2 return in Python 3?',                                                                               N'float'),
            (N'What type does 10 / 2 return in Python 3?',                                                                               N'int'),

            (N'Strings in Python are immutable.',                                                                                        N'True'),
            (N'Strings in Python are immutable.',                                                                                        N'False'),

            (N'Tuples can be modified after they are created.',                                                                          N'True'),
            (N'Tuples can be modified after they are created.',                                                                          N'False'),

            (N'A Python list can contain elements of different data types.',                                                             N'True'),
            (N'A Python list can contain elements of different data types.',                                                             N'False'),

            (N'The value None is the same as 0 in Python.',                                                                              N'True'),
            (N'The value None is the same as 0 in Python.',                                                                              N'False'),

            (N'Keys in a Python dictionary must be unique.',                                                                             N'True'),
            (N'Keys in a Python dictionary must be unique.',                                                                             N'False'),

            (N'int("3.5") returns 3.',                                                                                                   N'True'),
            (N'int("3.5") returns 3.',                                                                                                   N'False'),

            (N'The elements of a set can be accessed by their index.',                                                                   N'True'),
            (N'The elements of a set can be accessed by their index.',                                                                   N'False'),

            (N'Python variables must be declared with a data type before they are used.',                                                N'True'),
            (N'Python variables must be declared with a data type before they are used.',                                                N'False'),

            (N'The expression 5 == 5.0 evaluates to True.',                                                                              N'True'),
            (N'The expression 5 == 5.0 evaluates to True.',                                                                              N'False'),

            (N'A string can be sliced using the [start:stop] syntax.',                                                                   N'True'),
            (N'A string can be sliced using the [start:stop] syntax.',                                                                   N'False'),

            (N'Which keyword sends a value back from a function to its caller?',                                                         N'yield'),
            (N'Which keyword sends a value back from a function to its caller?',                                                         N'give'),
            (N'Which keyword sends a value back from a function to its caller?',                                                         N'send'),
            (N'Which keyword sends a value back from a function to its caller?',                                                         N'return'),

            (N'What is *args used for in a function definition?',                                                                        N'To accept keyword arguments only'),
            (N'What is *args used for in a function definition?',                                                                        N'To make all arguments optional'),
            (N'What is *args used for in a function definition?',                                                                        N'To accept a variable number of positional arguments'),
            (N'What is *args used for in a function definition?',                                                                        N'To pass a list by reference'),

            (N'What is **kwargs used for in a function definition?',                                                                     N'To accept a variable number of keyword arguments'),
            (N'What is **kwargs used for in a function definition?',                                                                     N'To define a default value'),
            (N'What is **kwargs used for in a function definition?',                                                                     N'To accept positional arguments only'),
            (N'What is **kwargs used for in a function definition?',                                                                     N'To multiply two arguments'),

            (N'What is a lambda in Python?',                                                                                             N'A built-in data type'),
            (N'What is a lambda in Python?',                                                                                             N'A small anonymous function'),
            (N'What is a lambda in Python?',                                                                                             N'A loop statement'),
            (N'What is a lambda in Python?',                                                                                             N'A module'),

            (N'Given def f(a, b=2): return a + b, what does f(3) return?',                                                               N'2'),
            (N'Given def f(a, b=2): return a + b, what does f(3) return?',                                                               N'5'),
            (N'Given def f(a, b=2): return a + b, what does f(3) return?',                                                               N'An error'),
            (N'Given def f(a, b=2): return a + b, what does f(3) return?',                                                               N'3'),

            (N'Which is the correct way to call a function named greet with the argument "Sara"?',                                       N'greet->"Sara"'),
            (N'Which is the correct way to call a function named greet with the argument "Sara"?',                                       N'call greet "Sara"'),
            (N'Which is the correct way to call a function named greet with the argument "Sara"?',                                       N'greet("Sara")'),
            (N'Which is the correct way to call a function named greet with the argument "Sara"?',                                       N'greet.("Sara")'),

            (N'A variable defined inside a function has which scope?',                                                                   N'Local'),
            (N'A variable defined inside a function has which scope?',                                                                   N'Class'),
            (N'A variable defined inside a function has which scope?',                                                                   N'Global'),
            (N'A variable defined inside a function has which scope?',                                                                   N'Built-in'),

            (N'Which keyword lets a function modify a variable defined outside it at module level?',                                     N'static'),
            (N'Which keyword lets a function modify a variable defined outside it at module level?',                                     N'outer'),
            (N'Which keyword lets a function modify a variable defined outside it at module level?',                                     N'extern'),
            (N'Which keyword lets a function modify a variable defined outside it at module level?',                                     N'global'),

            (N'What is a docstring?',                                                                                                    N'A string that stores the function output'),
            (N'What is a docstring?',                                                                                                    N'A string literal placed first in a function to document it'),
            (N'What is a docstring?',                                                                                                    N'A comment that starts with #'),
            (N'What is a docstring?',                                                                                                    N'A variable that stores a file name'),

            (N'Given def f(a, b): ..., calling f(b=1, a=2) uses which kind of arguments?',                                               N'Default arguments'),
            (N'Given def f(a, b): ..., calling f(b=1, a=2) uses which kind of arguments?',                                               N'Positional arguments'),
            (N'Given def f(a, b): ..., calling f(b=1, a=2) uses which kind of arguments?',                                               N'Keyword arguments'),
            (N'Given def f(a, b): ..., calling f(b=1, a=2) uses which kind of arguments?',                                               N'Variable-length arguments'),

            (N'A function that calls itself is called:',                                                                                 N'Anonymous'),
            (N'A function that calls itself is called:',                                                                                 N'Recursive'),
            (N'A function that calls itself is called:',                                                                                 N'Static'),
            (N'A function that calls itself is called:',                                                                                 N'Nested'),

            (N'What is the result of (lambda x: x * 2)(4)?',                                                                             N'4'),
            (N'What is the result of (lambda x: x * 2)(4)?',                                                                             N'An error'),
            (N'What is the result of (lambda x: x * 2)(4)?',                                                                             N'16'),
            (N'What is the result of (lambda x: x * 2)(4)?',                                                                             N'8'),

            (N'Which symbol ends the first line (header) of a function definition?',                                                     N':'),
            (N'Which symbol ends the first line (header) of a function definition?',                                                     N')'),
            (N'Which symbol ends the first line (header) of a function definition?',                                                     N'{'),
            (N'Which symbol ends the first line (header) of a function definition?',                                                     N';'),

            (N'In def add(a, b): return a + b, the names a and b are called:',                                                           N'Modules'),
            (N'In def add(a, b): return a + b, the names a and b are called:',                                                           N'Return values'),
            (N'In def add(a, b): return a + b, the names a and b are called:',                                                           N'Decorators'),
            (N'In def add(a, b): return a + b, the names a and b are called:',                                                           N'Parameters'),

            (N'Which of these is a valid Python function name?',                                                                         N'2total'),
            (N'Which of these is a valid Python function name?',                                                                         N'my-func'),
            (N'Which of these is a valid Python function name?',                                                                         N'def'),
            (N'Which of these is a valid Python function name?',                                                                         N'calculate_total'),

            (N'A function can return multiple values separated by commas, which Python packs into a tuple.',                             N'True'),
            (N'A function can return multiple values separated by commas, which Python packs into a tuple.',                             N'False'),

            (N'In a function definition, parameters with default values must come before parameters without defaults.',                  N'True'),
            (N'In a function definition, parameters with default values must come before parameters without defaults.',                  N'False'),

            (N'A function must always have at least one parameter.',                                                                     N'True'),
            (N'A function must always have at least one parameter.',                                                                     N'False'),

            (N'A function can be passed as an argument to another function.',                                                            N'True'),
            (N'A function can be passed as an argument to another function.',                                                            N'False'),

            (N'The code inside a function runs when the function is defined.',                                                           N'True'),
            (N'The code inside a function runs when the function is defined.',                                                           N'False'),

            (N'A function can call another function.',                                                                                   N'True'),
            (N'A function can call another function.',                                                                                   N'False'),

            (N'A variable defined inside a function is accessible outside it by default.',                                               N'True'),
            (N'A variable defined inside a function is accessible outside it by default.',                                               N'False'),

            (N'A lambda function can contain multiple statements.',                                                                      N'True'),
            (N'A lambda function can contain multiple statements.',                                                                      N'False'),

            (N'A return statement ends the execution of the function immediately.',                                                      N'True'),
            (N'A return statement ends the execution of the function immediately.',                                                      N'False'),

            (N'Python allows defining a function inside another function.',                                                              N'True'),
            (N'Python allows defining a function inside another function.',                                                              N'False')
             ;

    INSERT INTO Choice (Choice_Text, Question_ID)
    SELECT v.Choice_Text, q.Question_ID
    FROM @Ch v
    JOIN Question q ON q.Question_Text = v.Question_Text AND q.Question_ID > @FirstNewQ;

    /* ============================================================
       3. Model_Answer 
       ============================================================ */
    INSERT INTO @MA (Question_Text, Correct_Choice)
    VALUES
            (N'Which join returns all rows from both tables, matching them where possible and filling the rest with NULLs?',             N'FULL OUTER JOIN'),
            (N'A CROSS JOIN between a table of 4 rows and a table of 5 rows returns how many rows?',                                     N'20'),
            (N'Which keyword specifies the matching condition between two tables in an ANSI-style join?',                                N'ON'),
            (N'Which join returns all rows from the right table and only the matching rows from the left table?',                        N'RIGHT JOIN'),
            (N'To list rows of table A that have no match in table B using a LEFT JOIN, which condition is added to the WHERE clause?',  N'B.key IS NULL'),
            (N'A join of a table with itself is called a:',                                                                              N'Self join'),
            (N'Which join type does not use an ON clause?',                                                                              N'CROSS JOIN'),
            (N'In a LEFT JOIN, what do the right table columns contain for a left row that has no match?',                               N'NULL'),
            (N'How many JOIN clauses are needed to join three tables in one query?',                                                     N'2'),
            (N'If you write only JOIN in SQL Server, which join type is used by default?',                                               N'INNER JOIN'),
            (N'Why do we use table aliases in a query that joins tables?',                                                               N'To shorten names and avoid ambiguous column names'),
            (N'A student row has a NULL Dept_ID. What happens to it in an INNER JOIN with Department on Dept_ID?',                       N'The student row is not returned'),
            (N'An equi-join compares columns using which operator?',                                                                     N'='),
            (N'Table A has 10 rows and each row matches exactly one row in table B. How many rows does A INNER JOIN B return?',          N'10'),
            (N'Which query lists all departments, even those that have no students?',                                                    N'Department LEFT JOIN Student'),
            (N'A FULL OUTER JOIN returns matched rows plus unmatched rows from both tables.',                                            N'True'),
            (N'An INNER JOIN can return rows that have NULL in the join column.',                                                        N'False'),
            (N'In a LEFT JOIN, swapping the order of the two tables does not change the result.',                                        N'False'),
            (N'A CROSS JOIN does not use an ON clause.',                                                                                 N'True'),
            (N'A self join requires the use of table aliases.',                                                                          N'True'),
            (N'A RIGHT JOIN can give the same result as a LEFT JOIN if the table order is swapped.',                                     N'True'),
            (N'You can join more than two tables in a single SELECT statement.',                                                         N'True'),
            (N'In a join condition, NULL = NULL evaluates to true.',                                                                     N'False'),
            (N'An INNER JOIN that finds no matching rows raises an error.',                                                              N'False'),
            (N'Table aliases can be used inside the ON clause.',                                                                         N'True'),
            (N'Which constraint makes all values in a column different, but still allows a single NULL in SQL Server?',                  N'UNIQUE'),
            (N'Which constraint limits the values of a column using a condition such as Age > 18?',                                      N'CHECK'),
            (N'Which constraint supplies a value automatically when none is given in an INSERT?',                                        N'DEFAULT'),
            (N'How many PRIMARY KEY constraints can a table have?',                                                                      N'Only one'),
            (N'What does the NOT NULL constraint do?',                                                                                   N'Prevents NULL values in the column'),
            (N'A primary key made of two or more columns is called a:',                                                                  N'Composite key'),
            (N'Which constraint links a column in one table to the primary key of another table?',                                       N'FOREIGN KEY'),
            (N'Which option makes SQL Server delete the child rows automatically when the parent row is deleted?',                       N'ON DELETE CASCADE'),
            (N'By default (NO ACTION), what happens if you delete a parent row that still has child rows?',                              N'The delete fails with an error'),
            (N'Which statement adds a constraint to an existing table?',                                                                 N'ALTER TABLE ... ADD CONSTRAINT'),
            (N'Which column property generates sequential numbers automatically?',                                                       N'IDENTITY'),
            (N'By default, which type of index does SQL Server create for a PRIMARY KEY?',                                               N'Clustered index'),
            (N'You insert a row with a primary key value that already exists. Which constraint is violated?',                            N'PRIMARY KEY'),
            (N'You insert a Student whose Dept_ID does not exist in Department. Which constraint is violated?',                          N'FOREIGN KEY'),
            (N'Which statement removes a constraint from a table?',                                                                      N'ALTER TABLE ... DROP CONSTRAINT'),
            (N'A table can have more than one UNIQUE constraint.',                                                                       N'True'),
            (N'A PRIMARY KEY column can contain NULL values.',                                                                           N'False'),
            (N'A FOREIGN KEY column can contain NULL values unless it is also defined as NOT NULL.',                                     N'True'),
            (N'A CHECK constraint can compare two columns of the same row, such as End_Date > Start_Date.',                              N'True'),
            (N'A DEFAULT constraint supplies a value only when no value is given in the INSERT.',                                        N'True'),
            (N'A FOREIGN KEY must reference a column that has a PRIMARY KEY or UNIQUE constraint.',                                      N'True'),
            (N'Constraints can be given custom names.',                                                                                  N'True'),
            (N'Dropping a constraint from a table deletes the data in the table.',                                                       N'False'),
            (N'By default, you can insert values manually into an IDENTITY column.',                                                     N'False'),
            (N'A PRIMARY KEY constraint automatically enforces uniqueness.',                                                             N'True'),
            (N'What is the data type of the value 3.14 in Python?',                                                                      N'float'),
            (N'What is the data type of the value "5" (with quotes) in Python?',                                                         N'str'),
            (N'Which of the following is a mutable data type?',                                                                          N'list'),
            (N'What does len([1, 2, 3, 4]) return?',                                                                                     N'4'),
            (N'What does "Python"[0] return?',                                                                                           N'P'),
            (N'What is the result of 7 // 2 in Python?',                                                                                 N'3'),
            (N'What is the result of 2 ** 3 in Python?',                                                                                 N'8'),
            (N'Which data type stores key-value pairs?',                                                                                 N'dict'),
            (N'Which data type does not allow duplicate elements?',                                                                      N'set'),
            (N'What does int("42") return?',                                                                                             N'The integer 42'),
            (N'What is the result of [1, 2, 3] + [4]?',                                                                                  N'[1, 2, 3, 4]'),
            (N'Which expression creates an empty dictionary?',                                                                           N'{}'),
            (N'What is the result of "ab" * 3?',                                                                                         N'ababab'),
            (N'What is the value of bool(0)?',                                                                                           N'False'),
            (N'What type does 10 / 2 return in Python 3?',                                                                               N'float'),
            (N'Strings in Python are immutable.',                                                                                        N'True'),
            (N'Tuples can be modified after they are created.',                                                                          N'False'),
            (N'A Python list can contain elements of different data types.',                                                             N'True'),
            (N'The value None is the same as 0 in Python.',                                                                              N'False'),
            (N'Keys in a Python dictionary must be unique.',                                                                             N'True'),
            (N'int("3.5") returns 3.',                                                                                                   N'False'),
            (N'The elements of a set can be accessed by their index.',                                                                   N'False'),
            (N'Python variables must be declared with a data type before they are used.',                                                N'False'),
            (N'The expression 5 == 5.0 evaluates to True.',                                                                              N'True'),
            (N'A string can be sliced using the [start:stop] syntax.',                                                                   N'True'),
            (N'Which keyword sends a value back from a function to its caller?',                                                         N'return'),
            (N'What is *args used for in a function definition?',                                                                        N'To accept a variable number of positional arguments'),
            (N'What is **kwargs used for in a function definition?',                                                                     N'To accept a variable number of keyword arguments'),
            (N'What is a lambda in Python?',                                                                                             N'A small anonymous function'),
            (N'Given def f(a, b=2): return a + b, what does f(3) return?',                                                               N'5'),
            (N'Which is the correct way to call a function named greet with the argument "Sara"?',                                       N'greet("Sara")'),
            (N'A variable defined inside a function has which scope?',                                                                   N'Local'),
            (N'Which keyword lets a function modify a variable defined outside it at module level?',                                     N'global'),
            (N'What is a docstring?',                                                                                                    N'A string literal placed first in a function to document it'),
            (N'Given def f(a, b): ..., calling f(b=1, a=2) uses which kind of arguments?',                                               N'Keyword arguments'),
            (N'A function that calls itself is called:',                                                                                 N'Recursive'),
            (N'What is the result of (lambda x: x * 2)(4)?',                                                                             N'8'),
            (N'Which symbol ends the first line (header) of a function definition?',                                                     N':'),
            (N'In def add(a, b): return a + b, the names a and b are called:',                                                           N'Parameters'),
            (N'Which of these is a valid Python function name?',                                                                         N'calculate_total'),
            (N'A function can return multiple values separated by commas, which Python packs into a tuple.',                             N'True'),
            (N'In a function definition, parameters with default values must come before parameters without defaults.',                  N'False'),
            (N'A function must always have at least one parameter.',                                                                     N'False'),
            (N'A function can be passed as an argument to another function.',                                                            N'True'),
            (N'The code inside a function runs when the function is defined.',                                                           N'False'),
            (N'A function can call another function.',                                                                                   N'True'),
            (N'A variable defined inside a function is accessible outside it by default.',                                               N'False'),
            (N'A lambda function can contain multiple statements.',                                                                      N'False'),
            (N'A return statement ends the execution of the function immediately.',                                                      N'True'),
            (N'Python allows defining a function inside another function.',                                                              N'True')
             ;

    INSERT INTO Model_Answer (Question_ID, Choice_ID)
    SELECT q.Question_ID, c.Choice_ID
    FROM @MA v
    JOIN Question q ON q.Question_Text = v.Question_Text AND q.Question_ID > @FirstNewQ
    JOIN Choice   c ON c.Question_ID   = q.Question_ID
                   AND c.Choice_Text   = v.Correct_Choice;

    /* ============================================================
       4. Validation (everything is rolled back if one check fails)
       ============================================================ */
    IF (SELECT COUNT(*) FROM Question WHERE Question_ID > @FirstNewQ) <> (SELECT COUNT(*) FROM @Q)
        THROW 50592, 'Some questions were not inserted: check the course, topic and question type names.', 1;
    IF (SELECT COUNT(*) FROM Choice WHERE Question_ID > @FirstNewQ) <> (SELECT COUNT(*) FROM @Ch)
        THROW 50598, 'Some choices were not inserted: check that every choice text matches a question text.', 1;
    IF (SELECT COUNT(*) FROM Model_Answer WHERE Question_ID > @FirstNewQ) <> (SELECT COUNT(*) FROM @MA)
        THROW 50599, 'Some model answers were not inserted: check that every model answer matches one of its choices.', 1;
    IF EXISTS (SELECT 1 FROM Question q
               WHERE q.Question_ID > @FirstNewQ
                 AND (SELECT COUNT(*) FROM Model_Answer ma WHERE ma.Question_ID = q.Question_ID) <> 1)
        THROW 50595, 'Every question must have exactly one model answer.', 1;
    IF EXISTS (SELECT 1 FROM Question q
               JOIN Question_Type qt ON qt.Type_ID = q.Type_ID
               WHERE q.Question_ID > @FirstNewQ
                 AND (SELECT COUNT(*) FROM Choice c WHERE c.Question_ID = q.Question_ID)
                     <> CASE WHEN qt.Type_Name = N'MCQ' THEN 4 ELSE 2 END)
        THROW 50596, 'Wrong number of choices: an MCQ must have 4 and a True/False question must have 2.', 1;

    COMMIT TRAN;
    DECLARE @Loaded INT = (SELECT COUNT(*) FROM @Q);
    PRINT CONCAT('Seed loaded: ', @Loaded, ' questions.');
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRAN;
    THROW;
END CATCH
GO