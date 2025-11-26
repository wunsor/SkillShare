const oracledb = require("oracledb");
const loadEnvFile = require("./utils/envUtil");

const envVariables = loadEnvFile("./.env");

// Database configuration setup. Ensure your .env file has the required database credentials.
const dbConfig = {
  user: envVariables.ORACLE_USER,
  password: envVariables.ORACLE_PASS,
  connectString: `${envVariables.ORACLE_HOST}:${envVariables.ORACLE_PORT}/${envVariables.ORACLE_DBNAME}`,
  poolMin: 1,
  poolMax: 3,
  poolIncrement: 1,
  poolTimeout: 60,
};

// initialize connection pool
async function initializeConnectionPool() {
  try {
    await oracledb.createPool(dbConfig);
    console.log("Connection pool started");
  } catch (err) {
    console.error("Initialization error: " + err.message);
  }
}

async function closePoolAndExit() {
  console.log("\nTerminating");
  try {
    await oracledb.getPool().close(10); // 10 seconds grace period for connections to finish
    console.log("Pool closed");
    process.exit(0);
  } catch (err) {
    console.error(err.message);
    process.exit(1);
  }
}

initializeConnectionPool();

process.once("SIGTERM", closePoolAndExit).once("SIGINT", closePoolAndExit);

// ----------------------------------------------------------
// Wrapper to manage OracleDB actions, simplifying connection handling.
async function withOracleDB(action) {
  let connection;
  try {
    connection = await oracledb.getConnection(); // Gets a connection from the default pool
    return await action(connection);
  } catch (err) {
    console.error(err);
    throw err;
  } finally {
    if (connection) {
      try {
        await connection.close();
      } catch (err) {
        console.error(err);
      }
    }
  }
}

// ----------------------------------------------------------
// Core functions for database operations
// Modify these functions, especially the SQL queries, based on your project's requirements and design.
async function testOracleConnection() {
  return await withOracleDB(async (connection) => {
    return true;
  }).catch(() => {
    return false;
  });
}

async function insertUserWithContactAndLanguage(id, name, phone, language) {
  return await withOracleDB(async (connection) => {
    try {
      // Insert into ContactNames
      try {
        const contactRes = await connection.execute(
          `INSERT INTO ContactNames (PhoneContact, Name) VALUES (:phone, :name)`,
          {phone, name}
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
          `INSERT INTO Users (UserID, PhoneContact) VALUES (:id, :phone)`,
          {id, phone}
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
          `INSERT INTO Speaks (UserID, LanguageName) VALUES (:id, :language)`,
          {id, language}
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

async function insertIsAvailable(availableTime, availableDays, timeZone, userID) {
  const availableDaysArr = availableDays.split("");
  const availableTimeArr = availableTime.split("");

  const dayMap = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  for (const day of availableDaysArr) {
    if (!"0123456".includes(day)) return false;
  }

  for (const time of availableTimeArr) {
    if (!"0123456789".includes(time)) return false;
  }

  if (timeZone.length !== 3) return false;

  for (const day of availableDaysArr) {
    const dayStr = dayMap[parseInt(day)];
    for (const time of availableTimeArr) {
      const res = await withOracleDB(async (connection) => {
        const result = await connection.execute(
          `INSERT INTO IsAvailable (AvailableSlot, AvailableDay, Timezone, UserID)
           VALUES (:availableSlot, :availableDay, :timezone, :userID)`,
          {
            availableSlot: parseInt(time),
            availableDay: dayStr,
            timezone: timeZone,
            userID: parseInt(userID)
          },
          { autoCommit: true }
        );
        return result.rowsAffected && result.rowsAffected > 0;
      }).catch((err) => {
        console.error('Insert error:', err);  // Add logging
        return false;
      });

      if (!res) return false;
    }
  }

  return true;
}

// Helper to ensure a skill exists in Skills table
async function ensureSkillExists(skillName, description = '', category = '') {
    return await withOracleDB(async (connection) => {
        return await connection.execute(
            `INSERT INTO Skills (SkillName, Description, Category)
             SELECT :skill, :skillDesc, :cat FROM dual
             WHERE NOT EXISTS (
                 SELECT 1 FROM Skills WHERE SkillName = :skillNameCheck
             )`,
            { skill: skillName, skillDesc: description, cat: category, skillNameCheck: skillName},
            { autoCommit: true }
        );
    });
}

// Helper to insert teaching skills
async function insertTeachingSkills(userID, teachingSkills) {
    for (const [skillName, prof] of Object.entries(teachingSkills)) {
        // Ensure skill exists first
        await ensureSkillExists(skillName);

        // Then insert into Teaches
        const result = await withOracleDB(async (connection) => {
            return await connection.execute(
                `INSERT INTO Teaches (UserID, TeachingProficiency, SkillName)
                 VALUES (:userID, :prof, :skill)`,
                { userID: parseInt(userID), prof, skill: skillName },
                { autoCommit: true }
            );
        }).catch(() => false);

        if (!result) return false;
    }
    return true;
}

// Helper to insert learning skills
async function insertLearningSkills(userID, learningSkills) {
    for (const [skillName, prof] of Object.entries(learningSkills)) {
        // Ensure skill exists first
        await ensureSkillExists(skillName);

        // Then insert into Learns
        const result = await withOracleDB(async (connection) => {
            return await connection.execute(
                `INSERT INTO Learns (UserID, DesiredProficiency, SkillName)
                 VALUES (:userID, :prof, :skill)`,
                { userID: parseInt(userID), prof, skill: skillName},
                { autoCommit: true }
            );
        }).catch(() => false);

        if (!result) return false;
    }
    return true;
}

async function updateUserName(oldName, newName) {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute(
      ` UPDATE ContactNames
        SET name= :newName
        where name = :oldName`,
      [newName, oldName],
      { autoCommit: true },
    );

    return result.rowsAffected && result.rowsAffected > 0;
  }).catch(() => {
    return false;
  });
}

async function deleteSkill(userID, skillName) {
  await withOracleDB(async (connection) => {
    await connection.execute(
      ` DELETE
        FROM Learns
        WHERE UserID = :id
          AND SkillName = :skillName`,
      [parseInt(userID), skillName],
      { autoCommit: true },
    );

    await connection.execute(
      ` DELETE
        FROM Teaches
        WHERE UserID = :id
          AND SkillName = :skillName`,
      [parseInt(userID), skillName],
      { autoCommit: true },
    );

    return true;
  }).catch(() => {
    return false;
  });

  return null;
}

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

async function getCertificates(userID) {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute(`
      SELECT c.CertificateID, c.Title, c.IssuedDate
      FROM Users u,
           Certificate c
      WHERE u.UserID = c.UserID
        AND u.UserID = :userID
    `, [parseInt(userID)]);
    return result.rows;
  }).catch(() => {
    return [];
  });
}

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

async function getSkillsWithHigherAverageRating(rating) {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute(`
      SELECT SkillName, AVG(TeachingProficiency)
      FROM Teaches
      GROUP BY SkillName
      HAVING AVG(TeachingProficiency) > :avg_rating;
    `, [rating]);
    return result.rows;
  }).catch(() => {
    return [];
  });
}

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

