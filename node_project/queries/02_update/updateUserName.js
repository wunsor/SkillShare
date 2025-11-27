const oracledb = require("oracledb");
const { withOracleDB } = require("../../db");

async function updateUserName(oldName, newName) {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute(
      ` UPDATE ContactNames
        SET name = :newName
        where name = :oldName`,
      [newName, oldName],
      { autoCommit: true },
    );

    return result.rowsAffected && result.rowsAffected > 0;
  }).catch(() => {
    return false;
  });
}

module.exports = {
  updateUserName,
};