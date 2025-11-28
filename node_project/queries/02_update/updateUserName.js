const oracledb = require("oracledb");
const { withOracleDB } = require("../../db");

async function updateUserName(oldName, newName, newPhone) {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute(
      `UPDATE Users
       SET Name         = :newName,
           PhoneContact = :newPhone
       WHERE Name = :oldName`,
      [newName, parseInt(newPhone), oldName],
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