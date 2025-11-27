const express = require("express");
const appService = require("./appService");
const router = express.Router();

// ----------------------------------------------------------
// API endpoints
// Modify or extend these routes based on your project's needs.
router.get("/check-db-connection", async (req, res) => {
  const isConnect = await appService.testOracleConnection();
  if (isConnect) {
    res.send("connected");
  } else {
    res.send("unable to connect");
  }
});

// users stuff
// query 1: insert
router.post("/create-user", async (req, res) => {
  try {
    const { id, name, phone, language, booleanIsTeacher, booleanIsLearner } = req.body;
    // Insert user
    const insertUserRes = await appService.insertUserWithContactAndLanguage(id, name, phone, language);
    if (!insertUserRes) return res.status(500).json({ success: false, msg: "User already exists." });

    // Validate user type
    if (!booleanIsTeacher && !booleanIsLearner) return res.status(400).json({
      success: false,
      msg: "User must be teacher or learner",
    });

    // Insert user types
    if (booleanIsTeacher) {
      const insertTeacherRes = await appService.insertUserType("Teacher", id);
      if (!insertTeacherRes) return res.status(500).json({ success: false, msg: "Insert teacher failed" });
    }

    if (booleanIsLearner) {
      const insertLearnerRes = await appService.insertUserType("Learner", id);
      if (!insertLearnerRes) return res.status(500).json({ success: false, msg: "Insert learner failed" });
    }

    return res.status(200).json({ success: true });
  } catch (err) {
    console.error("Error in /create-user:", err);
    return res.status(500).json({ success: false, msg: err.message || "Unknown internal server error" });
  }
});

// also a insert query
router.post("/user-data", async (req, res) => {
  const { id, availableDays, availableTimeSlots, timeZone, teachingSkills, learningSkills } = req.body;

  try {
    // Insert availability
    const availInserted = await appService.insertIsAvailable(availableTimeSlots, availableDays, timeZone, id);
    if (!availInserted) {
      return res.status(500).json({ success: false, msg: "Error inserting availability" });
    }

    const teachingRes = await appService.insertTeachingSkills(id, teachingSkills);
    if (!teachingRes) return res.status(500).json({ success: false, msg: "Error inserting teaching skills" });

    const learningRes = await appService.insertLearningSkills(id, learningSkills);
    if (!learningRes) return res.status(500).json({ success: false, msg: "Error inserting learning skills" });

    return res.status(200).json({ success: true });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ success: false, msg: err.message || "Unknown internal server error" });
  }
});


// Fetch user info for login
router.get('/login-user', async (req, res) => {
    const userID = parseInt(req.query.userID, 10);

    if (!userID) return res.status(400).json({ success: false, msg: 'UserID required' });

    try {
        const userData = await withOracleDB(async (connection) => {
            // Get basic info
            const userResult = await connection.execute(
                `SELECT u.UserID, c.Name
                 FROM Users u
                 JOIN ContactNames c ON u.PhoneContact = c.PhoneContact
                 WHERE u.UserID = :id`,
                { id: userID }
            );

            if (userResult.rows.length === 0) return null;

            const user = { id: userResult.rows[0][0], name: userResult.rows[0][1] };

            // Get teaching skills
            const teachResult = await connection.execute(
                `SELECT SkillName, TeachingProficiency
                 FROM Teaches
                 WHERE UserID = :id`,
                { id: userID }
            );
            const teachingSkills = {};
            teachResult.rows.forEach(row => { teachingSkills[row[0]] = row[1]; });

            // Get learning skills
            const learnResult = await connection.execute(
                `SELECT SkillName, DesiredProficiency
                 FROM Learns
                 WHERE UserID = :id`,
                { id: userID }
            );
            const learningSkills = {};
            learnResult.rows.forEach(row => { learningSkills[row[0]] = row[1]; });

            return { ...user, teachingSkills, learningSkills };
        });

        if (!userData) return res.status(404).json({ success: false, msg: 'User not found' });

        return res.json({ success: true, data: userData });
    } catch (err) {
        console.error('Login fetch error:', err);
        return res.status(500).json({ success: false, msg: 'Server error' });
    }
});

module.exports = router;

// query 2: update
router.put("/update-user-name", async (req, res) => {
  const { oldName, newName } = req.body;
  const updateResult = await appService.updateUserName(oldName, newName);
  if (updateResult) {
    res.json({ success: true });
  } else {
    res.status(500).json({ success: false });
  }
});

// query 3: delete
router.delete("/delete-skill", async (req, res) => {
  const { id, skillName } = req.body;
  const out = await appService.deleteSkill(id, skillName);
  if (out) {
    res.json({ success: true });
  } else {
    res.status(500).json({ success: false });
  }
});


// query 4: selection
router.get("/certificates", async (req, res) => {
  const {
    userID,
  } = req.query;

  const tableContent = await appService.getCertificates(userID);
  res.json({ data: tableContent });
});

// query 5: projection TODO
router.get("/view-pairing-info", async (req, res) => {
  const {
    userID,
    meetingID,
    meetingTime,
    locationName,
    partnerName,
    partnerContact,
  } = req.query;

  const wantedColumns = {
    "MEETINGID": meetingID,
    "MEETINGTIME": meetingTime,
    "LOCATIONNAME": locationName,
    "PARTNERNAME": partnerName,
    "PARTNERCONTACT": partnerContact,
  };

  const tableContent = await appService.getPairingInfo(userID, wantedColumns);
  res.json({ data: tableContent });
});

// query 6: joins
router.get("/selected-users", async (req, res) => {
  const {
    availableDay,
    skillName,
    booleanIsTeacher,
  } = req.query;

  let userType;
  if (booleanIsTeacher === true) {
    userType = "Teacher";
  } else {
    userType = "Learner";
  }
  if (userType === "") {
    res.status(500).json({
      success: false,
    });
  }

  const tableContent = await appService.getUsers(availableDay, skillName, userType);
  res.json({ data: tableContent });
});

// query 7: aggregation with GROUP BY
// returns the number of users by skill
router.get("/get-users-by-skills", async (req, res) => {
  const tableContent = await appService.groupBySkill();
  res.json({ data: tableContent });
});

// query 8: aggregation with HAVING
router.get("/get-skills-with-higher-average-rating", async (req, res) => {
  const {
    rating,
  } = req.query;

  const tableContent = await appService.getSkillsWithHigherAverageRating(rating);
  res.json({ data: tableContent });
});

// query 9: nested aggregation with GROUP BY
router.get("/get-category-with-most-unique-skills", async (req, res) => {
  const tableContent = await appService.getCategoryWithMostUniqueSkills();
  res.json({ data: tableContent });
});

// query 10: division
router.get("/teachers-who-teach-all", async (req, res) => {
  const tableContent = await appService.getTeacherTeachingAll();
  res.json({ data: tableContent });
});

module.exports = router;
