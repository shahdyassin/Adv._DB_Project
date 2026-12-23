<div align="center">

<img src="docs/images/banner.png" alt="ITI Exam System" width="100%" />

<br />

![SQL Server](https://img.shields.io/badge/SQL%20Server-2022-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)
![ASP.NET Core](https://img.shields.io/badge/ASP.NET%20Core-8-512BD4?style=for-the-badge&logo=dotnet&logoColor=white)
![T-SQL](https://img.shields.io/badge/T--SQL-72%20procedures-15171C?style=for-the-badge)
![Report Builder](https://img.shields.io/badge/Report%20Builder-6%20reports-C8202F?style=for-the-badge)
![Tests](https://img.shields.io/badge/automated%20checks-43%2F43%20passing-1B7A4B?style=for-the-badge)

**An online examination platform where the database does the thinking.**
Instructors describe an exam, the system draws it at random, students sit it against a live timer, and the grade is ready the moment they submit.

[Overview](#overview) ·
[Screenshots](#screenshots) ·
[How an exam works](#how-an-exam-works) ·
[Database](#database) ·
[Reports](#reports) ·
[Getting started](#getting-started) ·
[Team](#team)

</div>

---

## Overview

ITI has branches, each branch has departments, each department teaches courses, and every course needs exams.
**ITI Exam System** covers the whole path: a question bank of MCQ and True/False questions, random exam generation, a web application for students and instructors, automatic grading against model answers, and six printable reports.

It was built as the **Advanced Database** project at the Information Technology Institute (ITI) by a team of five.

### Highlights

| | |
|---|---|
| **Random exams on demand** | The instructor picks a course and how many MCQ and True/False questions. The system draws them at random and works out the total degree. |
| **Timed student exams** | A live countdown, a question map, answers kept after a page refresh, and automatic submission when time ends. |
| **Instant grading** | Answers are compared with the model answers inside the database. The student sees a percentage and a pass or fail result. |
| **Two roles, one sign-in** | Type your name and the system knows whether you are a student or an instructor, and shows only the pages that fit your role. |
| **Instructor results** | Every enrolled student with state, score, percentage and result, for every exam the instructor created. |
| **Six Report Builder reports** | Students, grades, courses, topics, exam papers and student answer sheets, each driven by its own stored procedure. |

---

## Screenshots

### Web application

<table>
  <tr>
    <td width="50%"><img src="docs/images/ui-login.png" alt="Sign in" /><br /><sub><b>Sign in.</b> One field: your name.</sub></td>
    <td width="50%"><img src="docs/images/ui-instructor-dashboard.png" alt="Instructor dashboard" /><br /><sub><b>Instructor home.</b> Exams, courses and enrolled students with their grades.</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/images/ui-create-exam.png" alt="Create an exam" /><br /><sub><b>Create an exam.</b> Pick a course, choose how many MCQ and True/False questions.</sub></td>
    <td width="50%"><img src="docs/images/ui-take-exam.png" alt="Taking an exam" /><br /><sub><b>Taking an exam.</b> Live timer, progress bar and question map.</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/images/ui-result.png" alt="Student result" /><br /><sub><b>Student result.</b> Percentage, score and pass mark.</sub></td>
    <td width="50%"><img src="docs/images/ui-exam-results.png" alt="Exam results for the instructor" /><br /><sub><b>Exam results.</b> State, score and result for every student.</sub></td>
  </tr>
</table>

### Reports

<img src="docs/images/reports.png" alt="The six reports" width="100%" />

---

## How an exam works

```mermaid
flowchart LR
    A["Instructor picks a course<br/>and the question counts"] --> B["sp_Exam_Generate<br/>random draw, total degree"]
    B --> C["Exam number"]
    C --> D["Student opens the exam<br/>sp_Exam_GetQuestions"]
    D --> E["Answers with a live timer"]
    E --> F["sp_Exam_SubmitAnswers<br/>one transaction"]
    F --> G["sp_Exam_Correct<br/>compare with model answers"]
    G --> H["Percentage and<br/>pass or fail"]
```

The rules live in the database, so every client gets the same behaviour:

- **The correct answer never leaves the database** until grading.
- **Enrollment and the exam window are checked** before the questions are returned.
- **A student can submit once.** A second submit is rejected, and unanswered questions count as wrong.
- **Grading is repeatable.** Running it twice gives the same score.
- **Used questions are protected.** A question that is part of an exam cannot have its grade or model answer changed.

## Architecture

The system has three layers, and the database owns the rules. The web application only collects input, calls a stored procedure, and shows what comes back.

```mermaid
flowchart TB
    U["Browser<br/>student or instructor"]
    subgraph Web["ASP.NET Core 8 MVC web application"]
        V["Views<br/>Razor pages, CSS, timer script"]
        C["Controllers<br/>Account, Exam, Instructor"]
        M["Models and ViewModels"]
        A["Cookie sign-in<br/>role: Student or Instructor"]
        D["Repository layer<br/>Dapper and ADO.NET"]
    end
    subgraph DB["SQL Server: ITI_Exam_DB"]
        P["72 stored procedures<br/>68 CRUD and 4 exam engine"]
        T[("17 tables and a grade view")]
    end
    RB["Report Builder<br/>6 reports"] --> RP["6 report procedures"] --> T
    U --> V --> C
    C --> A
    C --> M
    C --> D --> P --> T
```

| Layer | Where | What it does |
|---|---|---|
| **Views** | `Views/`, `wwwroot/` | Razor pages for sign in, the exam, results and the instructor screens. The timer, progress bar and answer autosave are a small script. |
| **Controllers** | `Controllers/` | `Account` signs users in by name, `Exam` serves the student flow, `Instructor` serves exam creation, students and results. |
| **Models** | `Models/` | `DbModels` are the rows the procedures return. `ViewModels` are what each page needs. |
| **Repository** | `DAL/ExamRepository.cs` | The only class that talks to the database. Every method is one stored procedure call. |
| **Database** | SQL Server | Validation, random selection, grading and error messages. |

### One request, end to end

```mermaid
sequenceDiagram
    participant S as Student browser
    participant C as Exam controller
    participant R as Repository
    participant DB as SQL Server
    S->>C: Open the exam with its number
    C->>R: Get the questions
    R->>DB: sp_Exam_GetQuestions
    DB-->>R: Questions and choices, no answers
    C-->>S: Exam page with a live timer
    S->>C: Submit the answers
    C->>R: Submit, then correct
    R->>DB: sp_Exam_SubmitAnswers
    R->>DB: sp_Exam_Correct
    DB-->>C: Score and total degree
    C-->>S: Result page with the percentage
```

### Design decisions

- **No SQL in the web application.** Every read and write is a stored procedure, and one table-valued parameter (`dbo.AnswerList`) carries all of a student's answers in one call.
- **The signed-in user, not the URL, says who you are.** The student ID comes from the sign-in cookie, so one student cannot open an exam as another.
- **Role checks on every page.** Instructor pages reject students, and an instructor can only open exams he created.
- **Readable errors.** The procedures raise numbered errors with plain messages, and the pages show them as they are.
- **The exam window is enforced in the database.** The countdown on the page matches the closing time the procedures check.

### Web project layout

```
ExamSystem.Web/
├── Controllers/     Account, Exam (student), Instructor
├── Models/          DbModels (procedure rows), ViewModels (page data)
├── DAL/             ExamRepository: every stored procedure call
├── Views/           Account, Exam, Instructor, shared layout
├── wwwroot/         site.css, exam.js (timer, progress, autosave)
├── Program.cs       services, sign-in cookie, routing
└── appsettings.json connection string
```

---

## Database

```mermaid
erDiagram
    ITI ||--o{ BRANCH : has
    BRANCH ||--o{ DEPARTMENT : has
    DEPARTMENT ||--o{ COURSE : offers
    DEPARTMENT ||--o{ INSTRUCTOR : employs
    DEPARTMENT ||--o{ STUDENT : enrolls
    COURSE ||--o{ TOPIC : contains
    TOPIC ||--o{ QUESTION : groups
    QUESTION_TYPE ||--o{ QUESTION : classifies
    QUESTION ||--|{ CHOICE : offers
    QUESTION ||--|| MODEL_ANSWER : "has one"
    CHOICE ||--o| MODEL_ANSWER : "marked correct by"
    COURSE ||--o{ EXAM : "is examined by"
    INSTRUCTOR ||--o{ EXAM : creates
    EXAM ||--|{ EXAM_QUESTION : includes
    QUESTION ||--o{ EXAM_QUESTION : "appears in"
    STUDENT ||--o{ STUDENT_EXAM : sits
    EXAM ||--o{ STUDENT_EXAM : "is sat as"
    STUDENT_EXAM ||--o{ STUDENT_ANSWER : records
    INSTRUCTOR }o--o{ COURSE : teaches
    STUDENT }o--o{ COURSE : "enrolled in"
```

| | |
|---|---|
| **Tables** | 17, with primary keys, foreign keys, UNIQUE and CHECK constraints on every table. A data dictionary documents each column. |
| **Stored procedures** | 72: select, insert, update and delete for all 17 tables, plus the four exam procedures. Each validates its input and raises a numbered error with a readable message. |
| **View** | `vw_Student_Grade` turns scores into Pass, Fail or Not corrected. |
| **Question bank** | 307 questions across 6 courses, at least 50 per course. Every MCQ has 4 choices, every True/False has 2, and every question has exactly one model answer. |
| **Seed data** | Branches, departments, courses, topics, instructors, students, exams and finished attempts, so every screen and report has something to show. |
| **Backup** | A full backup of the database is provided for a one-step restore. |

---

## Database Design

### Entity Relationship Diagram (ERD)

The ERD illustrates the database entities, their attributes, primary keys, foreign keys, and relationships.

<p align="center">
  <img src="docs/images/Last_Version_ERD.png" alt="ITI Exam System ERD" width="100%" />
</p>

### Database Mapping

The following diagram show the mapping of the ERD into relational tables, including primary keys and foreign key relationships.

<p align="center">
  <img src="docs/images/Last_Version_Mapping.png" alt="Database Mapping - Part 1" width="100%" />
</p>

---

## Web application

| | Student | Instructor |
|---|---|---|
| **Sign in** | Name | Name |
| **Start** | Types the exam number | Opens *My exams and students* |
| **Main page** | Timed exam with question map | Exams, courses and enrolled students with grades |
| **Create exams** | Not available | From his own courses only |
| **Results** | Own percentage after submitting | Every student of every exam he created |
| **Cannot** | Open instructor pages | Take an exam, or see another instructor's exams |

Built with **ASP.NET Core 8 MVC**, a repository layer on **Dapper and ADO.NET**, and a cookie that remembers who signed in. Sign-in uses names only, with no passwords, which keeps the demo light.

---

## Reports

Each report is delivered as a Report Builder file (`.rdl`), a PDF export, and the stored procedure behind it.

| Report | Parameter |
|---|---|
| Students by Department | Department |
| Student Grades | Student |
| Instructor Courses | Instructor |
| Course Topics | Course |
| Exam Questions (free-form layout) | Exam |
| Student Exam Answers | Exam and student |

---

## Quality

- **43 automated checks** exercise the exam engine inside a transaction that is rolled back, so the database stays clean. They cover generation, enrollment and time-window errors, answer validation, grading, repeated grading, and the question bank itself.
- **Pull requests with review.** Every member's work was reviewed before it was merged, and the reviews caught real problems: hard-coded IDs, exam totals that did not match their questions, and reports that ignored their parameters.
- **Clean-database run.** The full set of scripts runs from an empty database in a fixed order.

---

## Getting started

### Requirements

- SQL Server 2019 or later, and SQL Server Management Studio
- .NET 8 SDK
- Report Builder, only if you want to open the reports

### 1. Set up the database

**Option A: restore the backup (fastest).** Restore the provided `.bak` file as `ITI_Exam_DB`, overwriting any existing copy.

**Option B: run the scripts in this order.**

1. DDL script
2. Seed data: ITI, branches, departments, question types
3. Seed data: courses, topics, students
4. CRUD procedures and seed data for instructors, assignments and enrollments
5. CRUD procedures for questions, choices and model answers
6. Question bank seeds (both files)
7. Exam engine procedures
8. CRUD procedures and seed data for exams and student answers
9. Grade view

### 2. Run the web application

Set the connection string in `appsettings.json`:

```json
"ConnectionStrings": {
  "Default": "Server=.;Database=ITI_Exam_DB;Trusted_Connection=True;TrustServerCertificate=True"
}
```

```bash
dotnet run
```

Open the address printed in the console.

### 3. Try it

1. Sign in as an instructor, for example **Ahmed Hassan**, and choose **Create an exam**. Pick *SQL Server*, then 5 MCQ and 3 True/False questions, and leave the start time empty to open the exam now.
2. Copy the exam number, sign out, and sign in as a student enrolled in that course, for example **Omar Khaled**.
3. Enter the exam number, answer the questions, and submit to see the percentage.
4. Sign back in as the instructor and open **See results**.

> The seeded exams have dates in the past, so students cannot open them. Create a fresh exam as shown above.

---

## Team

Five members, each owning a slice of the database, and one of them owning the web application.

| Member | Responsibility |
|---|---|
| **Hanaa** | ERD, mapping and DDL script. Procedures for ITI, Branch, Department and Question Type. Grade view, seed data and database backup. |
| **Somaya** | Procedures for Question, Choice and Model Answer. The four exam procedures: generate, get questions, submit and correct. The 300-question bank and the automated test script. |
| **Mostafa** | Procedures for Exam, Exam Question, Student Exam and Student Answer. The database dictionary and seed data. |
| **Malak** | Procedures for Student, Course and Topic. The six Report Builder reports with their `.rdl`, PDF and SQL files. |
| **[Shahd](https://github.com/shahdyassin)** | Procedures for Instructor, Instructor Course and Student Course. The web application, integration, review and testing, and the final presentation. |

Tasks were planned and tracked in **Jira**, and the code was shared through **GitHub** branches and pull requests.

---

<div align="center">

Built at the **Information Technology Institute (ITI)** · Advanced Database

</div>
