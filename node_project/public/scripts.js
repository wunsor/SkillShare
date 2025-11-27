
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
// once we get id we need it for other queries
let id;
let namee;
// Dictionaries
let teachingSkills = {};
let learningSkills = {};
// let teachingSkills = {
//     "Chess": 2,
//     "Juggling": 1,
//     "Violin": 2
// };

// let learningSkills = {
//     "Cooking": 1,
//     "Running": 1
// };
let isTeacher;
let isLearner;

// Inserts new records into the demotable.
async function createUser(event) {
    event.preventDefault();
    const messageElement = document.getElementById("createUserMessage");
    messageElement.textContent = "";
    id = document.getElementById('id').value;
    namee = document.getElementById('name').value;
    const phoneNumber = document.getElementById('phone').value;
    isTeacher = document.getElementById('booleanIsTeacher').checked;
    isLearner = document.getElementById('booleanIsLearner').checked;

    const language = document.getElementById('language').value;
    const payload = {
            id: parseInt(id, 10),
            name: namee,
            phone: parseInt(phoneNumber, 10),
            language: language,
            booleanIsTeacher: isTeacher,
            booleanIsLearner: isLearner,
    }

    console.log("JSON payload:", JSON.stringify(payload, null, 2));

    const response = await fetch('/create-user', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify(payload)
    });

    const responseData = await response.json();

    if (responseData.success) {
        messageElement.textContent = "User Created! Let's Learn a bit more about you!";
        messageElement.style.color = "green";
        document.getElementById("signupSection").classList.add("hidden");
        const stage2 = document.getElementById("signupStage2");
        stage2.classList.remove("hidden");
        // Conditional rendering based on stage 1 checkboxes
        const teachContainer = document.getElementById('teachSkillsContainer');
        const learnContainer = document.getElementById('learnSkillsContainer');

        if (teachContainer) {
            if (isTeacher) teachContainer.classList.remove('hidden');
            else teachContainer.classList.add('hidden');
        }

        if (learnContainer) {
            if (isLearner) learnContainer.classList.remove('hidden');
            else learnContainer.classList.add('hidden');
        }
    } else {
        const errorMsg = responseData.msg;
        messageElement.textContent = `Error: ${errorMsg}`;
        messageElement.style.color = "red";
    }
}

// Adding time slots stuff and skills to teach and learn
    async function addUserData(event) {
        event.preventDefault();
        const messageElement = document.getElementById("addUserDataMessage");
        messageElement.textContent = "";

        // Concatenate selected days
        const dayCheckboxes = document.querySelectorAll('#daysSelect ~ .dropdown-menu input[type="checkbox"]');
        let selectedDays = '';
        dayCheckboxes.forEach(cb => { if(cb.checked) selectedDays += cb.value; });

        // Concatenate selected time slots
        const timeCheckboxes = document.querySelectorAll('#timeSelect ~ .dropdown-menu input[type="checkbox"]');
        let selectedTimes = '';
        timeCheckboxes.forEach(cb => { if(cb.checked) selectedTimes += cb.value; });

        const timeZone = document.getElementById('timeZone').value;

        const payload = {
            id: parseInt(id, 10),
            availableDays: selectedDays,
            availableTimeSlots: selectedTimes,
            timeZone: timeZone,
            teachingSkills: teachingSkills,
            learningSkills: learningSkills
        };

        console.log("JSON payload:", JSON.stringify(payload, null, 2));
        try {
            const response = await fetch('/user-data', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(payload)
            });
            const responseData = await response.json();

            if (responseData.success) {
                messageElement.textContent = "User Data Added! You're all set!";
                messageElement.style.color = "green";
                // remove focus to avoid browser auto-scrolling
                document.activeElement.blur();
                document.getElementById('header').classList.remove('hidden'); // unhide dashboard
                document.querySelector('.hero').classList.add('hidden');      // hide hero
                document.getElementById('mainSection').classList.add('hidden'); // hide signup section
                document.getElementById('header').scrollIntoView({ behavior: "smooth", block: "start" });
                const welcomeElem = document.getElementById("dashboardWelcome");
                if (welcomeElem) {
                    welcomeElem.textContent = `Welcome to SkillSwap, ${namee}!`;
                }
                setTimeout(() => renderSkills(), 0);
            } else {
                const errorMsg = responseData.internal || responseData.msg || "Unknown error";
                messageElement.textContent = `Error: ${errorMsg}`;
                messageElement.style.color = "red";
            }
        } catch (err) {
            messageElement.textContent = `Error: ${err.message}`;
            messageElement.style.color = "red";
        }
    }


