const oracledb = require("oracledb");
const { withOracleDB } = require("../../db");

async function deleteSkill(userID, skillName) {
  console.log("STARTED");

  return await withOracleDB(async (connection) => {
    await connection.execute(
      ` DELETE
        FROM Learns
        WHERE UserID = :id
          AND SkillName = :skillName`,
      [parseInt(userID), skillName],
      { autoCommit: true },
    );

    await connection.execute(
      ` DELETE
        FROM Teaches
        WHERE UserID = :id
          AND SkillName = :skillName`,
      [parseInt(userID), skillName],
      { autoCommit: true },
    );

    return true;
  }).catch(() => {
    return false;
  });
}

module.exports = {
  deleteSkill,
};