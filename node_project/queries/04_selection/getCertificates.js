const oracledb = require("oracledb");
const { withOracleDB } = require("../../db");

function isDate(date) {
  return (new Date(date) !== "Invalid Date") && !isNaN(new Date(date));
}

function isComparision(comp) {
  return [">", "<", ">=", "<=", "="].some(x => x === comp);
}

function isOperator(op) {
  return ["AND", "OR"].some(x => x === op);
}

async function getCertificates(userID, date1, comp1, date2, comp2, operator) {
  // check arguments are valid to prevent SQL injection
  if (!isDate(date1) || !isDate(date2)) {
    return [];
  }

  if (!isComparision(comp1) || !isComparision(comp2)) {
    return [];
  }

  if (!isOperator(operator)) {
    return [];
  }

  return await withOracleDB(async (connection) => {
    const result = await connection.execute(`
      SELECT c.CertificateID, c.Title, c.IssuedDate
      FROM Users u,
           Certificate c
      WHERE u.UserID = c.UserID
        AND u.UserID = :userID
        AND (
        c.IssuedDate ${comp1} TO_DATE('${date1}', 'YYYY-MM-DD')
          ${operator}
          c.IssuedDate ${comp2} TO_DATE('${date2}', 'YYYY-MM-DD')
        )
    `, [parseInt(userID)]);

    return result.rows;
  }).catch(() => {
    return [];
  });
}

module.exports = {
  getCertificates,
};