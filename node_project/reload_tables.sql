DROP TABLE SessionReview;
DROP TABLE MeetingSession;
DROP TABLE HasDetails;
DROP TABLE PairingDetails;
DROP TABLE PostalAddress;
DROP TABLE AddressPostalCodes;
DROP TABLE Learns;
DROP TABLE Teaches;
DROP TABLE Skills;
DROP TABLE Paired;
DROP TABLE Learner;
DROP TABLE Teacher;
DROP TABLE Certificate;
DROP TABLE Speaks;
DROP TABLE Languages;
DROP TABLE IsAvailable;
DROP TABLE Availability;
DROP TABLE Users;
DROP TABLE ContactNames;


-- ContactName(PhoneContact: integer, Name : varchar)
CREATE TABLE ContactNames
(
  PhoneContact integer PRIMARY KEY,
  Name         varchar(30)
);


CREATE TABLE Users
(
  UserID       integer PRIMARY KEY,
  Name varchar(30),
  PhoneContact integer,
  FOREIGN KEY (PhoneContact) REFERENCES ContactNames(PhoneContact)
    ON DELETE CASCADE
    -- ON UPDATE CASCADE
);
-- Cascade used for both delete and update since we want to keep user data consistent across split tables.


-- Availability(AvailableTime: integer, Timezone: char[3], AvailableDay: char[3], SlotStatus: varchar)
CREATE TABLE Availability (
    AvailableSlot  INTEGER,          -- e.g., 0, 1, 2 for time slots
    AvailableDay   CHAR(3),          -- e.g., 'Mon', 'Tue', 'Wed'
    Timezone       CHAR(3),          -- e.g., 'PST', 'EST'
    SlotStatus     VARCHAR2(20),
    PRIMARY KEY (AvailableSlot, AvailableDay, Timezone)
);
-- IsAvailable(AvailableTime: integer, Timezone: char[3], AvailableDate: Date, UserID: integer)
CREATE TABLE IsAvailable (
    AvailableSlot  INTEGER,
    AvailableDay   CHAR(3),
    Timezone       CHAR(3),
    UserID         INTEGER,
    PRIMARY KEY (AvailableSlot, AvailableDay, Timezone, UserID),
    FOREIGN KEY (AvailableSlot, AvailableDay, Timezone)
        REFERENCES Availability (AvailableSlot, AvailableDay, Timezone)
        ON DELETE CASCADE,
    FOREIGN KEY (UserID) 
        REFERENCES Users(UserID)
        ON DELETE CASCADE
);

-- Delete and update cascades here to keep relationships table consistent


-- Language (LanguageName: varchar)
CREATE TABLE Languages
(
  languageName  varchar(255) PRIMARY KEY
);


-- Speaks(LanguageName: varchar, UserID: integer)
-- Requires assertion for many to many.
CREATE TABLE Speaks
(
  languageName varchar(255),
  UserID     integer,
  PRIMARY KEY (languageName, UserID),
  FOREIGN KEY (languageName) REFERENCES Languages (languageName)
    ON DELETE CASCADE,
    --ON UPDATE CASCADE,
  FOREIGN KEY (UserID) REFERENCES Users (UserID)
    ON DELETE CASCADE
    --ON UPDATE CASCADE
);


-- Certificate(CertificateID: integer, Title: varchar IssuedDate: DT, UserID: integer)
CREATE TABLE Certificate
(
  CertificateID integer PRIMARY KEY,
  Title         varchar(255),
  IssuedDate    DATE,
  UserID        integer NOT NULL,
  FOREIGN KEY (UserID) REFERENCES Users (UserID)
    ON DELETE CASCADE
    -- ON UPDATE CASCADE
);
-- Update cascade to keep certificate link consistent, delete cascade since certificate must be related to a user to exist


-- Teacher(UserID: integer)
CREATE TABLE Teacher
(
  UserID integer PRIMARY KEY,
  FOREIGN KEY (UserID) REFERENCES Users (UserID)
    ON DELETE CASCADE
    --ON UPDATE CASCADE
);
--Delete and update cascade to maintain consistency in IsA relationship


-- Learner(UserID: integer)
CREATE TABLE Learner
(
  UserID integer PRIMARY KEY,
  FOREIGN KEY (UserID) REFERENCES Users (UserID)
    ON DELETE CASCADE
    --ON UPDATE CASCADE
);
-- Delete and update cascade to maintain consistency in IsA relationship


