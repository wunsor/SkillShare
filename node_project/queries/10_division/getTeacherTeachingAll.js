const oracledb = require("oracledb");
const { withOracleDB } = require("../../db");

async function getTeacherTeachingAll() {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute(`
        SELECT T.UserID
        FROM Teacher T
        WHERE NOT EXISTS (SELECT S.SkillName
                          FROM Skills S
          MINUS
          SELECT TE.SkillName
          FROM Teaches TE
          WHERE TE.UserID = T.UserID)`,
      [],
      {
        outFormat: oracledb.OBJECT, // Return the result as Object
      },
    );
    return result.rows;
  }).catch(() => {
    return [];
  });
}

module.exports = {
  getTeacherTeachingAll,
};