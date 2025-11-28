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


CREATE TABLE Users
(
  UserID       integer PRIMARY KEY,
  Name         varchar(30),
  PhoneContact integer
);
-- Cascade used for both delete and update since we want to keep user data consistent across split tables.


-- Availability(AvailableTime: integer, Timezone: char[3], AvailableDay: char[3], SlotStatus: varchar)
CREATE TABLE Availability
(
  AvailableSlot INTEGER, -- e.g., 0, 1, 2 for time slots
  AvailableDay  CHAR(3), -- e.g., 'Mon', 'Tue', 'Wed'
  Timezone      CHAR(3), -- e.g., 'PST', 'EST'
  SlotStatus    VARCHAR2(20),
  PRIMARY KEY (AvailableSlot, AvailableDay, Timezone)
);
-- IsAvailable(AvailableTime: integer, Timezone: char[3], AvailableDate: Date, UserID: integer)
CREATE TABLE IsAvailable
(
  AvailableSlot INTEGER,
  AvailableDay  CHAR(3),
  Timezone      CHAR(3),
  UserID        INTEGER,
  PRIMARY KEY (AvailableSlot, AvailableDay, Timezone, UserID),
  FOREIGN KEY (AvailableSlot, AvailableDay, Timezone)
    REFERENCES Availability (AvailableSlot, AvailableDay, Timezone)
    ON DELETE CASCADE,
  FOREIGN KEY (UserID)
    REFERENCES Users (UserID)
    ON DELETE CASCADE
);

-- Delete and update cascades here to keep relationships table consistent


-- Language (LanguageName: varchar)
CREATE TABLE Languages
(
  languageName varchar(255) PRIMARY KEY
);


-- Speaks(LanguageName: varchar, UserID: integer)
-- Requires assertion for many to many.
CREATE TABLE Speaks
(
  languageName varchar(255),
  UserID       integer,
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
  ReviewID       integer PRIMARY KEY,
  Rating         integer,
  SessionComment varchar(1024),
  SessionID      integer NOT NULL UNIQUE,
  MeetingID      integer NOT NULL UNIQUE,
  FOREIGN KEY (SessionID, MeetingID) REFERENCES MeetingSession (SessionID, MeetingID)
    ON DELETE CASCADE
  -- ON UPDATE CASCADE
);
-- Cascade used for both delete and update as SessionReview must be related to a MeetingSession to exist


-- 5 Users
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (1, 'Alice', 6041111111);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (2, 'Bob', 6042222222);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (3, 'Candice', 6043333333);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (4, 'Dave', 6044444444);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (5, 'Eliza', 6045555555);

-- 5 Languages
INSERT INTO Languages (LanguageName)
VALUES ('english');
INSERT INTO Languages (LanguageName)
VALUES ('hindi');
INSERT INTO Languages (LanguageName)
VALUES ('russian');
INSERT INTO Languages (LanguageName)
VALUES ('japanese');
INSERT INTO Languages (LanguageName)
VALUES ('mandarin');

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

INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (0, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (1, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (2, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (3, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (4, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (5, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (6, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (7, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (8, 'Sun', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Mon', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Mon', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Mon', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Mon', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Mon', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Mon', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Tue', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Tue', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Tue', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Tue', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Tue', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Tue', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Wed', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Wed', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Wed', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Wed', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Wed', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Wed', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Thu', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Thu', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Thu', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Thu', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Thu', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Thu', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Fri', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Fri', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Fri', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Fri', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Fri', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Fri', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Sat', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Sat', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Sat', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Sat', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Sat', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Sat', 'UTC', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Sun', 'PST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Sun', 'EST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Sun', 'MST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Sun', 'CST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Sun', 'IST', 'Open');
INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
VALUES (9, 'Sun', 'UTC', 'Open');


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

-- oh boy more values
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (10, 'Michael Scott', 6041000001);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (11, 'Dwight Schrute', 6041000002);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (12, 'Jim Halpert', 6041000003);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (13, 'Pam Beesly', 6041000004);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (14, 'Ryan Howard', 6041000005);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (15, 'Andy Bernard', 6041000006);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (16, 'Stanley Hudson', 6041000007);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (17, 'Kevin Malone', 6041000008);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (18, 'Meredith Palmer', 6041000009);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (19, 'Angela Martin', 6041000010);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (20, 'Oscar Martinez', 6041000011);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (21, 'Phyllis Lapin', 6041000012);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (22, 'Kelly Kapoor', 6041000013);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (23, 'Toby Flenderson', 6041000014);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (24, 'Creed Bratton', 6041000015);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (25, 'Darryl Philbin', 6041000016);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (26, 'Erin Hannon', 6041000017);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (27, 'Gabe Lewis', 6041000018);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (28, 'Jan Levinson', 6041000019);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (29, 'David Wallace', 6041000020);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (30, 'Holly Flax', 6041000021);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (31, 'Nellie Bertram', 6041000022);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (32, 'Robert California', 6041000023);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (33, 'Jo Bennett', 6041000024);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (34, 'Deangelo Vickers', 6041000025);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (35, 'Roy Anderson', 6041000026);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (36, 'Karen Filippelli', 6041000027);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (37, 'Pete Miller', 6041000028);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (38, 'Clark Green', 6041000029);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (39, 'Hank Tate', 6041000030);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (40, 'Bob Vance', 6041000031);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (41, 'Helene Beesly', 6041000032);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (42, 'Cecelia Halpert', 6041000033);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (43, 'Phillip Halpert', 6041000034);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (44, 'Mose Schrute', 6041000035);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (45, 'Val Johnson', 6041000036);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (46, 'Cathy Simms', 6041000037);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (47, 'Danny Cordray', 6041000038);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (48, 'Todd Packer', 6041000039);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (49, 'Charles Miner', 6041000040);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (50, 'Katy Moore', 6041000041);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (51, 'AJ', 6041000042);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (52, 'Rolf Ahl', 6041000043);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (53, 'Vikram', 6041000044);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (54, 'Madge Madsen', 6041000045);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (55, 'Hidetoshi Hasagawa', 6041000046);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (56, 'Lonny Collins', 6041000047);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (57, 'Jerry DiCanio', 6041000048);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (58, 'Frank', 6041000049);
INSERT INTO Users (UserID, Name, PhoneContact)
VALUES (59, 'Brian Wittle', 6041000050);


INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 10);
INSERT INTO Speaks (languageName, UserID)
VALUES ('hindi', 10);
INSERT INTO Speaks (languageName, UserID)
VALUES ('russian', 10);
INSERT INTO Speaks (languageName, UserID)
VALUES ('japanese', 10);
INSERT INTO Speaks (languageName, UserID)
VALUES ('mandarin', 10);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 11);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 12);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 13);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 14);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 15);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 16);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 17);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 18);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 19);
INSERT INTO Speaks (languageName, UserID)
VALUES ('hindi', 19);
INSERT INTO Speaks (languageName, UserID)
VALUES ('russian', 19);
INSERT INTO Speaks (languageName, UserID)
VALUES ('japanese', 19);
INSERT INTO Speaks (languageName, UserID)
VALUES ('mandarin', 19);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 20);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 21);
INSERT INTO Speaks (languageName, UserID)
VALUES ('hindi', 22);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 23);
INSERT INTO Speaks (languageName, UserID)
VALUES ('russian', 24);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 25);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 26);
INSERT INTO Speaks (languageName, UserID)
VALUES ('japanese', 27);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 28);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 29);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 30);
INSERT INTO Speaks (languageName, UserID)
VALUES ('hindi', 30);
INSERT INTO Speaks (languageName, UserID)
VALUES ('russian', 30);
INSERT INTO Speaks (languageName, UserID)
VALUES ('japanese', 30);
INSERT INTO Speaks (languageName, UserID)
VALUES ('mandarin', 30);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 31);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 32);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 33);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 34);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 35);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 36);
INSERT INTO Speaks (languageName, UserID)
VALUES ('hindi', 36);
INSERT INTO Speaks (languageName, UserID)
VALUES ('russian', 36);
INSERT INTO Speaks (languageName, UserID)
VALUES ('japanese', 36);
INSERT INTO Speaks (languageName, UserID)
VALUES ('mandarin', 36);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 37);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 38);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 39);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 40);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 41);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 42);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 43);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 44);
INSERT INTO Speaks (languageName, UserID)
VALUES ('hindi', 44);
INSERT INTO Speaks (languageName, UserID)
VALUES ('russian', 44);
INSERT INTO Speaks (languageName, UserID)
VALUES ('japanese', 44);
INSERT INTO Speaks (languageName, UserID)
VALUES ('mandarin', 44);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 45);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 46);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 47);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 48);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 49);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 50);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 51);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 52);
INSERT INTO Speaks (languageName, UserID)
VALUES ('hindi', 52);
INSERT INTO Speaks (languageName, UserID)
VALUES ('russian', 52);
INSERT INTO Speaks (languageName, UserID)
VALUES ('japanese', 52);
INSERT INTO Speaks (languageName, UserID)
VALUES ('mandarin', 52);
INSERT INTO Speaks (languageName, UserID)
VALUES ('hindi', 53);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 54);
INSERT INTO Speaks (languageName, UserID)
VALUES ('hindi', 54);
INSERT INTO Speaks (languageName, UserID)
VALUES ('russian', 54);
INSERT INTO Speaks (languageName, UserID)
VALUES ('japanese', 54);
INSERT INTO Speaks (languageName, UserID)
VALUES ('mandarin', 54);
INSERT INTO Speaks (languageName, UserID)
VALUES ('japanese', 55);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 56);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 57);
INSERT INTO Speaks (languageName, UserID)
VALUES ('hindi', 57);
INSERT INTO Speaks (languageName, UserID)
VALUES ('russian', 57);
INSERT INTO Speaks (languageName, UserID)
VALUES ('japanese', 57);
INSERT INTO Speaks (languageName, UserID)
VALUES ('mandarin', 57);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 58);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 59);

INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (10, 'Certified Paper Salesman', TO_DATE('JAN-10-2023', 'MON-DD-YYYY'), 10);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (11, 'Beet Farming Expert', TO_DATE('FEB-14-2023', 'MON-DD-YYYY'), 11);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (12, 'Sports Marketing', TO_DATE('MAR-20-2023', 'MON-DD-YYYY'), 12);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (13, 'Art School Diploma', TO_DATE('APR-01-2023', 'MON-DD-YYYY'), 13);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (14, 'MBA', TO_DATE('MAY-05-2023', 'MON-DD-YYYY'), 14);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (15, 'A Capella Excellence', TO_DATE('JUN-15-2023', 'MON-DD-YYYY'), 15);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (16, 'Crossword Puzzle Master', TO_DATE('JUL-20-2023', 'MON-DD-YYYY'), 16);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (17, 'Accounting 101', TO_DATE('AUG-25-2023', 'MON-DD-YYYY'), 17);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (18, 'Supplier Relations', TO_DATE('SEP-30-2023', 'MON-DD-YYYY'), 18);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (19, 'Cat Management', TO_DATE('OCT-05-2023', 'MON-DD-YYYY'), 19);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (20, 'Accounting CPA', TO_DATE('NOV-10-2023', 'MON-DD-YYYY'), 20);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (21, 'Knitting Expert', TO_DATE('DEC-15-2023', 'MON-DD-YYYY'), 21);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (22, 'Customer Service', TO_DATE('JAN-20-2024', 'MON-DD-YYYY'), 22);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (23, 'HR Management', TO_DATE('FEB-25-2024', 'MON-DD-YYYY'), 23);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (24, 'Unknown Cert', TO_DATE('MAR-01-2024', 'MON-DD-YYYY'), 24);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (25, 'Warehouse Safety', TO_DATE('APR-05-2024', 'MON-DD-YYYY'), 25);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (26, 'Receptionist Skills', TO_DATE('MAY-10-2024', 'MON-DD-YYYY'), 26);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (27, 'Horror Cinema', TO_DATE('JUN-15-2024', 'MON-DD-YYYY'), 27);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (28, 'Candle Making', TO_DATE('JUL-20-2024', 'MON-DD-YYYY'), 28);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (29, 'CFO Training', TO_DATE('AUG-25-2024', 'MON-DD-YYYY'), 29);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (30, 'Conflict Resolution', TO_DATE('SEP-30-2024', 'MON-DD-YYYY'), 30);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (31, 'Project Management', TO_DATE('OCT-05-2024', 'MON-DD-YYYY'), 31);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (32, 'Leadership', TO_DATE('NOV-10-2024', 'MON-DD-YYYY'), 32);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (33, 'Printing Press', TO_DATE('DEC-15-2024', 'MON-DD-YYYY'), 33);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (34, 'Juggling', TO_DATE('JAN-01-2025', 'MON-DD-YYYY'), 34);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (35, 'Heavy Lifting', TO_DATE('FEB-01-2025', 'MON-DD-YYYY'), 35);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (36, 'Sales Tactics', TO_DATE('MAR-01-2025', 'MON-DD-YYYY'), 36);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (37, 'Internship', TO_DATE('APR-01-2025', 'MON-DD-YYYY'), 37);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (38, 'Data Entry', TO_DATE('MAY-01-2025', 'MON-DD-YYYY'), 38);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (39, 'Security Guard', TO_DATE('JUN-01-2025', 'MON-DD-YYYY'), 39);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (40, 'Refrigeration', TO_DATE('JUL-01-2025', 'MON-DD-YYYY'), 40);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (41, 'Parenting', TO_DATE('AUG-01-2025', 'MON-DD-YYYY'), 41);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (42, 'Toddler Mgmt', TO_DATE('SEP-01-2025', 'MON-DD-YYYY'), 42);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (43, 'Infant Care', TO_DATE('OCT-01-2025', 'MON-DD-YYYY'), 43);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (44, 'Farming', TO_DATE('NOV-01-2025', 'MON-DD-YYYY'), 44);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (45, 'Logistics', TO_DATE('DEC-01-2025', 'MON-DD-YYYY'), 45);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (46, 'Temp Agency', TO_DATE('JAN-01-2026', 'MON-DD-YYYY'), 46);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (47, 'Traveling Sales', TO_DATE('FEB-01-2026', 'MON-DD-YYYY'), 47);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (48, 'Driving License', TO_DATE('MAR-01-2026', 'MON-DD-YYYY'), 48);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (49, 'Soccer Coach', TO_DATE('APR-01-2026', 'MON-DD-YYYY'), 49);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (50, 'Purse Sales', TO_DATE('MAY-01-2026', 'MON-DD-YYYY'), 50);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (51, 'Web Design', TO_DATE('JUN-01-2026', 'MON-DD-YYYY'), 51);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (52, 'Scouting', TO_DATE('JUL-01-2026', 'MON-DD-YYYY'), 52);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (53, 'Telemarketing', TO_DATE('AUG-01-2026', 'MON-DD-YYYY'), 53);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (54, 'Shipping', TO_DATE('SEP-01-2026', 'MON-DD-YYYY'), 54);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (55, 'Surgery', TO_DATE('OCT-01-2026', 'MON-DD-YYYY'), 55);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (56, 'Warehouse Ops', TO_DATE('NOV-01-2026', 'MON-DD-YYYY'), 56);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (57, 'Skating', TO_DATE('DEC-01-2026', 'MON-DD-YYYY'), 57);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (58, 'Mural Painting', TO_DATE('JAN-01-2027', 'MON-DD-YYYY'), 58);
INSERT INTO Certificate (CertificateID, Title, IssuedDate, UserID)
VALUES (59, 'Sound Tech', TO_DATE('FEB-01-2027', 'MON-DD-YYYY'), 59);

