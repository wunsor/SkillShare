/*
 * These functions below are for various webpage functionalities. 
 * Each function serves to process data on the frontend:
 *      - Before sending requests to the backend.
 *      - After receiving responses from the backend.
 * 
 * To tailor them to your specific needs,
 * adjust or expand these functions to match both your 
 *   backend endpoints 
 * and 
 *   HTML structure.
 * 
 */


// This function checks the database connection and updates its status on the frontend.
async function checkDbConnection() {
    const statusElem = document.getElementById('dbStatus');
    const loadingGifElem = document.getElementById('loadingGif');

    const response = await fetch('/check-db-connection', {
        method: "GET"
    });

    // Hide the loading GIF once the response is received.
    loadingGifElem.style.display = 'none';
    // Display the statusElem's text in the placeholder.
    statusElem.style.display = 'inline';

    response.text()
    .then((text) => {
        statusElem.textContent = text;
    })
    .catch((error) => {
        statusElem.textContent = 'connection timed out';  // Adjust error handling if required.
    });
}

// Fetches data from the demotable and displays it.
async function fetchAndDisplayUsers() {
    const tableElement = document.getElementById('demotable');
    const tableBody = tableElement.querySelector('tbody');

    const response = await fetch('/demotable', {
        method: 'GET'
    });

    const responseData = await response.json();
    const demotableContent = responseData.data;

    // Always clear old, already fetched data before new fetching process.
    if (tableBody) {
        tableBody.innerHTML = '';
    }

    demotableContent.forEach(user => {
        const row = tableBody.insertRow();
        user.forEach((field, index) => {
            const cell = row.insertCell(index);
            cell.textContent = field;
        });
    });
}

// This function resets or initializes the demotable.
async function resetDemotable() {
    const response = await fetch("/initiate-demotable", {
        method: 'POST'
    });
    const responseData = await response.json();

    if (responseData.success) {
        const messageElement = document.getElementById('resetResultMsg');
        messageElement.textContent = "demotable initiated successfully!";
        fetchTableData();
    } else {
        alert("Error initiating table!");
    }
}

// Inserts new records into the demotable.
async function createUser(event) {
    event.preventDefault();

    const id = document.getElementById('id').value;
    const name = document.getElementById('name').value;
    const phoneNumber = document.getElementById('phone').value;
    const isTeacher = document.getElementById('booleanIsTeacher').value;
    const isLearner = document.getElementById('booleanIsLearner').value;
    // Concatenate selected days
    const dayCheckboxes = document.querySelectorAll('#daysSelect ~ .dropdown-menu input[type="checkbox"]');
    let selectedDays = '';
    dayCheckboxes.forEach((cb, idx) => {
        if(cb.checked) selectedDays += cb.value;
    });

    // Concatenate selected time slots
    const timeCheckboxes = document.querySelectorAll('#timeSelect ~ .dropdown-menu input[type="checkbox"]');
    let selectedTimes = '';
    timeCheckboxes.forEach((cb, idx) => {
        if(cb.checked) selectedTimes += cb.value;
    });
    const timeZone = document.getElementById('timeZone').value;

    const payload = {
            id: id,
            name: name,
            phone: phoneNumber,
            booleanIsTeacher: isTeacher,
            booleanIsLearner: isLearner,
            availableDays: selectedDays,
            availableTimeSlots: selectedTimes,
            timeZone: timeZone
    }

    console.log("JSON payload:", JSON.stringify(payload, null, 2));
    return

    const response = await fetch('/create-user', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify(payload)
    });

    const responseData = await response.json();
    const messageElement = document.getElementById('insertResultMsg');

    if (responseData.success) {
        messageElement.textContent = "Data inserted successfully!";
        fetchTableData();
    } else {
        messageElement.textContent = "Error inserting data!";
    }
}

