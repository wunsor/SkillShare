const express = require("express");
const appService = require("./appService");
const { 
  insertUserWithContactAndLanguage, 
  insertUserType, 
  insertIsAvailable 
} = require("./appService");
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

router.post("/create-user", async (req, res) => {
  try {
    const { id, name, phone, language, booleanIsTeacher, booleanIsLearner } = req.body;

    // Insert user
    const insertUserRes = await insertUserWithContactAndLanguage(id, name, phone, language);
    if (!insertUserRes) return res.status(500).json({ success: false, msg: "User already exists." });

    // Validate user type
    if (!booleanIsTeacher && !booleanIsLearner) return res.status(400).json({ success: false, msg: "User must be teacher or learner" });

    // Insert user types
    if (booleanIsTeacher) {
      const insertTeacherRes = await insertUserType("Teacher", id);
      if (!insertTeacherRes) return res.status(500).json({ success: false, msg: "Insert teacher failed" });
    }

    if (booleanIsLearner) {
      const insertLearnerRes = await insertUserType("Learner", id);
      if (!insertLearnerRes) return res.status(500).json({ success: false, msg: "Insert learner failed" });
    }

    return res.status(200).json({ success: true });
  } catch (err) {
    console.error("Error in /create-user:", err);
    return res.status(500).json({ success: false, msg: err.message || "Unknown internal server error"});
  }
});

// router.post("/create-user", async (req, res) => {
//   const {
//     id,
//     name,
//     phone,
//     language,
//     booleanIsTeacher,
//     booleanIsLearner,
//     availableDays,
//     availableTimeSlots,
//     timeZone,
//   } = req.body;

//   // We need to insert user before anything else
//   const insertUserRes = await insertUser(id, name, phone);
//   if (!insertUserRes) {
//     res.status(500).json({
//       success: false,
//     });
//   }
//   // A user can be BOTH a teacher and a learner
//   if (!booleanIsTeacher && ! booleanIsLearner) {
//     res.status(500).json({
//       success: false,
//     });
//   }
//   if (booleanIsTeacher === true) {
//     const insertUserTypeRes = await insertUserType("Teacher", id);
//     if (!insertUserTypeRes) {
//     res.status(500).json({
//       success: false,
//     });
//     }
//   }
//   if (booleanIsLearner === true) {
//     const insertUserTypeRes = await insertUserType("Learner", id);
//     if (!insertUserTypeRes) {
//     res.status(500).json({
//       success: false,
//     });
//     }
//   }

//   // Insert Time slots
//   const insertIsAvailableRes = await insertIsAvailable(availableTimeSlots, availableDays, timeZone, id);
//   if (!insertIsAvailableRes) {
//     res.status(500).json({
//       success: false,
//     });
//   }

//   res.status(200).json({ success: true });
// });


router.put("/update-user-name", async (req, res) => {
  const { oldName, newName } = req.body;
  const updateResult = await appService.updateUserName(oldName, newName);
  if (updateResult) {
    res.json({ success: true });
  } else {
    res.status(500).json({ success: false });
  }
});

router.delete("/delete-skill", async (req, res) => {
  const { userID, skillName } = req.body;
  await appService.deleteSkill(userID, skillName);
  res.status(204);
});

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

router.get("/certificates", async (req, res) => {
  const {
    userID,
  } = req.query;

  const tableContent = await appService.getCertificates(userID);
  res.json({ data: tableContent });
});

// returns the number of users by skill
router.get("/get-users-by-skills", async (req, res) => {
  const tableContent = await appService.groupBySkill();
  res.json({ data: tableContent });
});

router.get("/get-skills-with-higher-average-rating", async (req, res) => {
  const {
    rating,
  } = req.query;

  const tableContent = await appService.getSkillsWithHigherAverageRating(rating);
  res.json({ data: tableContent });
});

router.get("/get-category-with-most-unique-skills", async (req, res) => {
  const tableContent = await appService.getCategoryWithMostUniqueSkills();
  res.json({ data: tableContent });
});

module.exports = router;
