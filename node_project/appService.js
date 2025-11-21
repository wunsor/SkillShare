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

async function fetchDemotableFromDb() {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute("SELECT * FROM DEMOTABLE");
    return result.rows;
  }).catch(() => {
    return [];
  });
}

async function initiateDemotable() {
  return await withOracleDB(async (connection) => {
    try {
      await connection.execute(`DROP TABLE DEMOTABLE`);
    } catch (err) {
      console.log("Table might not exist, proceeding to create...");
    }

    const result = await connection.execute(`
      CREATE TABLE DEMOTABLE
      (
        id   NUMBER PRIMARY KEY,
        name VARCHAR2(20)
      )
    `);
    return true;
  }).catch(() => {
    return false;
  });
}

async function insertDemotable(id, name) {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute(
      `INSERT INTO DEMOTABLE (id, name)
       VALUES (:id, :name)`,
      [id, name],
      { autoCommit: true },
    );

    return result.rowsAffected && result.rowsAffected > 0;
  }).catch(() => {
    return false;
  });
}

async function updateNameDemotable(oldName, newName) {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute(
      `UPDATE DEMOTABLE
       SET name=:newName
       where name = :oldName`,
      [newName, oldName],
      { autoCommit: true },
    );

    return result.rowsAffected && result.rowsAffected > 0;
  }).catch(() => {
    return false;
  });
}

async function countDemotable() {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute("SELECT Count(*) FROM DEMOTABLE");
    return result.rows[0][0];
  }).catch(() => {
    return -1;
  });
}

async function insertPhoneContact(name, phone) {
  return await withOracleDB(async (connection) => {
    const result = await connection.execute(
      `INSERT INTO ContactNames (Name, PhoneContact)
       VALUES (:name, :phoneContact)`,
      [name, phone],
      { autoCommit: true },
    );

    return result.rowsAffected && result.rowsAffected > 0;
  }).catch(() => {
    return false;
  });
}

async function insertUser(id, phone) {
  const insertUserRes = await withOracleDB(async (connection) => {
    const result = await connection.execute(
      `INSERT INTO Users (UserID, PhoneContact)
       VALUES (:id, :phoneContact)`,
      [id, phone],
      { autoCommit: true },
    );

    return result.rowsAffected && result.rowsAffected > 0;
  }).catch(() => {
    return false;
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
  const availableTimeArr = availableDays.split("");

  // validate dates (can be between 0-6)
  for (const date of availableDaysArr) {
    if (!"0123456".split("").every(x => x != date)) {
      return false;
    }
  }

  // validate time (can be between 0-9)
  for (const time of availableTimeArr) {
    if (!"0123456789".split("").every(x => x != time)) {
      return false;
    }
  }

  if (timeZone.length != 3) {
    return false;
  }

  // wrote a nested for loop. my prospects of passing a leetcode interview just went to 0%
  for (const date of availableDaysArr) {
    for (const time of availableTimeArr) {
      const res = await withOracleDB(async (connection) => {
        const result = await connection.execute(
          `INSERT INTO IsAvailable
           VALUES (AvailableTime, AvailableDate, Timezone,
                   UserID) VALUES (:availableTime, :availableDate, :timeZone, userID)`,
          [parseInt(time), parseInt(date), timeZone, parseInt(userID)],
          { autoCommit: true },
        );

        return result.rowsAffected && result.rowsAffected > 0;
      }).catch(() => {
        return false;
      });

      if (!res) {
        return false;
      }
    }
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

module.exports = {
  testOracleConnection,
  fetchDemotableFromDb,
  initiateDemotable,
  insertDemotable,
  updateNameDemotable,
  countDemotable,
  insertUser,
  insertPhoneContact,
  insertUserType,
  insertIsAvailable,
  updateUserName,
  deleteSkill,
  getUsers,
  getCertificates,
  groupBySkill,
  getSkillsWithHigherAverageRating,
  getCategoryWithMostUniqueSkills,
};
