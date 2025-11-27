const oracledb = require("oracledb");
const { withOracleDB } = require("../../db");

// projection query
async function getPairingInfo(userID, wantedColumns) {
  return await withOracleDB(async (connection) => {
    const names = [
      "MEETINGID",
      "MEETINGTIME",
      "LOCATIONNAME",
      "PARTNERNAME",
      "PARTNERCONTACT",
    ].filter(name => {
      console.log(name);
      console.log(wantedColumns[name]);
      return wantedColumns[name] !== "1";
    });

    const result = await connection.execute(`
        SELECT pd.MeetingID,
               pd.MeetingTime,
               pd.LocationName,
               u.Name         AS PartnerName,
               u.PhoneContact AS PartnerContact
        FROM PairingDetails pd
               JOIN HasDetails hd ON pd.MeetingID = hd.MeetingID
               JOIN Users u ON (hd.TUserID = u.UserID OR hd.LUserID = u.UserID)
        WHERE (hd.TUserID = :userID OR hd.LUserID = :userID)
          AND u.UserID != :userID
      `,
      [parseInt(userID)],
      {
        outFormat: oracledb.OBJECT, // Return the result as Object
      },
    );

    let res = result.rows;
    for (const name of names) {
      res = result.rows.map(row => {
        row[name] = null;
        return row;
      });
    }

    return res;
  }).catch(() => {
    return [];
  });
}

module.exports = {
  getPairingInfo,
};