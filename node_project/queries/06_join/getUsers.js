const oracledb = require("oracledb");
const { withOracleDB } = require("../../db");

async function getUsers(availableDay, skillName, userType) {
  if (userType === "Teacher") {
    return await withOracleDB(async (connection) => {
      const result = await connection.execute(
        `SELECT cn.Name
         FROM ContactNames cn,
              Users u,
              IsAvailable a,
              Teacher ut,
              Teaches t
         WHERE cn.PhoneContact = u.PhoneContact
           AND u.UserID = a.UserID
           AND u.UserID = ut.UserID
           AND ut.UserID = t.UserID
           AND a.availableDate = :availableDate
           AND t.SkillName = :skillName
        `,
        [parseInt(availableDay), skillName],
      );
      return result.rows;
    }).catch(() => {
      return [];
    });
  } else {
    return await withOracleDB(async (connection) => {
      const result = await connection.execute(
        `SELECT cn.Name
         FROM ContactNames cn,
              Users u,
              IsAvailable a,
              Learner ut,
              Learns l
         WHERE cn.PhoneContact = u.PhoneContact
           AND u.UserID = a.UserID
           AND u.UserID = ut.UserID
           AND ut.UserID = l.UserID
           AND a.availableDate = :availableDate
           AND l.SkillName = :skillName
        `,
        [parseInt(availableDay), skillName],
      );
      return result.rows;
    }).catch(() => {
      return [];
    });
  }
}

module.exports = {
  getUsers,
};