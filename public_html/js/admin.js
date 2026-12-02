const thresholdInput = document.getElementById("threshold");
const saveButton = document.getElementById("saveThreshold");
const statusMessage = document.getElementById("statusMessage");

// Display status messages
function showMessage(message, isError = false) {
    statusMessage.textContent = message;
    statusMessage.style.color = isError ? "red" : "green";
}

// Load the current threshold
async function loadThreshold() {
    try {
        showMessage("Loading current threshold...");

        const response = await fetch("/api/admin-threshold.php", {
            credentials: "same-origin",
            cache: "no-store"
        });

        const data = await response.json();

        if (response.status === 401 || response.status === 403) {
            showMessage("You do not have permission to access this setting.", true);
            return;
        }

        if (!response.ok || !data.success) {
            throw new Error(data.error || "Unable to load threshold.");
        }

        thresholdInput.value = data.min_shared_movies;
        showMessage("Current threshold loaded successfully.");

    } catch (error) {
        console.error("Load error:", error);
        showMessage(error.message || "Unable to connect to the server.", true);
    }
}

// Save the new threshold
saveButton.addEventListener("click", async function () {
    const value = Number(thresholdInput.value);

    if (!Number.isInteger(value) || value < 1 || value > 50) {
        showMessage("Enter a whole number between 1 and 50.", true);
        return;
    }

    saveButton.disabled = true;
    showMessage("Saving changes...");

    try {
        const response = await fetch("/api/admin-threshold-save.php", {
            method: "POST",
            credentials: "same-origin",
            headers: {
                "Content-Type": "application/json"
            },
            body: JSON.stringify({
                min_shared_movies: value
            })
        });

        const data = await response.json();

        if (response.status === 401 || response.status === 403) {
            showMessage("You do not have permission to change this setting.", true);
            return;
        }

        if (!response.ok || !data.success) {
            throw new Error(data.error || "Unable to save changes.");
        }

        thresholdInput.value = data.min_shared_movies;
        showMessage("Changes saved successfully!");

    } catch (error) {
        console.error("Save error:", error);
        showMessage(error.message || "Unable to connect to the server.", true);

    } finally {
        saveButton.disabled = false;
    }
});

// Load threshold when the page opens
loadThreshold();