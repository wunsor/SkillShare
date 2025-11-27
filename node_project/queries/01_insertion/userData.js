const oracledb = require("oracledb");
const { withOracleDB } = require("../../db");

async function insertIsAvailable(availableTime, availableDays, timeZone, userID) {
  const availableDaysArr = availableDays.split("");
  const availableTimeArr = availableTime.split("");

  const dayMap = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

  for (const day of availableDaysArr) {
    if (!"0123456".includes(day)) return false;
  }

  for (const time of availableTimeArr) {
    if (!"0123456789".includes(time)) return false;
  }

  if (timeZone.length !== 3) return false;

  for (const day of availableDaysArr) {
    const dayStr = dayMap[parseInt(day)];
    for (const time of availableTimeArr) {
      const res = await withOracleDB(async (connection) => {
        const result = await connection.execute(
          `INSERT INTO IsAvailable (AvailableSlot, AvailableDay, Timezone, UserID)
           VALUES (:availableSlot, :availableDay, :timezone, :userID)`,
          {
            availableSlot: parseInt(time),
            availableDay: dayStr,
            timezone: timeZone,
            userID: parseInt(userID),
          },
          { autoCommit: true },
        );
        return result.rowsAffected && result.rowsAffected > 0;
      }).catch((err) => {
        console.error("Insert error:", err);  // Add logging
        return false;
      });

      if (!res) return false;
    }
  }

  return true;
}

// Helper to ensure a skill exists in Skills table
async function ensureSkillExists(skillName, description = "", category = "") {
  return await withOracleDB(async (connection) => {
    return await connection.execute(
      `INSERT INTO Skills (SkillName, Description, Category)
       SELECT :skill, :skillDesc, :cat
       FROM dual
       WHERE NOT EXISTS (SELECT 1
                         FROM Skills
                         WHERE SkillName = :skillNameCheck)`,
      { skill: skillName, skillDesc: description, cat: category, skillNameCheck: skillName },
      { autoCommit: true },
    );
  });
}

// Helper to insert teaching skills
async function insertTeachingSkills(userID, teachingSkills) {
  for (const [skillName, prof] of Object.entries(teachingSkills)) {
    // Ensure skill exists first
    await ensureSkillExists(skillName);

    // Then insert into Teaches
    const result = await withOracleDB(async (connection) => {
      return await connection.execute(
        `INSERT INTO Teaches (UserID, TeachingProficiency, SkillName)
         VALUES (:userID, :prof, :skill)`,
        { userID: parseInt(userID), prof, skill: skillName },
        { autoCommit: true },
      );
    }).catch(() => false);

    if (!result) return false;
  }
  return true;
}

// Helper to insert learning skills
async function insertLearningSkills(userID, learningSkills) {
  for (const [skillName, prof] of Object.entries(learningSkills)) {
    // Ensure skill exists first
    await ensureSkillExists(skillName);

    // Then insert into Learns
    const result = await withOracleDB(async (connection) => {
      return await connection.execute(
        `INSERT INTO Learns (UserID, DesiredProficiency, SkillName)
         VALUES (:userID, :prof, :skill)`,
        { userID: parseInt(userID), prof, skill: skillName },
        { autoCommit: true },
      );
    }).catch(() => false);

    if (!result) return false;
  }
  return true;
}

module.exports = {
  insertIsAvailable,
  insertTeachingSkills,
  insertLearningSkills,
};