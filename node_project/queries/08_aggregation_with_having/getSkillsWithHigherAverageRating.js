const oracledb = require("oracledb");
const { withOracleDB } = require("../../db");

async function getSkillsWithHigherAverageRating(rating) {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute(`
        SELECT SkillName, AVG(TeachingProficiency) averageTeachingProficiency
        FROM Teaches
        GROUP BY SkillName
        HAVING AVG(TeachingProficiency) > :avg_rating
      `, [rating],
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
  getSkillsWithHigherAverageRating,
};