-- Paired(TUserID: integer, LUserID: integer)
CREATE TABLE Paired
(
  TUserID integer,
  LUserID integer,
  PRIMARY KEY (TUserID, LUserID),
  FOREIGN KEY (TUserID) REFERENCES Teacher (UserID)
    ON DELETE CASCADE,
    --ON UPDATE CASCADE,
  FOREIGN KEY (LUserID) REFERENCES Learner (UserID)
    ON DELETE CASCADE
    --ON UPDATE CASCADE
);
-- Update cascade to keep pairing information updated, delete cascade as we do not want null relationships


-- Skills(SkillName: varchar, Description: varchar Category: varchar)
CREATE TABLE Skills
(
  SkillName   varchar(255) PRIMARY KEY,
  Description varchar(1024),
  Category    varchar(255)
);


-- Teaches(UserID: integer, TeachingProficiency: integer, SkillName: varchar)
CREATE TABLE Teaches
(
  UserID              integer,
  TeachingProficiency integer,
  SkillName           varchar(255),
  PRIMARY KEY (UserID, SkillName),
  FOREIGN KEY (UserID) REFERENCES Teacher (UserID)
    ON DELETE CASCADE,
    --ON UPDATE CASCADE,
  FOREIGN KEY (SkillName) REFERENCES Skills (SkillName)
    ON DELETE CASCADE
    --ON UPDATE CASCADE
);


-- Learns(UserID: integer, DesiredProficiency: integer, SkillName: varchar)
CREATE TABLE Learns
(
  UserID             integer,
  DesiredProficiency integer,
  SkillName          varchar(255),
  PRIMARY KEY (UserID, SkillName),
  FOREIGN KEY (UserID) REFERENCES Learner (UserID)
    ON DELETE CASCADE,
    --ON UPDATE CASCADE,
  FOREIGN KEY (SkillName) REFERENCES Skills (SkillName)
    ON DELETE CASCADE
    --ON UPDATE CASCADE
);
-- Update cascade to keep learns information updated, delete cascade as we do not want null relationships
 
 
-- AddressPostalCodes(Address: varchar, PostalCode: char[6])
CREATE TABLE AddressPostalCodes
(
  Address    varchar(255) PRIMARY KEY,
  PostalCode char(6)
);


-- PostalAddress(LocationName: varchar, Address: varchar)
CREATE TABLE PostalAddress
(
  LocationName varchar(255) PRIMARY KEY,
  Address      varchar(255),
  FOREIGN KEY (Address) REFERENCES AddressPostalCodes (Address)
    ON DELETE CASCADE
    -- ON UPDATE CASCADE
);
-- Cascade used for both delete and update since we want to keep pairing data consistent across split tables.

 
-- PairingDetails(MeetingID: integer, MeetingTime: DT, LocationName: varchar)
CREATE TABLE PairingDetails
(
  MeetingID    integer PRIMARY KEY,
  MeetingTime  DATE,
  LocationName varchar(255),
  FOREIGN KEY (LocationName) REFERENCES PostalAddress (LocationName)
    ON DELETE CASCADE
    --ON UPDATE CASCADE
);
-- Cascade used for both delete and update since we want to keep pairing data consistent across split tables.


-- HasDetails(MeetingID: integer, TUserID: integer, LUserID: integer)
CREATE TABLE HasDetails
(
  MeetingID integer,
  TUserID   integer,
  LUserID   integer,
  PRIMARY KEY (MeetingID, TUserID, LUserID),
  FOREIGN KEY (MeetingID) REFERENCES PairingDetails (MeetingID)
    ON DELETE CASCADE,
    --ON UPDATE CASCADE,
  FOREIGN KEY (TUserID, LUserID) REFERENCES Paired (TUserID, LUserID)
    ON DELETE CASCADE
    --ON UPDATE CASCADE
);


-- MeetingSession(SessionID: integer, MeetingID: integer)
CREATE TABLE MeetingSession
(
  SessionID integer,
  MeetingID integer,
  PRIMARY KEY (SessionID, MeetingID),
  FOREIGN KEY (MeetingID) REFERENCES PairingDetails (MeetingID)
    ON DELETE CASCADE
);
-- Cascade delete since MeetingSession is a weak entity of PairingDetails


