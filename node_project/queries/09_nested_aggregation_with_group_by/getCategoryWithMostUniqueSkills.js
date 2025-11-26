const oracledb = require("oracledb");
const { withOracleDB } = require("../../db");

async function getCategoryWithMostUniqueSkills() {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute(`
      SELECT *
      FROM (SELECT Category, COUNT(*)
            FROM Skills
            GROUP BY Category
            HAVING COUNT(*) >= ALL (SELECT COUNT(*)
                                    FROM Skills
                                    GROUP BY Category)) resultSet
      WHERE ROWNUM = 1;
    `);
    return result.rows;
  }).catch(() => {
    return [];
  });
}

module.exports = {
  getCategoryWithMostUniqueSkills,
};