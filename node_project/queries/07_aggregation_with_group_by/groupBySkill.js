const oracledb = require("oracledb");
const { withOracleDB } = require("../../db");

async function groupBySkill() {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute(`
      SELECT SkillName, COUNT(SkillName)
      FROM (SELECT * FROM Learns UNION SELECT * FROM Teaches)
      GROUP BY SkillName
    `);
    return result.rows;
  }).catch(() => {
    return [];
  });
}

module.exports = {
  groupBySkill,
};