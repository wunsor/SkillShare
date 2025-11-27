const oracledb = require("oracledb");
const { withOracleDB } = require("../../db");

async function getCertificates(userID) {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute(`
        SELECT c.CertificateID, c.Title, c.IssuedDate
        FROM Users u,
             Certificate c
        WHERE u.UserID = c.UserID
          AND u.UserID = :userID
      `, [parseInt(userID)],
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
  getCertificates,
};