// Updates names in the demotable.
async function updateName(event) {
    event.preventDefault();
    const oldNameValue = document.getElementById('updateOldName').value;
    const newNameValue = document.getElementById('updateNewName').value;

    let payload = {
            oldName: oldNameValue,
            newName: newNameValue
    };
    console.log("JSON payload:", JSON.stringify(payload, null, 2));

    const response = await fetch('/update-user-name', {
        method: 'PUT',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify(payload)
    });
    const responseData = await response.json();
    const messageElement = document.getElementById('updateNameResultMsg');

    if (responseData.success) {
        namee = newNameValue;
        messageElement.textContent = "Name updated successfully!";
        const welcomeElem = document.getElementById("dashboardWelcome");
        if (welcomeElem) {
            welcomeElem.textContent = `Welcome to SkillSwap, ${namee}!`;
        }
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


// Delete skill API call
async function deleteSkill(skillName) {
    const payload = {
        id: parseInt(id, 10),
        skillName: skillName
    };

    console.log("JSON payload:", JSON.stringify(payload, null, 2));
    try {
        const response = await fetch("/delete-skill", {
            method: "DELETE",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(payload)
        });

        if (!response.ok) {
            const text = await response.text();
            throw new Error(`Server responded with status ${response.status}: ${text}`);
        }

        // Assuming server doesn't send JSON for 204, just check success
        delete teachingSkills[skillName];
        delete learningSkills[skillName];
        renderSkills();
        alert(`Deleted skill: ${skillName}`);

    } catch (err) {
        alert(`Delete failed: ${err.message}`);
    }
}

async function getCerts() {
    const table = document.getElementById('certificatesTable');
    const tbody = table.querySelector('tbody');

    // Clear any existing rows
    tbody.innerHTML = '';
    console.log("Fetching certs for userid: ", id);

    try {
        // Fetch certificates for current user ID
        const response = await fetch(`/certificates?userID=${id}`, { method: 'GET' });
        const responseData = await response.json();

        if (responseData.data && responseData.data.length > 0) {
            responseData.data.forEach(cert => {
                const tr = document.createElement('tr');
                
                const tdID = document.createElement('td');
                tdID.textContent = cert[0]; // CertificateID
                const tdTitle = document.createElement('td');
                tdTitle.textContent = cert[1]; // Title
                const tdDate = document.createElement('td');
                tdDate.textContent = new Date(cert[2]).toLocaleDateString(); // IssuedDate

                tr.appendChild(tdID);
                tr.appendChild(tdTitle);
                tr.appendChild(tdDate);

                tbody.appendChild(tr);
            });
            table.classList.remove('hidden'); // show table
        } else {
            const tr = document.createElement('tr');
            const td = document.createElement('td');
            td.setAttribute('colspan', 3);
            td.textContent = 'No certificates found.';
            td.style.textAlign = 'center';
            tr.appendChild(td);
            tbody.appendChild(tr);
            table.classList.remove('hidden'); // show table anyway
        }
    } catch (err) {
        console.error('Error fetching certificates:', err);
        alert('Failed to fetch certificates.');
    }
}


// Finds a person who teaches a skill
async function findPerson() {
    const table = document.getElementById('findUsersTable');
    const tbody = table.querySelector('tbody');

    // Clear any existing rows
    tbody.innerHTML = '';
    console.log("Fetching specific users: ");

    try {
        // Fetch skills taught
        const availableDay = document.getElementById('availablePersonDays').value;
        const skillName = document.getElementById('skillNamePerson').value;
        const isTeacher = document.getElementById('booleanIsTeacherPerson').value;

        if (isTeacher) {
            isTeacher = "Teacher"
        } else {
            isTeacher = "Learner"
        }

        const response = await fetch(`/selected-users?availableDay=${availableDay}&skillName=${skillName}&userType=${isTeacher}`, { method: 'GET' });
        const responseData = await response.json();

        if (responseData.data && responseData.data.length > 0) {
            responseData.data.forEach(cert => {
                const tr = document.createElement('tr');
                
                const tdName = document.createElement('td');
                tdName.textContent = cert[0]; // Teacher Name

                tr.appendChild(tdName);

                tbody.appendChild(tr);
            });
            table.classList.remove('hidden'); // show table
        } else {
            const tr = document.createElement('tr');
            const td = document.createElement('td');
            td.setAttribute('colspan', 3);
            td.textContent = 'No teachers found.';
            td.style.textAlign = 'center';
            tr.appendChild(td);
            tbody.appendChild(tr);
            table.classList.remove('hidden'); // show table anyway
        }
    } catch (err) {
        console.error('Error fetching teacheres:', err);
        alert('Failed to fetch teachers.');
    }
}

//Finds skills taught
async function findSkills() {
    const table = document.getElementById('findSkillsTaughtTable');
    const tbody = table.querySelector('tbody');

    // Clear any existing rows
    tbody.innerHTML = '';
    console.log("Fetching skills count table: ");

    try {
        // Fetch skills taught
        const response = await fetch(`/get-users-by-skills`, { method: 'GET' });
        const responseData = await response.json();

        if (responseData.data && responseData.data.length > 0) {
            responseData.data.forEach(cert => {
                const tr = document.createElement('tr');
                
                const tdName = document.createElement('td');
                tdName.textContent = cert[0]; // Skill Name
                const tdNumber = document.createElement('td');
                tdNumber.textContent = cert[1]; // Number of People Teaching

                tr.appendChild(tdName);
                tr.appendChild(tdNumber);

                tbody.appendChild(tr);
            });
            table.classList.remove('hidden'); // show table
        } else {
            const tr = document.createElement('tr');
            const td = document.createElement('td');
            td.setAttribute('colspan', 3);
            td.textContent = 'No skill counts found.';
            td.style.textAlign = 'center';
            tr.appendChild(td);
            tbody.appendChild(tr);
            table.classList.remove('hidden'); // show table anyway
        }
    } catch (err) {
        console.error('Error fetching skill counts:', err);
        alert('Failed to fetch skill counts.');
    }
}

//Finds skills with higher rating
// TODO: figure out bug

async function findHigherSkills() {
    const table = document.getElementById('findRatingsTable');
    const tbody = table.querySelector('tbody');

    // Clear any existing rows
    tbody.innerHTML = '';
    console.log("Fetching ratings table: ");

    try {
        // Fetch average ratings
        const rating = document.getElementById("findRating").value;
        const response = await fetch(`/get-skills-with-higher-average-rating?rating=${rating}`, { method: 'GET' });
        const responseData = await response.json();

        if (responseData.data && responseData.data.length > 0) {
            responseData.data.forEach(cert => {
                const tr = document.createElement('tr');
                
                const tdName = document.createElement('td');
                tdName.textContent = cert[0]; // Skill Name
                const tdProficiency = document.createElement('td');
                tdProficiency.textContent = cert[1]; // Average Proficiency

                tr.appendChild(tdName);
                tr.appendChild(tdProficiency);

                tbody.appendChild(tr);
            });
            table.classList.remove('hidden'); // show table
        } else {
            const tr = document.createElement('tr');
            const td = document.createElement('td');
            td.setAttribute('colspan', 3);
            td.textContent = 'No skill counts found.';
            td.style.textAlign = 'center';
            tr.appendChild(td);
            tbody.appendChild(tr);
            table.classList.remove('hidden'); // show table anyway
        }
    } catch (err) {
        console.error('Error fetching average ratings:', err);
        alert('Failed to fetch average ratings.');
    }
}

//Gets most unique category
// TODO: fix bug why it not display?

async function getUniqueCategories() {
    const table = document.getElementById('uniqueCategoryTable');
    const tbody = table.querySelector('tbody');

    // Clear any existing rows
    tbody.innerHTML = '';
    console.log("Fetching unique categories table: ");

    try {
        // Fetch categories
        const response = await fetch(`/get-category-with-most-unique-skills`, { method: 'GET' });
        const responseData = await response.json();

        if (responseData.data && responseData.data.length > 0) {
            responseData.data.forEach(cert => {
                const tr = document.createElement('tr');
                
                const tdName = document.createElement('td');
                tdName.textContent = cert[0]; // Category Name

                tr.appendChild(tdName);

                tbody.appendChild(tr);
            });
            table.classList.remove('hidden'); // show table
        } else {
            const tr = document.createElement('tr');
            const td = document.createElement('td');
            td.setAttribute('colspan', 3);
            td.textContent = 'No category found.';
            td.style.textAlign = 'center';
            tr.appendChild(td);
            tbody.appendChild(tr);
            table.classList.remove('hidden'); // show table anyway
        }
    } catch (err) {
        console.error('Error fetching unique category:', err);
        alert('Failed to fetch unique category.');
    }
}

//Gets teachers who teach all skills
// TODO

async function getTeachersTeachingAll() {
    const table = document.getElementById('getTeachersTable');
    const tbody = table.querySelector('tbody');

    // Clear any existing rows
    tbody.innerHTML = '';
    console.log("Fetching teachers teaching all table: ");

    try {
        // Fetch categories
        const response = await fetch(`/teachers-who-teach-all`, { method: 'GET' });
        const responseData = await response.json();

        if (responseData.data && responseData.data.length > 0) {
            responseData.data.forEach(cert => {
                const tr = document.createElement('tr');
                
                const tdName = document.createElement('td');
                tdName.textContent = cert[0]; // teacher's names

                tr.appendChild(tdName);

                tbody.appendChild(tr);
            });
            table.classList.remove('hidden'); // show table
        } else {
            const tr = document.createElement('tr');
            const td = document.createElement('td');
            td.setAttribute('colspan', 3);
            td.textContent = 'No teachers found.';
            td.style.textAlign = 'center';
            tr.appendChild(td);
            tbody.appendChild(tr);
            table.classList.remove('hidden'); // show table anyway
        }
    } catch (err) {
        console.error('Error fetching teachers teaching all:', err);
        alert('Failed to fetch teachers teaching all.');
    }
}

// Render skills based on learner/teacher mode
function renderSkills() {
    const listElem = document.getElementById("displaySkillsList");
    const msgElem = document.getElementById("noSkillsMsg");

    listElem.innerHTML = "";

    // Determine which set to show
    const inTeacherMode = document.getElementById("modeSwitch").checked;
    let dict = inTeacherMode ? teachingSkills : learningSkills;

    if (!dict || Object.keys(dict).length === 0) {
        msgElem.textContent = inTeacherMode
            ? "You are not teaching any skills."
            : "You are not learning any skills.";
        return;
    }

    msgElem.textContent = "";

    // Create UI tags for each skill
    Object.keys(dict).forEach(skill => {
        const li = document.createElement("li");
        li.className = "skill-tag";
        li.textContent = `${skill} (Lvl ${dict[skill]}) `;

        // Delete button
        const btn = document.createElement("button");
        btn.textContent = "–";
        btn.onclick = () => deleteSkill(skill);

        li.appendChild(btn);
        listElem.appendChild(li);
    });
}


// This is needed coz when its hidden and you try to load then it always gives null afterwards
// so put all event listener creation stuff here pls

document.addEventListener('DOMContentLoaded', () => {
    // Mode switch – when user toggles, refresh skill list
document.getElementById("modeSwitch").addEventListener("change", renderSkills);

document.getElementById('login-user').addEventListener('submit', async (e) => {
    e.preventDefault();
    const messageElem = document.getElementById("createUserMessage");
    messageElem.textContent = "";

    const loginId = parseInt(document.getElementById('loginId').value, 10);
    if (!loginId) return;

    try {
        const response = await fetch(`/login-user?userID=${loginId}`, { method: 'GET' });
        const data = await response.json();

        if (data.success) {
            id = data.data.id;
            namee = data.data.name;
            teachingSkills = data.data.teachingSkills || {};
            learningSkills = data.data.learningSkills || {};
            isTeacher = Object.keys(teachingSkills).length > 0;
            isLearner = Object.keys(learningSkills).length > 0;

            // Show dashboard
            document.activeElement.blur();
            document.getElementById('header').classList.remove('hidden');
            document.querySelector('.hero').classList.add('hidden');
            document.getElementById('mainSection').classList.add('hidden');
            document.getElementById('header').scrollIntoView({ behavior: "smooth", block: "start" });
            document.getElementById("dashboardWelcome").textContent = `Welcome to SkillSwap, ${namee}!`;

            setMode(isTeacher); // set initial dashboard colors
            renderSkills();
        } else {
            messageElem.textContent = data.msg || "Login failed!";
            messageElem.style.color = "red";
        }
    } catch (err) {
        console.error('Login error:', err);
        messageElem.textContent = `Login failed: ${err.message}`;
        messageElem.style.color = "red";
    }
});

    // ----------------------------
    // Listening
    // ----------------------------
    checkDbConnection();

    const resetBtn = document.getElementById("resetDemotable");
    if (resetBtn) resetBtn.addEventListener("click", resetDemotable);

    const createUserForm = document.getElementById("create-user");
    if (createUserForm) createUserForm.addEventListener("submit", createUser);

    const finishBtn = document.getElementById("finishSignupBtn");
    if (finishBtn) finishBtn.addEventListener("click", addUserData);

    const deleteSkillForm = document.getElementById("deleteSkill");
    if (deleteSkillForm) deleteSkillForm.addEventListener("submit", deleteSkill);

    const findPersonForm = document.getElementById("findPerson");
    if (findPersonForm) findPersonForm.addEventListener("submit", findPerson);

    const countBtn = document.getElementById("countDemotable");
    if (countBtn) countBtn.addEventListener("click", countDemotable);

    const certButton = document.getElementById('certificatesBtn');
    if (certButton) certButton.addEventListener("click", getCerts);

    const findPersonButton = document.getElementById('findUserBtn');
    if (findPersonButton) findPersonButton.addEventListener("click", findPerson);

    const findSkillsTaughtButton = document.getElementById('findSkillsTaughtBtn');
    if (findSkillsTaughtButton) findSkillsTaughtButton.addEventListener("click", findSkills);

    const findHigherSkillsButton = document.getElementById('ratingsUserBtn');
    if (findHigherSkillsButton) findHigherSkillsButton.addEventListener("click", findHigherSkills);

    const findUniqueCategoriesButton = document.getElementById('uniqueCategoryBtn');
    if (findUniqueCategoriesButton) findUniqueCategoriesButton.addEventListener("click", getUniqueCategories);

    const getTeachersTeachingAllButton = document.getElementById('getTeachersBtn');
    if (getTeachersTeachingAllButton) getTeachersTeachingAllButton.addEventListener("click", getTeachersTeachingAll);

    const dashboard = document.getElementById('dashboard');
    const hero = document.querySelector('.hero');
    const modeSwitch = document.getElementById('modeSwitch');
    const modeLabel = document.getElementById('modeLabel');
    const dashboardMessage = document.getElementById('dashboardMessage');

    // ----------------------------
    // Signup/Login toggle
    // ----------------------------
    const showSignupBtn = document.getElementById("showSignupBtn");
    const showLoginBtn = document.getElementById("showLoginBtn");
    const signupForm = document.getElementById("create-user");
    const loginSection = document.getElementById("loginSection");
    const mainSection = document.getElementById("mainSection");
    const updateButton = document.getElementById('updateBtn');
    if (updateButton) updateButton.addEventListener("click", updateName);

function setMode(isTeacher) {
    const header = document.getElementById('header');
    const modeLabel = document.getElementById('modeLabel'); // make sure this exists
    
    const certButton = document.getElementById('certificatesBtn');
    const dashboardMessage = document.getElementById('dashboardMessage');

    const table = document.getElementById('certificatesTable');
    if (table) {
        if (isTeacher) {
            table.style.backgroundColor = '#ffe6f0'; // light pink
            table.style.color = '#6f1831';
        } else {
            table.style.backgroundColor = '#e6f7ff'; // light blue
            table.style.color = '#04506c';
        }
    }


    if (isTeacher) {
        const teacherColor = '#d45ca2';
        // Header gradient
        header.style.background = 'linear-gradient(135deg, #d45ca2ff 0%, #6f1831ff 100%)';
        
        // Mode label text
        if (modeLabel) modeLabel.textContent = 'Teacher Mode';

        // Dashboard message under toggle
        dashboardMessage.textContent = "You're in Teacher Mode. Toggle to Learner Mode to switch.";
        dashboardMessage.style.color = 'white';
        dashboardMessage.style.display = 'block'; // force visibility

        // Update button color + hover class
        updateButton.style.color = '#d45ca2';
        updateButton.classList.remove('learner-mode-btn');
        updateButton.classList.add('teacher-mode-btn');

        // Cert button
        certButton.style.color = teacherColor;
        certButton.classList.remove('learner-mode-btn');
        certButton.classList.add('teacher-mode-btn');

        // Placeholder colors for inputs
        document.querySelectorAll('#teachSkillInput, #learnSkillInput, #updateOldName, #updateNewName, #getCertificatesUserID, #deleteSkillUserID, #deleteSkillName')
        .forEach(el => el.style.setProperty('--placeholder-color', '#d45ca2'));

    } else {
        const learnerColor = '#45aac6';
        // Header gradient
        header.style.background = 'linear-gradient(135deg, #45aac6ff 0%, #6a11cb 100%)';
        
        // Mode label text
        if (modeLabel) modeLabel.textContent = 'Learner Mode';

        // Dashboard message under toggle
        dashboardMessage.textContent = "You're in Learner Mode. Toggle to Teacher Mode to switch.";
        dashboardMessage.style.color = 'white';
        dashboardMessage.style.display = 'block'; // force visibility

        // Update button color + hover class
        updateButton.style.color = '#45aac6';
        updateButton.classList.remove('teacher-mode-btn');
        updateButton.classList.add('learner-mode-btn');

        // Cert button
        certButton.style.color = learnerColor;
        certButton.classList.remove('teacher-mode-btn');
        certButton.classList.add('learner-mode-btn');

        // Placeholder colors for inputs
        document.querySelectorAll('#teachSkillInput, #learnSkillInput, #updateOldName, #updateNewName, #getCertificatesUserID, #deleteSkillUserID, #deleteSkillName')
            .forEach(el => el.style.setProperty('--placeholder-color', '#45aac6'));
    }
}
    setMode(false);
    renderSkills(); 

    // Event Listener
    modeSwitch.addEventListener('change', () => {
        setMode(modeSwitch.checked);
    });

    if (showSignupBtn && signupForm && loginSection && mainSection) {
        showSignupBtn.addEventListener("click", () => {
            mainSection.classList.remove("hidden");
            signupForm.parentElement.classList.remove("hidden");
            loginSection.classList.add("hidden");
            mainSection.scrollIntoView({ behavior: "smooth" });
            signupForm.scrollIntoView({ behavior: "smooth" });
        });
    }

    if (showLoginBtn && signupForm && loginSection && mainSection) {
        showLoginBtn.addEventListener("click", () => {
            mainSection.classList.remove("hidden");
            loginSection.classList.remove("hidden");
            signupForm.parentElement.classList.add("hidden");
            mainSection.scrollIntoView({ behavior: "smooth" });
            loginSection.scrollIntoView({ behavior: "smooth" });
        });
    }

    // ----------------------------
    // Dropdowns
    // ----------------------------
    const dropdowns = document.querySelectorAll('.dropdown');
    if (dropdowns.length > 0) {
        document.addEventListener('click', function(e) {
            dropdowns.forEach(drop => {
                if (drop.querySelector('.dropdown-select')?.contains(e.target)) {
                    drop.classList.toggle('open');
                } else if (!drop.querySelector('.dropdown-menu')?.contains(e.target)) {
                    drop.classList.remove('open');
                }
            });
        });
    }
    // Expose delete functions
    window.removeTeachingSkill = function(skill) {
        delete teachingSkills[skill];
        updateSkillLists();
    };
    window.removeLearningSkill = function(skill) {
        delete learningSkills[skill];
        updateSkillLists();
    };

    // Enter key listeners
    document.getElementById("teachSkillInput").addEventListener("keydown", (e) => {
        if (e.key === "Enter") {
            e.preventDefault();
            const skill = e.target.value.trim();
            const prof = document.getElementById("teachProficiency").value;
            if (!skill) return;
            teachingSkills[skill] = Number(prof);
            updateSkillLists();
            e.target.value = "";
        }
    });

    document.getElementById("learnSkillInput").addEventListener("keydown", (e) => {
        if (e.key === "Enter") {
            e.preventDefault();
            const skill = e.target.value.trim();
            const prof = document.getElementById("learnProficiency").value;
            if (!skill) return;
            learningSkills[skill] = Number(prof);
            updateSkillLists();
            e.target.value = "";
        }
    });

    // Update lists
    function updateSkillLists() {
        const teachList = document.getElementById("teachSkillsList");
        const learnList = document.getElementById("learnSkillsList");

        teachList.innerHTML = "";
        Object.entries(teachingSkills).forEach(([skill, prof]) => {
            teachList.innerHTML += `
                <li>${skill} — ${prof}
                    <span class="skill-remove" onclick="removeTeachingSkill('${skill}')">×</span>
                </li>
            `;
        });

        learnList.innerHTML = "";
        Object.entries(learningSkills).forEach(([skill, prof]) => {
            learnList.innerHTML += `
                <li>${skill} — ${prof}
                    <span class="skill-remove" onclick="removeLearningSkill('${skill}')">×</span>
                </li>
            `;
        });
    }
});

