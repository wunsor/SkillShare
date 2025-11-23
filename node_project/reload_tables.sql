-- DROP TABLE SessionReview;
-- DROP TABLE MeetingSession;
-- DROP TABLE HasDetails;
-- DROP TABLE PairingDetails;
-- DROP TABLE PostalAddress;
-- DROP TABLE AddressPostalCodes;
-- DROP TABLE Learns;
-- DROP TABLE Teaches;
-- DROP TABLE Skills;
-- DROP TABLE Paired;
-- DROP TABLE Learner;
-- DROP TABLE Teacher;
-- DROP TABLE Certificate;
-- DROP TABLE Speaks;
-- DROP TABLE Languages;
-- DROP TABLE IsAvailable;
-- DROP TABLE Availability;
-- DROP TABLE Users;
-- DROP TABLE ContactNames;


-- ContactName(PhoneContact: integer, Name : varchar)
CREATE TABLE ContactNames
(
  PhoneContact integer PRIMARY KEY,
  Name         varchar(255)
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
INSERT INTO Users (UserID, PhoneContact)
VALUES (1, 6041111111);
INSERT INTO Users (UserID, PhoneContact)
VALUES (2, 6042222222);
INSERT INTO Users (UserID, PhoneContact)
VALUES (3, 6043333333);
INSERT INTO Users (UserID, PhoneContact)
VALUES (4, 6044444444);
INSERT INTO Users (UserID, PhoneContact)
VALUES (5, 6045555555);


-- 5 Availabilities
-- INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
-- VALUES (1, 'Mon', 'PST', 'Open');
-- INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
-- VALUES (2, 'Tue', 'PST', 'Open');
-- INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
-- VALUES (3, 'Wed', 'EST', 'Booked');
-- INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
-- VALUES (4, 'Thu', 'PST', 'Open');
-- INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
-- VALUES (5, 'Fri', 'PST', 'Cancelled');

BEGIN
  FOR d IN ('Mon','Tue','Wed','Thu','Fri','Sat','Sun') LOOP
    FOR s IN 0..9 LOOP
      FOR tz IN ('PST','EST','MST','CST', 'IST', 'UTC') LOOP  -- include all timezones you plan to support
        BEGIN
          INSERT INTO Availability (AvailableSlot, AvailableDay, Timezone, SlotStatus)
          VALUES (s, d, tz, 'Open');
        EXCEPTION
          WHEN DUP_VAL_ON_INDEX THEN
            NULL; -- skip if already exists
        END;
      END LOOP;
    END LOOP;
  END LOOP;
END;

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
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 1);
INSERT INTO Speaks (languageName, UserID)
VALUES ('english', 2);
INSERT INTO Speaks (languageName, UserID)
VALUES ('french', 2);
INSERT INTO Speaks (languageName, UserID)
VALUES ('spanish', 3);
INSERT INTO Speaks (languageName, UserID)
VALUES ('hindi', 4);
INSERT INTO Speaks (languageName, UserID)
VALUES ('russian', 5);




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