async function getTeacherTeachingAll() {
    return await withOracleDB(async (connection) => {
      const result = await connection.execute(`
            SELECT T.UserID
            FROM Teacher T
            WHERE NOT EXISTS (
                SELECT S.SkillName
                FROM Skills S
                MINUS
                SELECT TE.SkillName
                FROM Teaches TE
                WHERE TE.UserID = T.UserID
            );`
        );
      return result.rows;
    }).catch(() => {
      return [];
    });
  }

// projection query
async function getPairingInfo(userID, wantedColumns) {
  return await withOracleDB(async (connection) => {
    const names = [
      "MEETINGID",
      "MEETINGTIME",
      "LOCATIONNAME",
      "PARTNERNAME",
      "PARTNERCONTACT"
    ].filter(name => {
      console.log(name)
      console.log(wantedColumns[name])
      return wantedColumns[name] !== "1"
    })

    const result = await connection.execute(`
        SELECT
          pd.MeetingID,
          pd.MeetingTime,
          pd.LocationName,
          u.Name AS PartnerName,
          u.PhoneContact AS PartnerContact
        FROM PairingDetails pd
               JOIN HasDetails hd ON pd.MeetingID = hd.MeetingID
               JOIN Users u ON (hd.TUserID = u.UserID OR hd.LUserID = u.UserID)
        WHERE (hd.TUserID = :userID OR hd.LUserID = :userID) AND u.UserID != :userID
      `,
      [parseInt(userID)],
      {
        outFormat: oracledb.OBJECT // Return the result as Object
      }
    );

    let res = result.rows
    for (const name of names) {
      res = result.rows.map(row => {
        row[name] = null;
        return row;
      })
    }

    return res
  }).catch(() => {
    return [];
  });
}

module.exports = {
  testOracleConnection,
  insertUserWithContactAndLanguage,
  insertUserType,
  insertIsAvailable,
  updateUserName,
  deleteSkill,
  getUsers,
  getCertificates,
  groupBySkill,
  getSkillsWithHigherAverageRating,
  getCategoryWithMostUniqueSkills,
  insertLearningSkills,
  insertTeachingSkills,
  getTeacherTeachingAll,
  getPairingInfo
};
