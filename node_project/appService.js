const {
  testOracleConnection,
} = require("./db");

const {
  insertUserWithContactAndLanguage,
  insertUserType,
} = require("./queries/01_insertion/createUser");

const {
  insertIsAvailable,
  insertTeachingSkills,
  insertLearningSkills,
} = require("./queries/01_insertion/userData");

const {
  fetchUserByID,
} = require("./queries/login/userData");

const {
  updateUserName,
} = require("./queries/02_update/updateUserName");

const {
  deleteSkill,
} = require("./queries/03_delete/deleteSkill");

const {
  getCertificates,
} = require("./queries/04_selection/getCertificates");

const {
  getPairingInfo,
} = require("./queries/05_projection/getPairingInfo");

const {
  getUsers,
} = require("./queries/06_join/getUsers");

const {
  groupBySkill,
} = require("./queries/07_aggregation_with_group_by/groupBySkill");

const {
  getSkillsWithHigherAverageRating,
} = require("./queries/08_aggregation_with_having/getSkillsWithHigherAverageRating");

const {
  getCategoryWithMostUniqueSkills,
} = require("./queries/09_nested_aggregation_with_group_by/getCategoryWithMostUniqueSkills");

const {
  getTeacherTeachingAll,
} = require("./queries/10_division/getTeacherTeachingAll");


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
  getPairingInfo,
  fetchUserByID
};
