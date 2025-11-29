# API Documentation

note: these docs are outdated and may not reflect how the APIs are actually called.

## POST /create-user

usage:

```
POST /create-user
{
  "id": 1001,
  "name": "Jane Doe",
  "phone": "555-0123",
  "language": "English",
  "booleanIsTeacher": true,
  "booleanIsLearner": false
}
```

response:

successful creation:

```
{
  "success": true
}
```

unsuccessful creation:

```
{
  "success": false,
  "msg": <error message>
}
```

## POST /user-data

usage:

```
POST /user-data

{
  "id": 1001,
  "availableDays": "0123456",
  "availableTimeSlots": "0123456789",
  "timeZone": "PST",
  "teachingSkills": {
    "Chess": 2,
    "Juggling": 1,
    "Violin": 2
  },
  "learningSkills": {
    "Cooking": 1,
    "Running": 1
  }
}
```

response:

successful creation:

```
{
  "success": true
}
```

unsuccessful creation:

```
{
  "success": false,
  "msg": <error message>
}
```

## PUT /update-user-name

usage:

```
PUT /update-user-name

{
  "oldName": "Jane Doe",
  "newName": "Jane Smith"
}
```

response:

```
{
  "success": <true | false>
}
```

## DELETE /delete-skill

usage:

```
DELETE /delete-skill

{
  "id": 1001,
  "skillName": "Physics"
}
```

response:

No response. Always returns status code `204`.

## GET /certificates

usage:

```
GET /certificates?userID=3
```

response:

```
{
  "data": [
    {
      "CERTIFICATEID": 3,
      "TITLE": "certificate 3",
      "ISSUEDDATE": "2025-06-01T08:00:00.000Z"
    }
  ]
}
```

## GET /view-pairing-info

usage:

```
GET /view-pairing-info?userID=1001&meetingID=0&meetingTime=1&locationName=0&partnerName=1&partnerContact=1
```

response:

```
{
  "data": [
    {
      "MEETINGID": null,
      "MEETINGTIME": "2025-06-01T08:00:00.000Z",
      "LOCATIONNAME": null,
      "PARTNERNAME": "Rob",
      "PARTNERCONTACT": 6042222222
    },
    {
      "MEETINGID": null,
      "MEETINGTIME": "2025-06-01T08:00:00.000Z",
      "LOCATIONNAME": null,
      "PARTNERNAME": "Stacy",
      "PARTNERCONTACT": 6045555555
    }
  ]
}
```

note: any column that isn't `1` is not returned in the response.

## GET /selected-users

usage:

```
GET /selected-users?availableDay=Tue&skillName=Singing&booleanIsTeacher=false
```

response:

```
{
  "data": [
    {
      "NAME": "Jass",
      "AVAILABLEDAY": "Tue",
      "SKILLNAME": "Singing"
    }
  ]
}
```

note: `booleanIsTeacher` must be set to `true` for the query to look for teachers.

## GET /get-users-by-skills

usage:

```
GET /get-users-by-skills
```

response:

```
{
  "data": [
    {
      "SKILLNAME": "Tennis",
      "SKILLCOUNT": 2
    },
    {
      "SKILLNAME": "asdfj",
      "SKILLCOUNT": 1
    },
    ... ,
    {
      "SKILLNAME": "Test",
      "SKILLCOUNT": 1
    }
  ]
}

```

## GET /get-skills-with-higher-average-rating

usage:

```
GET /get-skills-with-higher-average-rating?rating=3
```

response:

```
{
  "data": [
    {
      "SKILLNAME": "piano",
      "AVERAGETEACHINGPROFICIENCY": 4
    },
    {
      "SKILLNAME": "violin",
      "AVERAGETEACHINGPROFICIENCY": 5
    },
    {
      "SKILLNAME": "racket",
      "AVERAGETEACHINGPROFICIENCY": 4
    }
  ]
}
```

## GET /get-category-with-most-unique-skills

usage:

```
GET /get-category-with-most-unique-skills
```

response:

```
{
  "data": [
    {
      "CATEGORY": "math",
      "CATEGORYCOUNT": 2
    }
  ]
}
```

GET /teachers-who-teach-all

usage:

```
GET /teachers-who-teach-all
```

response:

```
TODO
```
