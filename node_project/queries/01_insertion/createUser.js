const oracledb = require("oracledb");
const { withOracleDB } = require("../../db");

async function insertUserWithContactAndLanguage(id, name, phone, language) {
  return await withOracleDB(async (connection) => {
    try {
      // Insert into ContactNames
      try {
        const contactRes = await connection.execute(
          `INSERT INTO ContactNames (PhoneContact, Name)
           VALUES (:phone, :name)`,
          { phone, name },
        );

        if (!contactRes.rowsAffected || contactRes.rowsAffected === 0) {
          throw new Error("No rows inserted into ContactNames");
        }
      } catch (err) {
        throw new Error(`Failed to insert into ContactNames: ${err.message}`);
      }

      // Insert into Users
      try {
        const userRes = await connection.execute(
          `INSERT INTO Users (UserID, PhoneContact)
           VALUES (:id, :phone)`,
          { id, phone },
        );

        if (!userRes.rowsAffected || userRes.rowsAffected === 0) {
          throw new Error("No rows inserted into Users");
        }
      } catch (err) {
        throw new Error(`Failed to insert into Users: ${err.message}`);
      }

      // Insert into Speaks
      try {
        const speakRes = await connection.execute(
          `INSERT INTO Speaks (UserID, LanguageName)
           VALUES (:id, :language)`,
          { id, language },
        );

        if (!speakRes.rowsAffected || speakRes.rowsAffected === 0) {
          throw new Error(`No rows inserted into Speaks for language ${language}`);
        }
      } catch (err) {
        throw new Error(`Failed to insert language ${language} into Speaks: ${err.message}`);
      }

      // Commit all changes
      await connection.commit();
      return true;

    } catch (err) {
      // Rollback if anything fails
      await connection.rollback();
      console.error("Transaction failed:", err.message);
      return false;
      // replace with throw err for more verbose error output;
    }
  });
}


// make sure userType is not user input
async function insertUserType(userType, id) {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute(
      `INSERT INTO ${userType} (UserID)
       VALUES (:id)`,
      [id],
      { autoCommit: true },
    );

    return result.rowsAffected && result.rowsAffected > 0;
  }).catch(() => {
    return false;
  });
}

module.exports = {
  insertUserWithContactAndLanguage,
  insertUserType,
};