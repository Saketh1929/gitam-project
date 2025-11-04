// --- Event Listeners ---
document.addEventListener('DOMContentLoaded', function() {
    // Auto-hide flash messages after 5 seconds
    const flashMessages = document.querySelectorAll('.flash-message');
    setTimeout(() => {
        flashMessages.forEach(msg => msg.style.display = 'none');
    }, 5000);

    // Initialize CAPTCHA on login page
    if (document.getElementById('captchaDisplay')) {
        refreshCaptcha();
    }
});

// --- Functions ---
function refreshCaptcha() {
    const newCaptcha = Math.floor(10000 + Math.random() * 90000).toString();
    const captchaDisplay = document.getElementById('captchaDisplay');
    const captchaAnswer = document.getElementById('captchaAnswer');
    
    if (captchaDisplay && captchaAnswer) {
        captchaDisplay.textContent = newCaptcha;
        captchaAnswer.value = newCaptcha;
    }
}

function downloadTimetable() {
    const table = document.getElementById('timetableTable');
    if (!table) return;

    let content = "My GITAM Timetable\n\n";
    const rows = table.querySelectorAll('tr');

    rows.forEach(row => {
        const headers = row.querySelectorAll('th');
        headers.forEach(header => {
            content += header.innerText + '\t';
        });

        const cells = row.querySelectorAll('td');
        cells.forEach(cell => {
            // Replace inner HTML elements with a clean text representation
            const classSlot = cell.querySelector('.class-slot');
            if (classSlot) {
                const code = classSlot.querySelector('.class-code')?.innerText || '';
                const faculty = classSlot.querySelector('.class-faculty')?.innerText || '';
                const room = classSlot.querySelector('.class-room')?.innerText || '';
                content += `${code} (${faculty}, ${room})\t`;
            } else {
                 content += cell.innerText + '\t';
            }
        });
        content += '\n';
    });

    const blob = new Blob([content], { type: 'text/plain;charset=utf-8,' });
    const link = document.createElement('a');
    link.href = URL.createObjectURL(blob);
    link.download = 'timetable.txt';
    link.click();
}