-- ============================================================
-- Sports Academy Management System
-- National University of Technology
-- Course: CS160 - Database Systems | Semester: 2nd | Batch: SE25
-- Instructor: Ms. Saima Yasmeen
-- Members: Manhal Fida (F25608057), Shehla Bibi (F25608069)
-- ============================================================


-- ============================================================
-- SECTION 3: DDL - CREATE TABLE Statements
-- ============================================================

CREATE TABLE Sport (
    SportID    INT IDENTITY(1,1) PRIMARY KEY,
    SportName  VARCHAR(100) NOT NULL,
    Category   VARCHAR(50) NOT NULL
);

CREATE TABLE Coach (
    CoachID        INT IDENTITY(1,1) PRIMARY KEY,
    Name           VARCHAR(100) NOT NULL,
    Specialization VARCHAR(100),
    Salary         DECIMAL(10,2) CHECK (Salary > 0),
    HireDate       DATE NOT NULL
);

CREATE TABLE Facility (
    FacilityID INT IDENTITY(1,1) PRIMARY KEY,
    Name       VARCHAR(100) NOT NULL,
    Type       VARCHAR(50),
    Capacity   INT CHECK (Capacity > 0)
);

CREATE TABLE Member (
    MemberID   INT IDENTITY(1,1) PRIMARY KEY,
    Name       VARCHAR(100) NOT NULL,
    DOB        DATE NOT NULL,
    Gender     CHAR(1) CHECK (Gender IN ('M','F')),
    Phone      VARCHAR(15) UNIQUE,
    JoinDate   DATE DEFAULT GETDATE(),
    MemberType VARCHAR(10) CHECK (MemberType IN ('Junior','Senior'))
);

CREATE TABLE Team (
    TeamID   INT IDENTITY(1,1) PRIMARY KEY,
    TeamName VARCHAR(100) NOT NULL,
    SportID  INT NOT NULL,
    CoachID  INT NOT NULL,
    FOREIGN KEY (SportID) REFERENCES Sport(SportID) ON DELETE CASCADE,
    FOREIGN KEY (CoachID) REFERENCES Coach(CoachID) ON DELETE NO ACTION
);

CREATE TABLE Session (
    SessionID   INT IDENTITY(1,1) PRIMARY KEY,
    TeamID      INT NOT NULL,
    FacilityID  INT NOT NULL,
    SessionDate DATE NOT NULL,
    SessionTime TIME NOT NULL,
    Duration    INT CHECK (Duration > 0),
    FOREIGN KEY (TeamID)     REFERENCES Team(TeamID) ON DELETE CASCADE,
    FOREIGN KEY (FacilityID) REFERENCES Facility(FacilityID) ON DELETE NO ACTION
);

CREATE TABLE Enrollment (
    EnrollmentID INT IDENTITY(1,1) PRIMARY KEY,
    MemberID     INT NOT NULL,
    TeamID       INT NOT NULL,
    EnrollDate   DATE DEFAULT GETDATE(),
    FOREIGN KEY (MemberID) REFERENCES Member(MemberID) ON DELETE CASCADE,
    FOREIGN KEY (TeamID)   REFERENCES Team(TeamID)   ON DELETE NO ACTION
);

CREATE TABLE Payment (
    PaymentID   INT IDENTITY(1,1) PRIMARY KEY,
    MemberID    INT NOT NULL,
    Amount      DECIMAL(10,2) CHECK (Amount > 0),
    PaymentDate DATE,
    Status      VARCHAR(10) CHECK (Status IN ('Paid','Pending','Overdue')),
    FOREIGN KEY (MemberID) REFERENCES Member(MemberID) ON DELETE CASCADE
);

CREATE TABLE Tournament (
    TournamentID INT IDENTITY(1,1) PRIMARY KEY,
    Name         VARCHAR(100) NOT NULL,
    SportID      INT NOT NULL,
    StartDate    DATE,
    EndDate      DATE,
    FOREIGN KEY (SportID) REFERENCES Sport(SportID) ON DELETE NO ACTION
);


-- ============================================================
-- SECTION 4: Sample Data Population - INSERT Statements
-- ============================================================

INSERT INTO Sport VALUES ('Cricket','Outdoor');
INSERT INTO Sport VALUES ('Football','Outdoor');
INSERT INTO Sport VALUES ('Badminton','Indoor');
INSERT INTO Sport VALUES ('Basketball','Indoor');
INSERT INTO Sport VALUES ('Swimming','Aquatic');

