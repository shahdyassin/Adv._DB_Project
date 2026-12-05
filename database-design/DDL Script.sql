CREATE DATABASE ITI_Exam_DB;
GO

USE ITI_Exam_DB;
GO

/* 1. ITI */
CREATE TABLE ITI (
    ITI_ID      INT IDENTITY(1,1)  NOT NULL,
    ITI_Name    NVARCHAR(100)      NOT NULL,
    Address     NVARCHAR(200)      NULL,
    CONSTRAINT PK_ITI PRIMARY KEY (ITI_ID),
    CONSTRAINT UQ_ITI_Name UNIQUE (ITI_Name)
);
GO

/* 2. Branch */
CREATE TABLE Branch (
    Branch_ID    INT IDENTITY(1,1) NOT NULL,
    Branch_Name  NVARCHAR(100)     NOT NULL,
    Location     NVARCHAR(200)     NULL,
    ITI_ID       INT               NOT NULL,
    CONSTRAINT PK_Branch PRIMARY KEY (Branch_ID),
    CONSTRAINT UQ_Branch_Name_ITI UNIQUE (ITI_ID, Branch_Name),
    CONSTRAINT FK_Branch_ITI FOREIGN KEY (ITI_ID)
        REFERENCES ITI (ITI_ID)
);
GO

/* 3. Department */
CREATE TABLE Department (
    Dept_ID      INT IDENTITY(1,1) NOT NULL,
    Dept_Name    NVARCHAR(100)     NOT NULL,
    Branch_ID    INT               NOT NULL,
    CONSTRAINT PK_Department PRIMARY KEY (Dept_ID),
    CONSTRAINT UQ_Dept_Name_Branch UNIQUE (Branch_ID, Dept_Name),
    CONSTRAINT FK_Department_Branch FOREIGN KEY (Branch_ID)
        REFERENCES Branch (Branch_ID)
);
GO

/* 4. Question_Type */
CREATE TABLE Question_Type (
    Type_ID      INT IDENTITY(1,1) NOT NULL,
    Type_Name    NVARCHAR(50)      NOT NULL,
    CONSTRAINT PK_Question_Type PRIMARY KEY (Type_ID),
    CONSTRAINT UQ_Question_Type_Name UNIQUE (Type_Name)
);
GO

/* 5. Course */
CREATE TABLE Course (
    Course_ID       INT IDENTITY(1,1) NOT NULL,
    Course_Name     NVARCHAR(100)     NOT NULL,
    Duration_Hours  INT               NULL,
    Dept_ID         INT               NOT NULL, 
    CONSTRAINT PK_Course PRIMARY KEY (Course_ID),
    CONSTRAINT UQ_Course_Name UNIQUE (Course_Name),
    CONSTRAINT CK_Course_Duration CHECK (Duration_Hours IS NULL OR Duration_Hours > 0)
    CONSTRAINT FK_Course_Department FOREIGN KEY (Dept_ID)
        REFERENCES Department (Dept_ID)
);
GO

/* 6. Topic */
CREATE TABLE Topic (
    Topic_ID     INT IDENTITY(1,1) NOT NULL,
    Topic_Name   NVARCHAR(150)     NOT NULL,
    Course_ID    INT               NOT NULL,
    CONSTRAINT PK_Topic PRIMARY KEY (Topic_ID),
    CONSTRAINT UQ_Topic_Name_Course UNIQUE (Course_ID, Topic_Name),
    CONSTRAINT FK_Topic_Course FOREIGN KEY (Course_ID)
        REFERENCES Course (Course_ID)
);
GO

/* 7. Instructor */
CREATE TABLE Instructor (
    Instructor_ID  INT IDENTITY(1,1) NOT NULL,
    F_Name         NVARCHAR(50)      NOT NULL, 
    L_Name         NVARCHAR(50)      NOT NULL,
    Email          NVARCHAR(150)     NOT NULL,
    Dept_ID        INT               NOT NULL,
    CONSTRAINT PK_Instructor PRIMARY KEY (Instructor_ID),
    CONSTRAINT UQ_Instructor_Email UNIQUE (Email),
    CONSTRAINT FK_Instructor_Department FOREIGN KEY (Dept_ID)
        REFERENCES Department (Dept_ID)
);
GO

