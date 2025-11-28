const oracledb = require("oracledb");
const { withOracleDB } = require("../../db");

async function getTeacherTeachingAll() {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute(`
        SELECT U.Name
        FROM Teacher T,
             Users U
        WHERE T.UserID = U.UserID
          AND NOT EXISTS (SELECT S.SkillName
                          FROM Skills S
          MINUS
          SELECT TE.SkillName
          FROM Teaches TE
          WHERE TE.UserID = T.UserID)
      `,
    );
    return result.rows;
  }).catch(() => {
    return [];
  });
}

module.exports = {
  getTeacherTeachingAll,
};