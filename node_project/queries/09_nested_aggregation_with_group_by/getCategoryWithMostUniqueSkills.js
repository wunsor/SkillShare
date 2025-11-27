const oracledb = require("oracledb");
const { withOracleDB } = require("../../db");

async function getCategoryWithMostUniqueSkills() {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute(`
        SELECT *
        FROM (SELECT Category, COUNT(*) AS categoryCount
              FROM Skills
              WHERE Category IS NOT NULL
              GROUP BY Category
              HAVING COUNT(*) >= ALL (SELECT COUNT(*)
                                      FROM Skills
                                      WHERE Category IS NOT NULL
                                      GROUP BY Category)) resultSet
        WHERE ROWNUM = 1
      `, [],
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
  getCategoryWithMostUniqueSkills,
};