/* 8. Student */
CREATE TABLE Student (
    Student_ID   INT IDENTITY(1,1) NOT NULL,
    F_Name       NVARCHAR(50)      NOT NULL, 
    L_Name       NVARCHAR(50)      NOT NULL,
    Email        NVARCHAR(150)     NOT NULL,
    Birth_Date   DATE              NULL,
    Dept_ID      INT               NOT NULL,
    CONSTRAINT PK_Student PRIMARY KEY (Student_ID),
    CONSTRAINT UQ_Student_Email UNIQUE (Email),
    CONSTRAINT CK_Student_BirthDate CHECK (Birth_Date IS NULL OR Birth_Date < CAST(GETDATE() AS DATE)),
    CONSTRAINT FK_Student_Department FOREIGN KEY (Dept_ID)
        REFERENCES Department (Dept_ID)
);
GO

/* 9. Question */
CREATE TABLE Question (
    Question_ID    INT IDENTITY(1,1) NOT NULL,
    Question_Text  NVARCHAR(1000)    NOT NULL,
    Type_ID        INT               NOT NULL,
    Topic_ID       INT               NOT NULL,
    Grade          INT               NOT NULL,
    CONSTRAINT PK_Question PRIMARY KEY (Question_ID),
    CONSTRAINT CK_Question_Grade CHECK (Grade > 0), 
    CONSTRAINT FK_Question_Type FOREIGN KEY (Type_ID)
        REFERENCES Question_Type (Type_ID),
    CONSTRAINT FK_Question_Topic FOREIGN KEY (Topic_ID)
        REFERENCES Topic (Topic_ID)
);
GO

/* 10. Choice */
CREATE TABLE Choice (
    Choice_ID     INT IDENTITY(1,1) NOT NULL,
    Choice_Text   NVARCHAR(500)     NOT NULL,
    Question_ID   INT               NOT NULL,
    CONSTRAINT PK_Choice PRIMARY KEY (Choice_ID),
    CONSTRAINT UQ_Choice_Choice_Question UNIQUE (Choice_ID, Question_ID),
    CONSTRAINT FK_Choice_Question FOREIGN KEY (Question_ID)
        REFERENCES Question (Question_ID)
);
GO

/* 11. Model_Answer  (1:1 with Question)
   MCQ / True-False -> Choice_ID points to the correct choice
   Text questions   -> Answer_Text holds the expected answer */
CREATE TABLE Model_Answer (
    Model_Answer_ID  INT IDENTITY(1,1) NOT NULL,
    Question_ID      INT               NOT NULL,
    Choice_ID        INT               NOT NULL, 
    Answer_Text      NVARCHAR(1000)    NULL,
    CONSTRAINT PK_Model_Answer PRIMARY KEY (Model_Answer_ID),
    CONSTRAINT UQ_Model_Answer_Question UNIQUE (Question_ID),
    CONSTRAINT FK_Model_Answer_Question FOREIGN KEY (Question_ID)
        REFERENCES Question (Question_ID),

    -- the correct choice must belong to the SAME question (skipped when Choice_ID is NULL)
    CONSTRAINT FK_Model_Answer_Choice FOREIGN KEY (Choice_ID, Question_ID)
        REFERENCES Choice (Choice_ID, Question_ID),
    CONSTRAINT CK_Model_Answer_HasValue
        CHECK (Choice_ID IS NOT NULL OR Answer_Text IS NOT NULL),
    CONSTRAINT FK_Model_Answer_Choice FOREIGN KEY (Choice_ID, Question_ID)
        REFERENCES Choice (Choice_ID, Question_ID)

);
GO