// Updates names in the demotable.
async function updateName(event) {
    event.preventDefault();

    const oldNameValue = document.getElementById('updateOldName').value;
    const newNameValue = document.getElementById('updateNewName').value;

    const response = await fetch('/updateName', {
        method: 'PUT',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            oldName: oldNameValue,
            newName: newNameValue
        })
    });

    const responseData = await response.json();
    const messageElement = document.getElementById('updateNameResultMsg');

    if (responseData.success) {
        messageElement.textContent = "Name updated successfully!";
        fetchTableData();
    } else {
        messageElement.textContent = "Error updating name!";
    }
}

// Counts rows in the demotable.
// Modify the function accordingly if using different aggregate functions or procedures.
async function countDemotable() {
    const response = await fetch("/count-demotable", {
        method: 'GET'
    });

    const responseData = await response.json();
    const messageElement = document.getElementById('countResultMsg');

    if (responseData.success) {
        const tupleCount = responseData.count;
        messageElement.textContent = `The number of tuples in demotable: ${tupleCount}`;
    } else {
        alert("Error in count demotable!");
    }
}

// Deletes a skill for a user
async function deleteSkill() {
    const userID = document.getElementById('UserID').value;
    const skillToDelete = document.getElementById('skillToDelete').value;
    const response = await fetch("/delete-skill", {
        method: 'DELETE',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            userID: userID,
            skillName: skillToDelete
        })
    });

    const responseData = await response.json();
    const messageElement = document.getElementById('deleteResultMsg');

    if (responseData.success) {
        const tupleCount = responseData.count;
        messageElement.textContent = `Deleted`;
    } else {
        alert("Error in delete!");
    }
}

// Finds a person who teaches a skill
async function findPerson() {
    const availableDay = document.getElementById('availablePersonDays').value;
    const skillName = document.getElementById('skillNamePerson').value;
    const isTeacher = document.getElementById('booleanIsTeacherPerson').value;
    const response = await fetch("/selected-users", {
        method: 'GET',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            availableDay: availableDay,
            skillName: skillName,
            booleanIsTeacher: isTeacher
        })
    });

    const responseData = await response.json();
    const messageElement = document.getElementById('deleteResultMsg');

    if (responseData.success) {
        const tupleCount = responseData.count;
        messageElement.textContent = `Found`;
    } else {
        alert("Error in find!");
    }
}


// ---------------------------------------------------------------
// Initializes the webpage functionalities.
// Add or remove event listeners based on the desired functionalities.
window.onload = function() {
    checkDbConnection();
    fetchTableData();
    document.getElementById("resetDemotable").addEventListener("click", resetDemotable);
    document.getElementById("create-user").addEventListener("submit", createUser);
    document.getElementById("updateName").addEventListener("submit", updateName);
    document.getElementById("deleteSkill").addEventListener("submit", deleteSkill);
    document.getElementById("findPerson").addEventListener("submit", findPerson);
    document.getElementById("countDemotable").addEventListener("click", countDemotable);
};

// General function to refresh the displayed table data. 
// You can invoke this after any table-modifying operation to keep consistency.
function fetchTableData() {
    fetchAndDisplayUsers();
}


/**------------------------------------------------------------------------**/
/** UI SCRIPTS FOR GENERAL UI STUFF ---------------------------------------**/
/**------------------------------------------------------------------------**/

// OPEN/CLOSE dropdowns (but do NOT close when clicking checkboxes)
const dropdowns = document.querySelectorAll('.dropdown');

document.addEventListener('click', function(e) {
    dropdowns.forEach(drop => {
        // If clicking the dropdown select -> toggle menu
        if (drop.querySelector('.dropdown-select').contains(e.target)) {
            drop.classList.toggle('open');
        } 
        // If clicking inside the menu (checkbox/label) -> KEEP OPEN
        else if (drop.querySelector('.dropdown-menu').contains(e.target)) {
            // do nothing, keep it open
        }
        else {
            drop.classList.remove('open');
        }
    });
});