-- SessionReview(ReviewID: integer, Rating: integer, Comment: varchar, SessionID: integer)
-- SessionID NOT NULL
-- SessionID UNIQUE
CREATE TABLE SessionReview
(
  ReviewID  integer PRIMARY KEY,
  Rating    integer,
  SessionComment   varchar(1024),
  SessionID integer NOT NULL UNIQUE,
  MeetingID integer NOT NULL UNIQUE,
  FOREIGN KEY (SessionID, MeetingID) REFERENCES MeetingSession (SessionID, MeetingID)
    ON DELETE CASCADE
    -- ON UPDATE CASCADE
);
-- Cascade used for both delete and update as SessionReview must be related to a MeetingSession to exist


-- 5 ContactNames
INSERT INTO ContactNames (PhoneContact, Name)
VALUES (6041111111, 'Alice');
INSERT INTO ContactNames (PhoneContact, Name)
VALUES (6042222222, 'Bob');
INSERT INTO ContactNames (PhoneContact, Name)
VALUES (6043333333, 'Candice');
INSERT INTO ContactNames (PhoneContact, Name)
VALUES (6044444444, 'Dave');
INSERT INTO ContactNames (PhoneContact, Name)
VALUES (6045555555, 'Eliza');


-- 5 Users
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (1, 'Jack', 6041111111);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (2, 'Rob', 6042222222);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (3, 'Alisa', 6043333333);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (4,'Becky', 6044444444);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (5, 'Stacy', 6045555555);

-- 5 Languages
INSERT INTO Languages (LanguageName) 
VALUES ('english'); 
INSERT INTO Languages (LanguageName) 
VALUES ('french'); 
INSERT INTO Languages (LanguageName) 
VALUES ('spanish'); 
INSERT INTO Languages (LanguageName) 
VALUES ('hindi'); 
INSERT INTO Languages (LanguageName) 
VALUES ('russian');
INSERT INTO Languages (LanguageName) 
VALUES ('japanese');
INSERT INTO Languages (LanguageName) 
VALUES ('mandarin');

-- 5 Speaks
-- INSERT INTO Speaks (languageName, UserID)
-- VALUES ('english', 1);
-- INSERT INTO Speaks (languageName, UserID)
-- VALUES ('english', 2);
-- INSERT INTO Speaks (languageName, UserID)
-- VALUES ('french', 2);
-- INSERT INTO Speaks (languageName, UserID)
-- VALUES ('spanish', 3);
-- INSERT INTO Speaks (languageName, UserID)
-- VALUES ('hindi', 4);
-- INSERT INTO Speaks (languageName, UserID)
-- VALUES ('russian', 5);




-- 5 Certificates
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (1, 'certificate 1', TO_DATE('JUN-01-2025', 'MON-DD-YYYY'), 1);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (2, 'certificate 2', TO_DATE('JUN-01-2025', 'MON-DD-YYYY'), 2);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (3, 'certificate 3', TO_DATE('JUN-01-2025', 'MON-DD-YYYY'), 3);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (4, 'certificate 4', TO_DATE('JUN-01-2025', 'MON-DD-YYYY'), 4);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (5, 'certificate 5', TO_DATE('JUN-01-2025', 'MON-DD-YYYY'), 5);

-- 5 Teachers
INSERT INTO Teacher (UserID)
VALUES (1);
INSERT INTO Teacher (UserID)
VALUES (2);
INSERT INTO Teacher (UserID)
VALUES (3);
INSERT INTO Teacher (UserID)
VALUES (4);
INSERT INTO Teacher (UserID)
VALUES (5);

-- 5 Learners
INSERT INTO Learner (UserID)
VALUES (1);
INSERT INTO Learner (UserID)
VALUES (2);
INSERT INTO Learner (UserID)
VALUES (3);
INSERT INTO Learner (UserID)
VALUES (4);
INSERT INTO Learner (UserID)
VALUES (5);

-- 5 Paired
INSERT INTO Paired (TUserID, LUserID)
VALUES (1, 2);
INSERT INTO Paired (TUserID, LUserID)
VALUES (2, 3);
INSERT INTO Paired (TUserID, LUserID)
VALUES (3, 4);
INSERT INTO Paired (TUserID, LUserID)
VALUES (4, 5);
INSERT INTO Paired (TUserID, LUserID)
VALUES (5, 1);