/* 12. Exam */
CREATE TABLE Exam (
    Exam_ID        INT IDENTITY(1,1) NOT NULL,
    Exam_Date      DATETIME          NOT NULL,
    Duration_Min   INT               NOT NULL,
    Total_Degree   INT               NOT NULL,
    Course_ID      INT               NOT NULL,
    Instructor_ID  INT               NOT NULL,
    CONSTRAINT PK_Exam PRIMARY KEY (Exam_ID),
    CONSTRAINT CK_Exam_Duration CHECK (Duration_Min > 0),
    CONSTRAINT CK_Exam_TotalDegree CHECK (Total_Degree > 0),
    CONSTRAINT FK_Exam_Course FOREIGN KEY (Course_ID)
        REFERENCES Course (Course_ID),
    CONSTRAINT FK_Exam_Instructor FOREIGN KEY (Instructor_ID)
        REFERENCES Instructor (Instructor_ID)
);
GO

/* 13. Instructor_Course  (M:N) */
CREATE TABLE Instructor_Course (
    Instructor_ID  INT NOT NULL,
    Course_ID      INT NOT NULL,
    CONSTRAINT PK_Instructor_Course PRIMARY KEY (Instructor_ID, Course_ID),
    CONSTRAINT FK_InstCourse_Instructor FOREIGN KEY (Instructor_ID)
        REFERENCES Instructor (Instructor_ID) ON DELETE CASCADE,
    CONSTRAINT FK_InstCourse_Course FOREIGN KEY (Course_ID)
        REFERENCES Course (Course_ID) ON DELETE CASCADE
);
GO

/* 14. Student_Course  (M:N) */
CREATE TABLE Student_Course (
    Student_ID   INT  NOT NULL,
    Course_ID    INT  NOT NULL,
    Enroll_Date  DATE NOT NULL CONSTRAINT DF_StudentCourse_Date DEFAULT (CAST(GETDATE() AS DATE)),
    CONSTRAINT PK_Student_Course PRIMARY KEY (Student_ID, Course_ID),
    CONSTRAINT FK_StudCourse_Student FOREIGN KEY (Student_ID)
        REFERENCES Student (Student_ID) ON DELETE CASCADE,
    CONSTRAINT FK_StudCourse_Course FOREIGN KEY (Course_ID)
        REFERENCES Course (Course_ID) ON DELETE CASCADE
);
GO

/* 15. Exam_Question  (M:N) */
CREATE TABLE Exam_Question (
    Exam_ID      INT NOT NULL,
    Question_ID  INT NOT NULL,
    CONSTRAINT PK_Exam_Question PRIMARY KEY (Exam_ID, Question_ID),
    CONSTRAINT FK_ExamQuestion_Exam FOREIGN KEY (Exam_ID)
        REFERENCES Exam (Exam_ID) ON DELETE CASCADE,
    CONSTRAINT FK_ExamQuestion_Question FOREIGN KEY (Question_ID)
        REFERENCES Question (Question_ID)
);
GO

/* 16. Student_Exam */
CREATE TABLE Student_Exam (
    Student_Exam_ID  INT IDENTITY(1,1) NOT NULL,
    Student_ID       INT               NOT NULL,
    Exam_ID          INT               NOT NULL,
    Start_Time       DATETIME          NULL,
    Submit_Time      DATETIME          NULL,
    Total_Score  DECIMAL(5,2) NULL, 
    CONSTRAINT PK_Student_Exam PRIMARY KEY (Student_ID, Exam_ID),
    CONSTRAINT UQ_Student_Exam UNIQUE (Student_ID, Exam_ID),
    CONSTRAINT UQ_StudentExam_ID_Exam UNIQUE (Student_Exam_ID, Exam_ID),

    CONSTRAINT CK_StudentExam_Grade CHECK (Grade IS NULL OR Grade >= 0),
    CONSTRAINT CK_StudentExam_Time
        CHECK (Submit_Time IS NULL OR Start_Time IS NULL OR Submit_Time >= Start_Time),
    CONSTRAINT FK_StudentExam_Student FOREIGN KEY (Student_ID)
        REFERENCES Student (Student_ID),
    CONSTRAINT FK_StudentExam_Exam FOREIGN KEY (Exam_ID)
        REFERENCES Exam (Exam_ID)
);
GO