INSERT INTO Teacher (UserID)
VALUES (10);
INSERT INTO Teacher (UserID)
VALUES (11);
INSERT INTO Teacher (UserID)
VALUES (12);
INSERT INTO Teacher (UserID)
VALUES (13);
INSERT INTO Teacher (UserID)
VALUES (14);
INSERT INTO Teacher (UserID)
VALUES (15);
INSERT INTO Teacher (UserID)
VALUES (16);
INSERT INTO Teacher (UserID)
VALUES (17);
INSERT INTO Teacher (UserID)
VALUES (18);
INSERT INTO Teacher (UserID)
VALUES (19);
INSERT INTO Teacher (UserID)
VALUES (20);
INSERT INTO Teacher (UserID)
VALUES (21);
INSERT INTO Teacher (UserID)
VALUES (22);
INSERT INTO Teacher (UserID)
VALUES (23);
INSERT INTO Teacher (UserID)
VALUES (24);
INSERT INTO Teacher (UserID)
VALUES (25);
INSERT INTO Teacher (UserID)
VALUES (26);
INSERT INTO Teacher (UserID)
VALUES (27);
INSERT INTO Teacher (UserID)
VALUES (28);
INSERT INTO Teacher (UserID)
VALUES (29);
INSERT INTO Teacher (UserID)
VALUES (30);
INSERT INTO Teacher (UserID)
VALUES (31);
INSERT INTO Teacher (UserID)
VALUES (32);
INSERT INTO Teacher (UserID)
VALUES (33);
INSERT INTO Teacher (UserID)
VALUES (34);
INSERT INTO Teacher (UserID)
VALUES (35);
INSERT INTO Teacher (UserID)
VALUES (36);
INSERT INTO Teacher (UserID)
VALUES (37);
INSERT INTO Teacher (UserID)
VALUES (38);
INSERT INTO Teacher (UserID)
VALUES (39);
INSERT INTO Teacher (UserID)
VALUES (40);
INSERT INTO Teacher (UserID)
VALUES (41);
INSERT INTO Teacher (UserID)
VALUES (42);
INSERT INTO Teacher (UserID)
VALUES (43);
INSERT INTO Teacher (UserID)
VALUES (44);
INSERT INTO Teacher (UserID)
VALUES (45);
INSERT INTO Teacher (UserID)
VALUES (46);
INSERT INTO Teacher (UserID)
VALUES (47);
INSERT INTO Teacher (UserID)
VALUES (48);
INSERT INTO Teacher (UserID)
VALUES (49);
INSERT INTO Teacher (UserID)
VALUES (50);
INSERT INTO Teacher (UserID)
VALUES (51);
INSERT INTO Teacher (UserID)
VALUES (52);
INSERT INTO Teacher (UserID)
VALUES (53);
INSERT INTO Teacher (UserID)
VALUES (54);
INSERT INTO Teacher (UserID)
VALUES (55);
INSERT INTO Teacher (UserID)
VALUES (56);
INSERT INTO Teacher (UserID)
VALUES (57);
INSERT INTO Teacher (UserID)
VALUES (58);
INSERT INTO Teacher (UserID)
VALUES (59);

INSERT INTO Learner (UserID)
VALUES (10);
INSERT INTO Learner (UserID)
VALUES (11);
INSERT INTO Learner (UserID)
VALUES (12);
INSERT INTO Learner (UserID)
VALUES (13);
INSERT INTO Learner (UserID)
VALUES (14);
INSERT INTO Learner (UserID)
VALUES (15);
INSERT INTO Learner (UserID)
VALUES (16);
INSERT INTO Learner (UserID)
VALUES (17);
INSERT INTO Learner (UserID)
VALUES (18);
INSERT INTO Learner (UserID)
VALUES (19);
INSERT INTO Learner (UserID)
VALUES (20);
INSERT INTO Learner (UserID)
VALUES (21);
INSERT INTO Learner (UserID)
VALUES (22);
INSERT INTO Learner (UserID)
VALUES (23);
INSERT INTO Learner (UserID)
VALUES (24);
INSERT INTO Learner (UserID)
VALUES (25);
INSERT INTO Learner (UserID)
VALUES (26);
INSERT INTO Learner (UserID)
VALUES (27);
INSERT INTO Learner (UserID)
VALUES (28);
INSERT INTO Learner (UserID)
VALUES (29);
INSERT INTO Learner (UserID)
VALUES (30);
INSERT INTO Learner (UserID)
VALUES (31);
INSERT INTO Learner (UserID)
VALUES (32);
INSERT INTO Learner (UserID)
VALUES (33);
INSERT INTO Learner (UserID)
VALUES (34);
INSERT INTO Learner (UserID)
VALUES (35);
INSERT INTO Learner (UserID)
VALUES (36);
INSERT INTO Learner (UserID)
VALUES (37);
INSERT INTO Learner (UserID)
VALUES (38);
INSERT INTO Learner (UserID)
VALUES (39);
INSERT INTO Learner (UserID)
VALUES (40);
INSERT INTO Learner (UserID)
VALUES (41);
INSERT INTO Learner (UserID)
VALUES (42);
INSERT INTO Learner (UserID)
VALUES (43);
INSERT INTO Learner (UserID)
VALUES (44);
INSERT INTO Learner (UserID)
VALUES (45);
INSERT INTO Learner (UserID)
VALUES (46);
INSERT INTO Learner (UserID)
VALUES (47);
INSERT INTO Learner (UserID)
VALUES (48);
INSERT INTO Learner (UserID)
VALUES (49);
INSERT INTO Learner (UserID)
VALUES (50);
INSERT INTO Learner (UserID)
VALUES (51);
INSERT INTO Learner (UserID)
VALUES (52);
INSERT INTO Learner (UserID)
VALUES (53);
INSERT INTO Learner (UserID)
VALUES (54);
INSERT INTO Learner (UserID)
VALUES (55);
INSERT INTO Learner (UserID)
VALUES (56);
INSERT INTO Learner (UserID)
VALUES (57);
INSERT INTO Learner (UserID)
VALUES (58);
INSERT INTO Learner (UserID)
VALUES (59);