-- 5 Skills
INSERT INTO Skills (SkillName, Description, Category)
VALUES ('violin', 'learn to play violin', 'music');
INSERT INTO Skills (SkillName, Description, Category)
VALUES ('piano', 'learn to play piano', 'music');
INSERT INTO Skills (SkillName, Description, Category)
VALUES ('calculus', 'limits and integrals and stuff', 'math');
INSERT INTO Skills (SkillName, Description, Category)
VALUES ('biology', 'learn about the study of life!', 'science');
INSERT INTO Skills (SkillName, Description, Category)
VALUES ('racket', 'the worst programming language', 'math');

-- 5 Teaches
INSERT INTO Teaches (UserID, TeachingProficiency, SkillName)
VALUES (1, 5, 'violin');
INSERT INTO Teaches (UserID, TeachingProficiency, SkillName)
VALUES (2, 4, 'piano');
INSERT INTO Teaches (UserID, TeachingProficiency, SkillName)
VALUES (3, 3, 'calculus');
INSERT INTO Teaches (UserID, TeachingProficiency, SkillName)
VALUES (4, 2, 'biology');
INSERT INTO Teaches (UserID, TeachingProficiency, SkillName)
VALUES (5, 4, 'racket');

-- 5 Learns
INSERT INTO Learns(UserID, DesiredProficiency, SkillName)
VALUES (1, 4, 'piano');
INSERT INTO Learns(UserID, DesiredProficiency, SkillName)
VALUES (2, 3, 'calculus');
INSERT INTO Learns(UserID, DesiredProficiency, SkillName)
VALUES (3, 2, 'biology');
INSERT INTO Learns(UserID, DesiredProficiency, SkillName)
VALUES (4, 4, 'racket');
INSERT INTO Learns(UserID, DesiredProficiency, SkillName)
VALUES (4, 5, 'violin');

-- 5 AddressPostalCodes
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('1st street', 'ABC111');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('2nd street', 'ABC222');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('3rd street', 'ABC333');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('4th street', 'ABC444');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('5th street', 'ABC555');

-- 5 PostalAddress
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('building 1', '1st street');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('building 2', '2nd street');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('building 3', '3rd street');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('building 4', '4th street');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('building 5', '5th street');

-- 5 PairingDetails
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (1, TO_DATE('JUN-01-2025', 'MON-DD-YYYY'), 'building 1');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (2, TO_DATE('JUN-01-2025', 'MON-DD-YYYY'), 'building 2');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (3, TO_DATE('JUN-01-2025', 'MON-DD-YYYY'), 'building 3');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (4, TO_DATE('JUN-01-2025', 'MON-DD-YYYY'), 'building 4');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (5, TO_DATE('JUN-01-2025', 'MON-DD-YYYY'), 'building 5');

-- 5 MeetingSession
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (1, 1);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (2, 2);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (3, 3);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (4, 4);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (5, 5);

-- 5 HasDetails
INSERT INTO HasDetails(MeetingID, TUserID, LUserID)
VALUES (1, 1, 2);
INSERT INTO HasDetails(MeetingID, TUserID, LUserID)
VALUES (2, 2, 3);
INSERT INTO HasDetails(MeetingID, TUserID, LUserID)
VALUES (3, 3, 4);
INSERT INTO HasDetails(MeetingID, TUserID, LUserID)
VALUES (4, 4, 5);
INSERT INTO HasDetails(MeetingID, TUserID, LUserID)
VALUES (5, 5, 1);

-- 5 SessionReview
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (1, 5, 'very good', 1, 1);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (2, 4, 'good', 2, 2);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (3, 3, 'mid', 3, 3);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (4, 4, 'good', 4, 4);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (5, 1, 'i hate racket', 5, 5);

-- 5 Availabilities

INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (0, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (1, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (2, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (3, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (4, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (5, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (6, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (7, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (8, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus) VALUES (9, 'Sun', 'UTC', 'Open');


-- 5 IsAvailables
INSERT INTO IsAvailable (AvailableSlot, AvailableDay, Timezone, UserID)
VALUES (1, 'Mon', 'PST', 1);
INSERT INTO IsAvailable (AvailableSlot, AvailableDay, Timezone, UserID)
VALUES (2, 'Tue', 'PST', 2);
INSERT INTO IsAvailable (AvailableSlot, AvailableDay, Timezone, UserID)
VALUES (3, 'Wed', 'EST', 3);
INSERT INTO IsAvailable (AvailableSlot, AvailableDay, Timezone, UserID)
VALUES (4, 'Thu', 'PST', 4);
INSERT INTO IsAvailable (AvailableSlot, AvailableDay, Timezone, UserID)
VALUES (5, 'Fri', 'PST', 5);