/* 17. Student_Answer  (weak entity) */
CREATE TABLE Student_Answer (
    Student_ID       INT            NOT NULL,
    Exam_ID          INT            NOT NULL,
    Question_ID      INT            NOT NULL,
    Choice_ID        INT            NULL,
    Answer_Text      NVARCHAR(1000) NULL,
    Is_Correct       BIT            NULL,
    CONSTRAINT PK_Student_Answer PRIMARY KEY (Student_ID, Exam_ID, Question_ID),
    -- the answer belongs to this student's sitting AND that sitting's exam
    CONSTRAINT FK_StudentAnswer_StudentExam FOREIGN KEY (Student_Exam_ID, Exam_ID)
        REFERENCES Student_Exam (Student_Exam_ID, Exam_ID) ON DELETE CASCADE,

    -- the question must be part of that exam
    CONSTRAINT FK_StudentAnswer_ExamQuestion FOREIGN KEY (Exam_ID, Question_ID)
        REFERENCES Exam_Question (Exam_ID, Question_ID),

    -- the chosen option must belong to that question (skipped when Choice_ID is NULL)
    CONSTRAINT FK_StudentAnswer_Choice FOREIGN KEY (Choice_ID, Question_ID)
        REFERENCES Choice (Choice_ID, Question_ID)
);
GO

/* Helpful indexes on foreign keys (SQL Server does not create these) */
CREATE INDEX IX_Branch_ITI          ON Branch (ITI_ID);
CREATE INDEX IX_Department_Branch   ON Department (Branch_ID);
CREATE INDEX IX_Course_Dept         ON Course (Dept_ID);
CREATE INDEX IX_Topic_Course        ON Topic (Course_ID);
CREATE INDEX IX_Instructor_Dept     ON Instructor (Dept_ID);
CREATE INDEX IX_Student_Dept        ON Student (Dept_ID);
CREATE INDEX IX_Question_Type       ON Question (Type_ID);
CREATE INDEX IX_Question_Topic      ON Question (Topic_ID);
CREATE INDEX IX_Choice_Question     ON Choice (Question_ID);
CREATE INDEX IX_ModelAnswer_Choice  ON Model_Answer (Choice_ID);
CREATE INDEX IX_Exam_Course         ON Exam (Course_ID);
CREATE INDEX IX_Exam_Instructor     ON Exam (Instructor_ID);
CREATE INDEX IX_StudentExam_Exam    ON Student_Exam (Exam_ID);
CREATE INDEX IX_StudentAnswer_Q     ON Student_Answer (Question_ID);
GO









/* Optional: remove the 'Text' question type and its questions (only MCQ and True/False are used)
   Run only if you do not need that data.*/

DELETE sa FROM Student_Answer sa
JOIN Question q ON q.Question_ID = sa.Question_ID
JOIN Question_Type qt ON qt.Type_ID = q.Type_ID
WHERE qt.Type_Name = N'Text';

DELETE eq FROM Exam_Question eq
JOIN Question q ON q.Question_ID = eq.Question_ID
JOIN Question_Type qt ON qt.Type_ID = q.Type_ID
WHERE qt.Type_Name = N'Text';

DELETE ma FROM Model_Answer ma
JOIN Question q ON q.Question_ID = ma.Question_ID
JOIN Question_Type qt ON qt.Type_ID = q.Type_ID
WHERE qt.Type_Name = N'Text';

DELETE q FROM Question q
JOIN Question_Type qt ON qt.Type_ID = q.Type_ID
WHERE qt.Type_Name = N'Text';

DELETE FROM Question_Type WHERE Type_Name = N'Text';

GO