INSERT INTO Paired (TUserID, LUserID)
VALUES (10, 11);
INSERT INTO Paired (TUserID, LUserID)
VALUES (11, 12);
INSERT INTO Paired (TUserID, LUserID)
VALUES (12, 13);
INSERT INTO Paired (TUserID, LUserID)
VALUES (13, 14);
INSERT INTO Paired (TUserID, LUserID)
VALUES (14, 15);
INSERT INTO Paired (TUserID, LUserID)
VALUES (15, 16);
INSERT INTO Paired (TUserID, LUserID)
VALUES (16, 17);
INSERT INTO Paired (TUserID, LUserID)
VALUES (17, 18);
INSERT INTO Paired (TUserID, LUserID)
VALUES (18, 19);
INSERT INTO Paired (TUserID, LUserID)
VALUES (19, 20);
INSERT INTO Paired (TUserID, LUserID)
VALUES (20, 21);
INSERT INTO Paired (TUserID, LUserID)
VALUES (21, 22);
INSERT INTO Paired (TUserID, LUserID)
VALUES (22, 23);
INSERT INTO Paired (TUserID, LUserID)
VALUES (23, 24);
INSERT INTO Paired (TUserID, LUserID)
VALUES (24, 25);
INSERT INTO Paired (TUserID, LUserID)
VALUES (25, 26);
INSERT INTO Paired (TUserID, LUserID)
VALUES (26, 27);
INSERT INTO Paired (TUserID, LUserID)
VALUES (27, 28);
INSERT INTO Paired (TUserID, LUserID)
VALUES (28, 29);
INSERT INTO Paired (TUserID, LUserID)
VALUES (29, 30);
INSERT INTO Paired (TUserID, LUserID)
VALUES (30, 31);
INSERT INTO Paired (TUserID, LUserID)
VALUES (31, 32);
INSERT INTO Paired (TUserID, LUserID)
VALUES (32, 33);
INSERT INTO Paired (TUserID, LUserID)
VALUES (33, 34);
INSERT INTO Paired (TUserID, LUserID)
VALUES (34, 35);
INSERT INTO Paired (TUserID, LUserID)
VALUES (35, 36);
INSERT INTO Paired (TUserID, LUserID)
VALUES (36, 37);
INSERT INTO Paired (TUserID, LUserID)
VALUES (37, 38);
INSERT INTO Paired (TUserID, LUserID)
VALUES (38, 39);
INSERT INTO Paired (TUserID, LUserID)
VALUES (39, 40);
INSERT INTO Paired (TUserID, LUserID)
VALUES (40, 41);
INSERT INTO Paired (TUserID, LUserID)
VALUES (41, 42);
INSERT INTO Paired (TUserID, LUserID)
VALUES (42, 43);
INSERT INTO Paired (TUserID, LUserID)
VALUES (43, 44);
INSERT INTO Paired (TUserID, LUserID)
VALUES (44, 45);
INSERT INTO Paired (TUserID, LUserID)
VALUES (45, 46);
INSERT INTO Paired (TUserID, LUserID)
VALUES (46, 47);
INSERT INTO Paired (TUserID, LUserID)
VALUES (47, 48);
INSERT INTO Paired (TUserID, LUserID)
VALUES (48, 49);
INSERT INTO Paired (TUserID, LUserID)
VALUES (49, 50);
INSERT INTO Paired (TUserID, LUserID)
VALUES (50, 51);
INSERT INTO Paired (TUserID, LUserID)
VALUES (51, 52);
INSERT INTO Paired (TUserID, LUserID)
VALUES (52, 53);
INSERT INTO Paired (TUserID, LUserID)
VALUES (53, 54);
INSERT INTO Paired (TUserID, LUserID)
VALUES (54, 55);
INSERT INTO Paired (TUserID, LUserID)
VALUES (55, 56);
INSERT INTO Paired (TUserID, LUserID)
VALUES (56, 57);
INSERT INTO Paired (TUserID, LUserID)
VALUES (57, 58);
INSERT INTO Paired (TUserID, LUserID)
VALUES (58, 59);
INSERT INTO Paired (TUserID, LUserID)
VALUES (59, 10);

INSERT INTO Skills (SkillName, Description, Category) VALUES ('guitar', 'strumming patterns', 'music');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('drums', 'percussion basics', 'music');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('bass', 'slapping the bass', 'music');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('singing', 'vocal warmups', 'music');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('flute', 'wind instruments', 'music');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('algebra', 'finding x', 'math');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('geometry', 'shapes and angles', 'math');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('trigonometry', 'sincostan', 'math');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('physics', 'forces and motion', 'science');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('chemistry', 'periodic table', 'science');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('botany', 'plant life', 'science');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('zoology', 'animal kingdom', 'science');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('painting', 'acrylics and oils', 'art');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('photography', 'lighting and framing', 'art');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('cooking', 'meal prep', 'lifestyle');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('yoga', 'stretching', 'fitness');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('pilates', 'core strength', 'fitness');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('running', 'marathon prep', 'fitness');
INSERT INTO Skills (SkillName, Description, Category) VALUES ('public speaking', 'presentations', 'business');

INSERT INTO Teaches (UserID, TeachingProficiency, SkillName) VALUES (13, 4, 'painting');
INSERT INTO Teaches (UserID, TeachingProficiency, SkillName) VALUES (15, 3, 'singing');
INSERT INTO Teaches (UserID, TeachingProficiency, SkillName) VALUES (17, 4, 'cooking');
INSERT INTO Teaches (UserID, TeachingProficiency, SkillName) VALUES (24, 5, 'guitar');
INSERT INTO Teaches (UserID, TeachingProficiency, SkillName) VALUES (25, 4, 'piano');
INSERT INTO Teaches (UserID, TeachingProficiency, SkillName) VALUES (31, 3, 'public speaking');
INSERT INTO Teaches (UserID, TeachingProficiency, SkillName) VALUES (44, 5, 'running');

-- teachers who teaches all
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'guitar');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'drums');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'bass');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'singing');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'flute');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'algebra');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'geometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'trigonometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'physics');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'chemistry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'botany');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'zoology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'painting');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'photography');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'cooking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'yoga');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'pilates');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'running');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'public speaking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'violin');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'piano');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'calculus');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'biology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (45, 5, 'racket');


INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'guitar');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'drums');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'bass');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'singing');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'flute');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'algebra');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'geometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'trigonometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'physics');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'chemistry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'botany');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'zoology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'painting');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'photography');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'cooking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'yoga');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'pilates');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'running');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'public speaking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'violin');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'piano');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'calculus');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'biology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (46, 5, 'racket');


INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'guitar');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'drums');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'bass');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'singing');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'flute');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'algebra');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'geometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'trigonometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'physics');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'chemistry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'botany');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'zoology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'painting');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'photography');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'cooking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'yoga');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'pilates');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'running');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'public speaking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'violin');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'piano');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'calculus');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'biology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (47, 5, 'racket');


INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'guitar');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'drums');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'bass');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'singing');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'flute');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'algebra');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'geometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'trigonometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'physics');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'chemistry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'botany');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'zoology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'painting');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'photography');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'cooking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'yoga');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'pilates');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'running');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'public speaking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'violin');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'piano');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'calculus');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'biology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (48, 5, 'racket');


INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'guitar');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'drums');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'bass');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'singing');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'flute');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'algebra');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'geometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'trigonometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'physics');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'chemistry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'botany');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'zoology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'painting');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'photography');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'cooking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'yoga');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'pilates');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'running');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'public speaking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'violin');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'piano');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'calculus');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'biology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (49, 5, 'racket');


INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'guitar');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'drums');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'bass');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'singing');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'flute');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'algebra');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'geometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'trigonometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'physics');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'chemistry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'botany');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'zoology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'painting');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'photography');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'cooking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'yoga');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'pilates');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'running');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'public speaking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'violin');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'piano');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'calculus');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'biology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (50, 5, 'racket');


INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'guitar');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'drums');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'bass');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'singing');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'flute');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'algebra');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'geometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'trigonometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'physics');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'chemistry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'botany');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'zoology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'painting');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'photography');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'cooking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'yoga');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'pilates');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'running');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'public speaking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'violin');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'piano');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'calculus');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'biology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (51, 5, 'racket');


INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'guitar');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'drums');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'bass');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'singing');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'flute');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'algebra');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'geometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'trigonometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'physics');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'chemistry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'botany');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'zoology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'painting');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'photography');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'cooking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'yoga');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'pilates');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'running');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'public speaking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'violin');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'piano');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'calculus');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'biology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (52, 5, 'racket');


INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'guitar');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'drums');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'bass');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'singing');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'flute');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'algebra');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'geometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'trigonometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'physics');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'chemistry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'botany');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'zoology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'painting');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'photography');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'cooking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'yoga');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'pilates');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'running');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'public speaking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'violin');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'piano');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'calculus');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'biology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (53, 5, 'racket');


INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'guitar');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'drums');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'bass');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'singing');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'flute');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'algebra');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'geometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'trigonometry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'physics');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'chemistry');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'botany');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'zoology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'painting');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'photography');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'cooking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'yoga');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'pilates');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'running');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'public speaking');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'violin');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'piano');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'calculus');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'biology');
INSERT INTO Teaches(UserID, TeachingProficiency, SkillName) VALUES (54, 5, 'racket');
--

INSERT INTO Learns (UserID, DesiredProficiency, SkillName) VALUES (12, 3, 'guitar');
INSERT INTO Learns (UserID, DesiredProficiency, SkillName) VALUES (17, 3, 'cooking');
INSERT INTO Learns (UserID, DesiredProficiency, SkillName) VALUES (30, 4, 'yoga');
INSERT INTO Learns (UserID, DesiredProficiency, SkillName) VALUES (35, 4, 'piano');
INSERT INTO Learns (UserID, DesiredProficiency, SkillName) VALUES (39, 2, 'guitar');
INSERT INTO Learns (UserID, DesiredProficiency, SkillName) VALUES (41, 4, 'painting');

INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('10 Main St', '185010');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('11 Market St', '185011');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('12 Cooper Dr', '185012');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('13 Beet Farm Ln', '185013');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('14 Steamtown Mall', '185014');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('15 Poor Richards', '185015');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('16 Lake Scranton', '185016');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('17 Warehouse Rd', '185017');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('18 Annex Blvd', '185018');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('19 Electric City', '185019');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('20 Scrantonicity', '185020');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('21 Paper Ave', '185021');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('22 Dunder Way', '185022');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('23 Mifflin Ct', '185023');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('24 Sabre St', '185024');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('25 Vance Refrigeration', '185025');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('26 Serenity by Jan', '185026');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('27 Schrute Farms', '185027');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('28 Stamford Br', '185028');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('29 Utica Br', '185029');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('30 Nashua Br', '185030');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('31 Akron Br', '185031');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('32 Camden Br', '185032');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('33 Yonkers Br', '185033');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('34 Albany Br', '185034');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('35 Buffalo Br', '185035');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('36 Rochester Br', '185036');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('37 Corporate HQ', '100010');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('38 Canada Trip', '100011');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('39 Chili s', '185039');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('40 Benihana', '185040');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('41 Alfredo Pizza', '185041');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('42 Pizza by Alfredo', '185042');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('43 Cugino s', '185043');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('44 Cooper Seafood', '185044');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('45 The Bog', '185045');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('46 Radisson', '185046');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('47 Diwali Fest', '185047');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('48 Beach Day', '185048');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('49 Dundies', '185049');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('50 Casino Night', '185050');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('51 Booze Cruise', '185051');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('52 Dinner Party', '185052');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('53 Garden Party', '185053');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('54 Pool Party', '185054');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('55 Cafe Disco', '185055');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('56 Michael Condo', '185056');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('57 Jim House', '185057');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('58 Darryl House', '185058');
INSERT INTO AddressPostalCodes (Address, PostalCode)
VALUES ('59 Erin Apt', '185059');

INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Office', '10 Main St');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Market', '11 Market St');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Coopers', '12 Cooper Dr');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Farm', '13 Beet Farm Ln');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Mall', '14 Steamtown Mall');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Bar', '15 Poor Richards');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Lake', '16 Lake Scranton');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Warehouse', '17 Warehouse Rd');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Annex', '18 Annex Blvd');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('City Hall', '19 Electric City');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Club', '20 Scrantonicity');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Paper Mill', '21 Paper Ave');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Dunder', '22 Dunder Way');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Mifflin', '23 Mifflin Ct');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Sabre', '24 Sabre St');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Vance Ref', '25 Vance Refrigeration');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Candles', '26 Serenity by Jan');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('BB', '27 Schrute Farms');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Stamford', '28 Stamford Br');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Utica', '29 Utica Br');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Nashua', '30 Nashua Br');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Akron', '31 Akron Br');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Camden', '32 Camden Br');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Yonkers', '33 Yonkers Br');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Albany', '34 Albany Br');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Buffalo', '35 Buffalo Br');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Rochester', '36 Rochester Br');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('NY HQ', '37 Corporate HQ');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Winnipeg', '38 Canada Trip');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Restaurant 1', '39 Chili s');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Restaurant 2', '40 Benihana');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Good Pizza', '41 Alfredo Pizza');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Bad Pizza', '42 Pizza by Alfredo');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Italian', '43 Cugino s');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Seafood', '44 Cooper Seafood');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Dive Bar', '45 The Bog');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Hotel', '46 Radisson');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Gym', '47 Diwali Fest');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Beach', '48 Beach Day');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Award Show', '49 Dundies');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Casino', '50 Casino Night');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Boat', '51 Booze Cruise');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Condo 1', '52 Dinner Party');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Mansion', '53 Garden Party');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('CEO House', '54 Pool Party');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Espresso Bar', '55 Cafe Disco');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Condo 2', '56 Michael Condo');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('House 1', '57 Jim House');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('House 2', '58 Darryl House');
INSERT INTO PostalAddress (LocationName, Address)
VALUES ('Apt 1', '59 Erin Apt');

INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (10, TO_DATE('JAN-01-2025', 'MON-DD-YYYY'), 'Office');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (11, TO_DATE('JAN-02-2025', 'MON-DD-YYYY'), 'Market');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (12, TO_DATE('JAN-03-2025', 'MON-DD-YYYY'), 'Coopers');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (13, TO_DATE('JAN-04-2025', 'MON-DD-YYYY'), 'Farm');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (14, TO_DATE('JAN-05-2025', 'MON-DD-YYYY'), 'Mall');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (15, TO_DATE('JAN-06-2025', 'MON-DD-YYYY'), 'Bar');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (16, TO_DATE('JAN-07-2025', 'MON-DD-YYYY'), 'Lake');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (17, TO_DATE('JAN-08-2025', 'MON-DD-YYYY'), 'Warehouse');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (18, TO_DATE('JAN-09-2025', 'MON-DD-YYYY'), 'Annex');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (19, TO_DATE('JAN-10-2025', 'MON-DD-YYYY'), 'City Hall');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (20, TO_DATE('JAN-11-2025', 'MON-DD-YYYY'), 'Club');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (21, TO_DATE('JAN-12-2025', 'MON-DD-YYYY'), 'Paper Mill');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (22, TO_DATE('JAN-13-2025', 'MON-DD-YYYY'), 'Dunder');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (23, TO_DATE('JAN-14-2025', 'MON-DD-YYYY'), 'Mifflin');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (24, TO_DATE('JAN-15-2025', 'MON-DD-YYYY'), 'Sabre');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (25, TO_DATE('JAN-16-2025', 'MON-DD-YYYY'), 'Vance Ref');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (26, TO_DATE('JAN-17-2025', 'MON-DD-YYYY'), 'Candles');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (27, TO_DATE('JAN-18-2025', 'MON-DD-YYYY'), 'BB');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (28, TO_DATE('JAN-19-2025', 'MON-DD-YYYY'), 'Stamford');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (29, TO_DATE('JAN-20-2025', 'MON-DD-YYYY'), 'Utica');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (30, TO_DATE('JAN-21-2025', 'MON-DD-YYYY'), 'Nashua');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (31, TO_DATE('JAN-22-2025', 'MON-DD-YYYY'), 'Akron');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (32, TO_DATE('JAN-23-2025', 'MON-DD-YYYY'), 'Camden');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (33, TO_DATE('JAN-24-2025', 'MON-DD-YYYY'), 'Yonkers');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (34, TO_DATE('JAN-25-2025', 'MON-DD-YYYY'), 'Albany');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (35, TO_DATE('JAN-26-2025', 'MON-DD-YYYY'), 'Buffalo');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (36, TO_DATE('JAN-27-2025', 'MON-DD-YYYY'), 'Rochester');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (37, TO_DATE('JAN-28-2025', 'MON-DD-YYYY'), 'NY HQ');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (38, TO_DATE('JAN-29-2025', 'MON-DD-YYYY'), 'Winnipeg');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (39, TO_DATE('JAN-30-2025', 'MON-DD-YYYY'), 'Restaurant 1');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (40, TO_DATE('JAN-31-2025', 'MON-DD-YYYY'), 'Restaurant 2');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (41, TO_DATE('FEB-01-2025', 'MON-DD-YYYY'), 'Good Pizza');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (42, TO_DATE('FEB-02-2025', 'MON-DD-YYYY'), 'Bad Pizza');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (43, TO_DATE('FEB-03-2025', 'MON-DD-YYYY'), 'Italian');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (44, TO_DATE('FEB-04-2025', 'MON-DD-YYYY'), 'Seafood');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (45, TO_DATE('FEB-05-2025', 'MON-DD-YYYY'), 'Dive Bar');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (46, TO_DATE('FEB-06-2025', 'MON-DD-YYYY'), 'Hotel');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (47, TO_DATE('FEB-07-2025', 'MON-DD-YYYY'), 'Gym');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (48, TO_DATE('FEB-08-2025', 'MON-DD-YYYY'), 'Beach');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (49, TO_DATE('FEB-09-2025', 'MON-DD-YYYY'), 'Award Show');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (50, TO_DATE('FEB-10-2025', 'MON-DD-YYYY'), 'Casino');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (51, TO_DATE('FEB-11-2025', 'MON-DD-YYYY'), 'Boat');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (52, TO_DATE('FEB-12-2025', 'MON-DD-YYYY'), 'Condo 1');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (53, TO_DATE('FEB-13-2025', 'MON-DD-YYYY'), 'Mansion');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (54, TO_DATE('FEB-14-2025', 'MON-DD-YYYY'), 'CEO House');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (55, TO_DATE('FEB-15-2025', 'MON-DD-YYYY'), 'Espresso Bar');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (56, TO_DATE('FEB-16-2025', 'MON-DD-YYYY'), 'Condo 2');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (57, TO_DATE('FEB-17-2025', 'MON-DD-YYYY'), 'House 1');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (58, TO_DATE('FEB-18-2025', 'MON-DD-YYYY'), 'House 2');
INSERT INTO PairingDetails (MeetingID, MeetingTime, LocationName)
VALUES (59, TO_DATE('FEB-19-2025', 'MON-DD-YYYY'), 'Apt 1');

INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (10, 10);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (11, 11);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (12, 12);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (13, 13);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (14, 14);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (15, 15);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (16, 16);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (17, 17);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (18, 18);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (19, 19);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (20, 20);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (21, 21);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (22, 22);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (23, 23);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (24, 24);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (25, 25);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (26, 26);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (27, 27);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (28, 28);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (29, 29);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (30, 30);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (31, 31);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (32, 32);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (33, 33);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (34, 34);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (35, 35);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (36, 36);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (37, 37);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (38, 38);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (39, 39);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (40, 40);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (41, 41);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (42, 42);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (43, 43);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (44, 44);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (45, 45);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (46, 46);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (47, 47);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (48, 48);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (49, 49);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (50, 50);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (51, 51);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (52, 52);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (53, 53);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (54, 54);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (55, 55);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (56, 56);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (57, 57);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (58, 58);
INSERT INTO MeetingSession (SessionID, MeetingID)
VALUES (59, 59);

INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (10, 10, 11);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (11, 11, 12);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (12, 12, 13);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (13, 13, 14);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (14, 14, 15);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (15, 15, 16);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (16, 16, 17);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (17, 17, 18);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (18, 18, 19);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (19, 19, 20);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (20, 20, 21);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (21, 21, 22);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (22, 22, 23);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (23, 23, 24);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (24, 24, 25);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (25, 25, 26);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (26, 26, 27);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (27, 27, 28);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (28, 28, 29);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (29, 29, 30);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (30, 30, 31);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (31, 31, 32);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (32, 32, 33);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (33, 33, 34);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (34, 34, 35);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (35, 35, 36);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (36, 36, 37);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (37, 37, 38);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (38, 38, 39);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (39, 39, 40);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (40, 40, 41);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (41, 41, 42);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (42, 42, 43);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (43, 43, 44);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (44, 44, 45);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (45, 45, 46);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (46, 46, 47);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (47, 47, 48);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (48, 48, 49);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (49, 49, 50);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (50, 50, 51);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (51, 51, 52);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (52, 52, 53);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (53, 53, 54);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (54, 54, 55);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (55, 55, 56);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (56, 56, 57);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (57, 57, 58);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (58, 58, 59);
INSERT INTO HasDetails (MeetingID, TUserID, LUserID)
VALUES (59, 59, 10);

INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (10, 5, 'Great teacher', 10, 10);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (11, 4, 'Learned a lot', 11, 11);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (12, 3, 'It was okay', 12, 12);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (13, 5, 'Fantastic', 13, 13);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (14, 2, 'Boring', 14, 14);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (15, 1, 'Waste of time', 15, 15);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (16, 5, 'Very helpful', 16, 16);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (17, 4, 'Good pace', 17, 17);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (18, 5, 'Expert knowledge', 18, 18);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (19, 3, 'Average', 19, 19);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (20, 4, 'Would recommend', 20, 20);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (21, 5, 'Superb', 21, 21);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (22, 2, 'Too fast', 22, 22);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (23, 5, 'Excellent', 23, 23);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (24, 3, 'Decent', 24, 24);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (25, 4, 'Solid lesson', 25, 25);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (26, 5, 'Loved it', 26, 26);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (27, 1, 'Terrible', 27, 27);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (28, 4, 'Pretty good', 28, 28);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (29, 5, 'Amazing', 29, 29);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (30, 3, 'Fine', 30, 30);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (31, 2, 'Confusing', 31, 31);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (32, 5, 'Insightful', 32, 32);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (33, 4, 'Helpful tips', 33, 33);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (34, 5, 'Great energy', 34, 34);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (35, 3, 'Okay', 35, 35);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (36, 4, 'Good content', 36, 36);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (37, 5, 'Perfect', 37, 37);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (38, 2, 'Did not understand', 38, 38);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (39, 4, 'Clear explanation', 39, 39);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (40, 5, 'Best teacher', 40, 40);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (41, 3, 'Standard', 41, 41);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (42, 1, 'Awful', 42, 42);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (43, 5, 'Very engaging', 43, 43);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (44, 4, 'Productive', 44, 44);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (45, 5, 'Top notch', 45, 45);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (46, 3, 'Middle of the road', 46, 46);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (47, 4, 'Very nice', 47, 47);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (48, 5, 'Highly recommend', 48, 48);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (49, 2, 'Unprepared', 49, 49);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (50, 4, 'Good value', 50, 50);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (51, 5, 'Fun session', 51, 51);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (52, 3, 'Could be better', 52, 52);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (53, 5, 'Outstanding', 53, 53);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (54, 4, 'Informative', 54, 54);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (55, 2, 'Too noisy', 55, 55);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (56, 5, 'Great listener', 56, 56);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (57, 4, 'Good practice', 57, 57);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (58, 1, 'Bad attitude', 58, 58);
INSERT INTO SessionReview (ReviewID, Rating, SessionComment, SessionID, MeetingID)
VALUES (59, 5, 'Life changing', 59, 59);

COMMIT;