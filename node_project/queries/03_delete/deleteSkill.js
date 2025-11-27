const oracledb = require("oracledb");
const { withOracleDB } = require("../../db");

async function deleteSkill(userID, skillName) {
  try {
    await withOracleDB(async (connection) => {
      await connection.execute(
        `DELETE FROM Learns WHERE UserID = :id AND SkillName = :skillName`,
        [parseInt(userID), skillName],
        { autoCommit: true }
      );

      await connection.execute(
        `DELETE FROM Teaches WHERE UserID = :id AND SkillName = :skillName`,
        [parseInt(userID), skillName],
        { autoCommit: true }
      );
    });
    return true; // <-- return true if no error
  } catch (err) {
    console.error(err);
    return false; // <-- return false if something went wrong
  }
}


// async function deleteSkill(userID, skillName) {
//   await withOracleDB(async (connection) => {
//     await connection.execute(
//       ` DELETE
//         FROM Learns
//         WHERE UserID = :id
//           AND SkillName = :skillName`,
//       [parseInt(userID), skillName],
//       { autoCommit: true },
//     );

//     await connection.execute(
//       ` DELETE
//         FROM Teaches
//         WHERE UserID = :id
//           AND SkillName = :skillName`,
//       [parseInt(userID), skillName],
//       { autoCommit: true },
//     );

//     return true;
//   }).catch(() => {
//     return false;
//   });

//   return null;
// }

module.exports = {
  deleteSkill,
};