INSERT INTO Coach VALUES ('Ali Raza','Cricket',55000,'2020-01-15');
INSERT INTO Coach VALUES ('Sara Naz','Football',50000,'2019-06-01');
INSERT INTO Coach VALUES ('Usman Tariq','Badminton',45000,'2021-03-10');
INSERT INTO Coach VALUES ('Hina Malik','Basketball',48000,'2022-07-20');
INSERT INTO Coach VALUES ('Bilal Khan','Swimming',52000,'2018-11-05');

INSERT INTO Member VALUES ('Ahmed Malik','2005-03-12','M','03001234567','2024-01-10','Junior');
INSERT INTO Member VALUES ('Zara Shah','2008-07-22','F','03009876543','2024-02-15','Junior');
INSERT INTO Member VALUES ('Hamza Qureshi','1998-11-05','M','03111234567','2023-09-01','Senior');
INSERT INTO Member VALUES ('Fatima Iqbal','2000-04-18','F','03121234567','2023-08-20','Senior');
INSERT INTO Member VALUES ('Tariq Mehmood','2007-01-30','M','03131234567','2024-03-05','Junior');
-- (and more rows for all tables...)


-- ============================================================
-- SECTION 5.1: Multi-Table Relational Joins
-- ============================================================

-- Query 1: Members with their enrolled team, coach, and sport (5-table JOIN)
SELECT m.Name AS MemberName, t.TeamName, c.Name AS CoachName, s.SportName
FROM Member m
JOIN Enrollment e ON m.MemberID = e.MemberID
JOIN Team t       ON e.TeamID   = t.TeamID
JOIN Coach c      ON t.CoachID  = c.CoachID
JOIN Sport s      ON t.SportID  = s.SportID;

-- Query 2: Training sessions with facility and team details (3-table JOIN)
SELECT t.TeamName, f.Name AS Facility, s.SessionDate, s.SessionTime, s.Duration
FROM Session s
JOIN Team t     ON s.TeamID     = t.TeamID
JOIN Facility f ON s.FacilityID = f.FacilityID;


-- ============================================================
-- SECTION 5.2: Data Aggregation & Analysis
-- ============================================================

-- Query 3: Total revenue and payment count per sport (GROUP BY + HAVING + SUM + COUNT)
SELECT sp.SportName, COUNT(p.PaymentID) AS TotalPayments, SUM(p.Amount) AS TotalRevenue
FROM Payment p
JOIN Member m     ON p.MemberID  = m.MemberID
JOIN Enrollment e ON m.MemberID  = e.MemberID
JOIN Team t       ON e.TeamID    = t.TeamID
JOIN Sport sp     ON t.SportID   = sp.SportID
GROUP BY sp.SportName
HAVING SUM(p.Amount) > 5000;

-- Query 4: Number of members per team (COUNT + GROUP BY + HAVING)
SELECT t.TeamName, COUNT(e.MemberID) AS TotalMembers
FROM Team t
JOIN Enrollment e ON t.TeamID = e.TeamID
GROUP BY t.TeamName
HAVING COUNT(e.MemberID) >= 2;


-- ============================================================
-- SECTION 5.3: Nested Subqueries
-- ============================================================

-- Query 5: Members who have never made a paid payment (Subquery with NOT IN)
SELECT Name
FROM Member
WHERE MemberID NOT IN (
    SELECT MemberID FROM Payment WHERE Status = 'Paid'
);

-- Query 6: Coaches who have at least one team assigned (Correlated subquery with EXISTS)
SELECT Name
FROM Coach c
WHERE EXISTS (
    SELECT 1 FROM Team t WHERE t.CoachID = c.CoachID
);


-- ============================================================
-- SECTION 5.4: Relational Database Views
-- ============================================================

-- View 1: ActiveEnrollments
CREATE VIEW ActiveEnrollments AS
SELECT m.Name AS MemberName, t.TeamName, s.SportName, e.EnrollDate
FROM Member m
JOIN Enrollment e ON m.MemberID = e.MemberID
JOIN Team t       ON e.TeamID   = t.TeamID
JOIN Sport s      ON t.SportID  = s.SportID;

-- View 2: PaymentDashboard
CREATE VIEW PaymentDashboard AS
SELECT m.Name AS MemberName, p.Amount, p.PaymentDate, p.Status
FROM Member m
JOIN Payment p ON m.MemberID = p.MemberID;


-- ============================================================
-- SECTION 5.5: Automated Trigger
-- ============================================================

-- Trigger: trg_CheckOverdue - Auto-marks pending payments as Overdue
CREATE TRIGGER trg_CheckOverdue
ON Payment
AFTER INSERT, UPDATE
AS
BEGIN
    UPDATE Payment
    SET    Status = 'Overdue'
    WHERE  Status      = 'Pending'
    AND    PaymentDate < GETDATE()
    AND    PaymentID IN (SELECT PaymentID FROM inserted);
END;
