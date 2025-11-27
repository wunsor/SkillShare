const oracledb = require("oracledb");
const { withOracleDB } = require("../../db");

async function fetchUserByID(userID) {
    return await withOracleDB(async (connection) => {
        // Get basic info
        const userResult = await connection.execute(
            `SELECT u.UserID, c.Name
             FROM Users u
             JOIN ContactNames c ON u.PhoneContact = c.PhoneContact
             WHERE u.UserID = :id`,
            { id: userID }
        );

        if (userResult.rows.length === 0) return null;

        const user = { id: userResult.rows[0][0], name: userResult.rows[0][1] };

        // Get teaching skills
        const teachResult = await connection.execute(
            `SELECT SkillName, TeachingProficiency
             FROM Teaches
             WHERE UserID = :id`,
            { id: userID }
        );
        const teachingSkills = {};
        teachResult.rows.forEach(row => { teachingSkills[row[0]] = row[1]; });

        // Get learning skills
        const learnResult = await connection.execute(
            `SELECT SkillName, DesiredProficiency
             FROM Learns
             WHERE UserID = :id`,
            { id: userID }
        );
        const learningSkills = {};
        learnResult.rows.forEach(row => { learningSkills[row[0]] = row[1]; });

        return { ...user, teachingSkills, learningSkills };
    });
}

module.exports = {
  fetchUserByID
};