/* ==========================================================================
   PERSISTENT THEME SWITCHER (Light / Dark Mode)
   ========================================================================== */
const themeToggle = document.getElementById('theme-toggle');
const themeIcon = themeToggle.querySelector('i');

// Check for saved theme preference or system default
const savedTheme = localStorage.getItem('theme');
const systemDark = window.matchMedia('(prefers-color-scheme: dark)').matches;

if (savedTheme === 'dark' || (!savedTheme && systemDark)) {
    document.documentElement.setAttribute('data-theme', 'dark');
    themeIcon.className = 'fa-solid fa-sun';
} else {
    document.documentElement.setAttribute('data-theme', 'light');
    themeIcon.className = 'fa-solid fa-moon';
}

themeToggle.addEventListener('click', () => {
    const currentTheme = document.documentElement.getAttribute('data-theme');
    let newTheme = 'light';
    
    if (currentTheme === 'light') {
        newTheme = 'dark';
        themeIcon.className = 'fa-solid fa-sun';
        showToast('Dark Mode Activated', 'fa-solid fa-moon');
    } else {
        themeIcon.className = 'fa-solid fa-moon';
        showToast('Light Mode Activated', 'fa-solid fa-sun');
    }
    
    document.documentElement.setAttribute('data-theme', newTheme);
    localStorage.setItem('theme', newTheme);
});

/* ==========================================================================
   DYNAMIC 3D TILT EFFECT ON VISITING CARD
   ========================================================================== */
const card = document.getElementById('visiting-card');
const container = card.parentElement;

// Calculate tilt values based on cursor position
container.addEventListener('mousemove', (e) => {
    const rect = container.getBoundingClientRect();
    const x = e.clientX - rect.left; // x position within card
    const y = e.clientY - rect.top;  // y position within card
    
    const cardWidth = rect.width;
    const cardHeight = rect.height;
    
    // Convert to range -0.5 to 0.5
    const xPercent = (x / cardWidth) - 0.5;
    const yPercent = (y / cardHeight) - 0.5;
    
    // Degrees of rotation (max 15 degrees)
    const rotateX = (-yPercent * 18).toFixed(2);
    const rotateY = (xPercent * 18).toFixed(2);
    
    // Apply 3D rotation and dynamic glow position
    card.style.transform = `rotateX(${rotateX}deg) rotateY(${rotateY}deg)`;
    card.style.setProperty('--glow-x', `${(x / cardWidth) * 100}%`);
    card.style.setProperty('--glow-y', `${(y / cardHeight) * 100}%`);
});

// Smoothly reset tilt when cursor leaves card
container.addEventListener('mouseleave', () => {
    card.style.transform = 'rotateX(0deg) rotateY(0deg)';
    card.style.transition = 'transform 0.5s ease';
    card.style.setProperty('--glow-x', '50%');
    card.style.setProperty('--glow-y', '50%');
});

// Prepare card for active tilt transitions again on enter
container.addEventListener('mouseenter', () => {
    card.style.transition = 'none';
});

// Mobile/Touch Support: Subtle Gyroscope/Tilt emulation on Swipe/Touch
container.addEventListener('touchmove', (e) => {
    const rect = container.getBoundingClientRect();
    const touch = e.touches[0];
    const x = touch.clientX - rect.left;
    const y = touch.clientY - rect.top;
    
    if (x >= 0 && x <= rect.width && y >= 0 && y <= rect.height) {
        const xPercent = (x / rect.width) - 0.5;
        const yPercent = (y / rect.height) - 0.5;
        const rotateX = (-yPercent * 12).toFixed(2);
        const rotateY = (xPercent * 12).toFixed(2);
        
        card.style.transform = `rotateX(${rotateX}deg) rotateY(${rotateY}deg)`;
        card.style.setProperty('--glow-x', `${(x / rect.width) * 100}%`);
        card.style.setProperty('--glow-y', `${(y / rect.height) * 100}%`);
    }
}, { passive: true });

container.addEventListener('touchend', () => {
    card.style.transition = 'transform 0.6s ease';
    card.style.transform = 'rotateX(0deg) rotateY(0deg)';
});


/* ==========================================================================
   DYNAMIC vCARD (.vcf) GENERATOR (Save Contact)
   ========================================================================== */
const btnSave = document.getElementById('btn-save');

btnSave.addEventListener('click', () => {
    // Standard vCard structure v3.0
    const vcardData = [
        'BEGIN:VCARD',
        'VERSION:3.0',
        'FN:Dr. Gnyana Soujanya',
        'N:Soujanya;Gnyana;Dr.;Consultant Physician;BHMS, MD Homeopathy;',
        'ORG:Soujanya Homeopathy & Holistic Wellness',
        'TITLE:Consultant Physician (BHMS, MD Homeopathy)',
        'TEL;TYPE=CELL;TYPE=PREF;TYPE=VOICE:+917730821023',
        'EMAIL;TYPE=PREF;TYPE=INTERNET:gnyana.soujanya@gmail.com',
        'NOTE:Consultant Physician - BHMS, MD Homeopathy. Regd No: 2758/H/2024. Holistic Wellness & Online Consultancy.',
        'URL;TYPE=WORK:https://gnyana-soujanya-homeopathy.com',
        'END:VCARD'
    ].join('\r\n');

    // Create Blob and download trigger
    const blob = new Blob([vcardData], { type: 'text/vcard;charset=utf-8' });
    const url = URL.createObjectURL(blob);
    
    const link = document.createElement('a');
    link.href = url;
    link.download = 'Dr_Gnyana_Soujanya.vcf';
    document.body.appendChild(link);
    link.click();
    
    // Clean up
    document.body.removeChild(link);
    URL.revokeObjectURL(url);
    
    showToast('Contact Saved Successfully!', 'fa-solid fa-user-check');
});


/* ==========================================================================
   LIGHTWEIGHT OFFLINE-READY SVG QR CODE BUILDER
   ========================================================================== */
const qrDialog = document.getElementById('qr-dialog');
const btnShare = document.getElementById('btn-share');
const closeQrBtn = document.getElementById('close-qr-btn');
const qrCanvas = document.getElementById('qr-code-canvas');

// Standard dynamic link (falls back to placeholder if file path is local)
const getCardLink = () => {
    return window.location.href.startsWith('file:') 
        ? 'https://gnyana-soujanya-homeopathy.com/card'
        : window.location.href;
};

// SVG-based stylized QR Code representation (Highly refined vector rendering)
const generateStylizedQrCode = () => {
    // Generates a mock but beautiful premium stylized vector QR pattern with the medical/leaf emblem in the center
    const primaryColor = document.documentElement.getAttribute('data-theme') === 'dark' ? '#1b7d85' : '#0b3c43';
    const accentColor = '#4cae97';
    const goldColor = '#d1a153';
    
    const svgCode = `
    <svg viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg">
        <!-- Background Grid Rings -->
        <circle cx="50" cy="50" r="48" fill="none" stroke="${accentColor}18" stroke-width="0.5" stroke-dasharray="2 2" />
        <circle cx="50" cy="50" r="42" fill="none" stroke="${accentColor}10" stroke-width="0.5" />
        
        <!-- Standard QR Finder Patterns (Top-Left, Top-Right, Bottom-Left) -->
        <!-- Top Left -->
        <rect x="8" y="8" width="16" height="16" rx="3" fill="none" stroke="${primaryColor}" stroke-width="2.5" />
        <rect x="12" y="12" width="8" height="8" rx="1.5" fill="${goldColor}" />
        
        <!-- Top Right -->
        <rect x="76" y="8" width="16" height="16" rx="3" fill="none" stroke="${primaryColor}" stroke-width="2.5" />
        <rect x="80" y="12" width="8" height="8" rx="1.5" fill="${goldColor}" />
        
        <!-- Bottom Left -->
        <rect x="8" y="76" width="16" height="16" rx="3" fill="none" stroke="${primaryColor}" stroke-width="2.5" />
        <rect x="12" y="80" width="8" height="8" rx="1.5" fill="${goldColor}" />
        
        <!-- Stylized Digital Healing QR Dots Matrix -->
        <g fill="${primaryColor}dd">
            <rect x="30" y="8" width="3" height="3" rx="1" />
            <rect x="38" y="8" width="6" height="3" rx="1" />
            <rect x="48" y="10" width="3" height="3" rx="1" />
            <rect x="56" y="8" width="3" height="3" rx="1" />
            <rect x="64" y="11" width="6" height="3" rx="1" />
            
            <rect x="30" y="16" width="3" height="6" rx="1" />
            <rect x="42" y="18" width="3" height="3" rx="1" fill="${accentColor}" />
            <rect x="50" y="16" width="9" height="3" rx="1" />
            <rect x="64" y="18" width="3" height="3" rx="1" />
            
            <rect x="8" y="30" width="3" height="3" rx="1" />
            <rect x="16" y="32" width="6" height="3" rx="1" />
            <rect x="26" y="30" width="3" height="3" rx="1" />
            <rect x="34" y="28" width="9" height="3" rx="1" />
            <rect x="48" y="32" width="3" height="3" rx="1" />
            <rect x="56" y="30" width="6" height="3" rx="1" />
            <rect x="68" y="28" width="3" height="6" rx="1" />
            <rect x="76" y="30" width="9" height="3" rx="1" />
            <rect x="90" y="32" width="3" height="3" rx="1" />
            
            <rect x="8" y="38" width="9" height="3" rx="1" />
            <rect x="22" y="36" width="3" height="3" rx="1" />
            <rect x="30" y="38" width="6" height="3" rx="1" fill="${accentColor}" />
            <rect x="40" y="36" width="3" height="6" rx="1" />
            <rect x="64" y="38" width="6" height="3" rx="1" />
            <rect x="76" y="36" width="3" height="3" rx="1" />
            <rect x="84" y="38" width="9" height="3" rx="1" />
            
            <rect x="14" y="46" width="3" height="3" rx="1" />
            <rect x="22" y="48" width="9" height="3" rx="1" />
            <rect x="36" y="46" width="3" height="3" rx="1" />
            <rect x="60" y="48" width="6" height="3" rx="1" />
            <rect x="72" y="46" width="3" height="3" rx="1" />
            <rect x="80" y="48" width="12" height="3" rx="1" />
            
            <rect x="8" y="56" width="6" height="3" rx="1" />
            <rect x="18" y="58" width="3" height="3" rx="1" />
            <rect x="26" y="54" width="3" height="6" rx="1" />
            <rect x="34" y="58" width="9" height="3" rx="1" />
            <rect x="60" y="56" width="3" height="3" rx="1" />
            <rect x="68" y="58" width="9" height="3" rx="1" />
            <rect x="84" y="54" width="3" height="3" rx="1" />
            <rect x="90" y="58" width="3" height="3" rx="1" />
            
            <rect x="12" y="66" width="3" height="3" rx="1" />
            <rect x="20" y="64" width="6" height="3" rx="1" />
            <rect x="30" y="68" width="3" height="3" rx="1" />
            <rect x="38" y="64" width="3" height="6" rx="1" />
            <rect x="46" y="66" width="9" height="3" rx="1" />
            <rect x="60" y="64" width="3" height="3" rx="1" fill="${accentColor}" />
            <rect x="68" y="68" width="6" height="3" rx="1" />
            <rect x="78" y="66" width="3" height="3" rx="1" />
            <rect x="86" y="64" width="6" height="3" rx="1" />
            
            <rect x="30" y="76" width="9" height="3" rx="1" />
            <rect x="44" y="78" width="3" height="3" rx="1" />
            <rect x="52" y="76" width="6" height="3" rx="1" />
            <rect x="64" y="78" width="3" height="6" rx="1" />
            
            <rect x="30" y="86" width="3" height="3" rx="1" />
            <rect x="38" y="88" width="6" height="3" rx="1" />
            <rect x="48" y="86" width="12" height="3" rx="1" />
            <rect x="68" y="88" width="3" height="3" rx="1" />
        </g>
        
        <!-- Elegant Center Badge Container (Leaf/Water emblem) -->
        <g transform="translate(42, 42)">
            <rect x="0" y="0" width="16" height="16" rx="5" fill="#ffffff" stroke="${accentColor}" stroke-width="1.2" />
            
            <!-- Healing Drop Icon (Simplified Vector) -->
            <path d="M8,3.5 C8,3.5 11.5,7 11.5,9.5 C11.5,11.5 10,13 8,13 C6,13 4.5,11.5 4.5,9.5 C4.5,7 8,3.5 8,3.5 Z" fill="${accentColor}" />
            <!-- Inner Leaf Cutout in Gold -->
            <path d="M8,6 C8,6 9.5,8 9.5,9.5 C9.5,10.5 9,11 8,11 C8,11 8,8.5 8,7.5" fill="none" stroke="${goldColor}" stroke-width="0.8" stroke-linecap="round" />
        </g>
    </svg>`;
    qrCanvas.innerHTML = svgCode;
};

// Modal actions
const openQrModal = () => {
    generateStylizedQrCode();
    qrDialog.showModal();
};

const closeQrModal = () => {
    qrDialog.close();
};

btnShare.addEventListener('click', openQrModal);
closeQrBtn.addEventListener('click', closeQrModal);

// Close modal when clicking outside on the backdrop
qrDialog.addEventListener('click', (e) => {
    if (e.target === qrDialog) {
        closeQrModal();
    }
});


/* ==========================================================================
   DIALOG SHARE & COPY FUNCTIONS
   ========================================================================== */
const btnCopyLink = document.getElementById('btn-copy-link');
const btnShareDialog = document.getElementById('btn-share-dialog');

// Copy link to clipboard
btnCopyLink.addEventListener('click', async () => {
    const link = getCardLink();
    try {
        await navigator.clipboard.writeText(link);
        showToast('Link Copied to Clipboard!', 'fa-solid fa-circle-check');
    } catch (err) {
        showToast('Failed to copy link.', 'fa-solid fa-circle-xmark');
    }
});

// Trigger native share sheet if supported
btnShareDialog.addEventListener('click', async () => {
    const shareData = {
        title: 'Dr. Gnyana Soujanya | Homeopathy',
        text: 'Consult Dr. Gnyana Soujanya, BHMS, MD Homeopathy, for holistic wellness and online consultancy.',
        url: getCardLink()
    };
    
    if (navigator.share) {
        try {
            await navigator.share(shareData);
            showToast('Card Shared Successfully!', 'fa-solid fa-circle-nodes');
            closeQrModal();
        } catch (err) {
            // Ignore abort errors
            if (err.name !== 'AbortError') {
                showToast('Unable to share.', 'fa-solid fa-circle-xmark');
            }
        }
    } else {
        // Fallback: Copy Link
        btnCopyLink.click();
    }
});


/* ==========================================================================
   REAL-TIME CLINIC STATUS DETERMINATION (Open / Closed)
   ========================================================================== */
const updateClinicStatus = () => {
    const statusContainer = document.getElementById('clinic-status');
    const statusText = statusContainer.querySelector('.status-text');
    
    // Get current date and time in Indian Standard Time (IST)
    const now = new Date();
    // Convert current time to IST offset (UTC + 5:30)
    const utc = now.getTime() + (now.getTimezoneOffset() * 60000);
    const istTime = new Date(utc + (3600000 * 5.5));
    
    const day = istTime.getDay(); // 0 = Sunday, 1 = Monday, ..., 6 = Saturday
    const hours = istTime.getHours();
    const minutes = istTime.getMinutes();
    const currentTimeVal = hours * 100 + minutes; // Format: HHMM (e.g. 1030 for 10:30 AM)
    
    statusContainer.className = 'status-indicator'; // Reset classes
    
    if (day === 0) {
        // Sunday
        statusContainer.classList.add('appointment-only');
        statusText.textContent = 'Appointments Only (Sunday)';
    } else {
        // Monday - Saturday Timings:
        // Slot 1: 10:00 AM – 1:00 PM (1000 to 1300)
        // Slot 2: 05:00 PM – 08:30 PM (1700 to 2030)
        const inMorningSlot = (currentTimeVal >= 1000 && currentTimeVal <= 1300);
        const inEveningSlot = (currentTimeVal >= 1700 && currentTimeVal <= 2030);
        
        if (inMorningSlot || inEveningSlot) {
            statusContainer.classList.add('open');
            statusText.textContent = 'Consultation Open Now';
        } else {
            statusContainer.classList.add('closed');
            statusText.textContent = 'Consultation Closed';
        }
    }
};

// Check immediately on load and run on a timer
updateClinicStatus();
setInterval(updateClinicStatus, 60000); // Update every minute


/* ==========================================================================
   INTERACTIVE APPOINTMENT FORM VALIDATION & WHATSAPP GENERATOR
   ========================================================================== */
const form = document.getElementById('appointment-form');

form.addEventListener('submit', (e) => {
    e.preventDefault();
    
    // Reset former validation states
    const formGroups = form.querySelectorAll('.form-group');
    formGroups.forEach(group => group.classList.remove('invalid'));
    
    let isFormValid = true;
    
    // 1. Validate Name
    const nameInput = document.getElementById('patient-name');
    const nameVal = nameInput.value.trim();
    const nameError = document.getElementById('name-error');
    if (nameVal.length < 2) {
        nameInput.parentElement.parentElement.classList.add('invalid');
        nameError.textContent = 'Please enter your full name (minimum 2 characters).';
        isFormValid = false;
    }
    
    // 2. Validate Phone
    const phoneInput = document.getElementById('patient-phone');
    const phoneVal = phoneInput.value.trim();
    const phoneError = document.getElementById('phone-error');
    // Basic phone regex matching 7-15 digits
    const phoneRegex = /^[0-9\s\-+\(\)]{7,15}$/;
    if (!phoneRegex.test(phoneVal)) {
        phoneInput.parentElement.parentElement.classList.add('invalid');
        phoneError.textContent = 'Please enter a valid phone number.';
        isFormValid = false;
    }
    
    // 3. Validate Consultation Type
    const typeSelect = document.getElementById('consult-type');
    const typeVal = typeSelect.value;
    const typeError = document.getElementById('type-error');
    if (!typeVal) {
        typeSelect.parentElement.parentElement.classList.add('invalid');
        typeError.textContent = 'Please select a consultation type.';
        isFormValid = false;
    }
    
    // If not valid, stop here
    if (!isFormValid) {
        showToast('Please correct the errors in the form.', 'fa-solid fa-triangle-exclamation');
        return;
    }
    
    // Get brief health concern
    const concernInput = document.getElementById('health-concern');
    const concernVal = concernInput.value.trim() || 'Not specified';
    
    // Simulate API/Loading State
    const submitBtn = form.querySelector('.submit-btn');
    const btnText = submitBtn.querySelector('.btn-text');
    const btnLoader = submitBtn.querySelector('.btn-loader');
    const btnIcon = submitBtn.querySelector('.btn-icon');
    
    submitBtn.disabled = true;
    btnText.classList.add('hidden');
    btnIcon.classList.add('hidden');
    btnLoader.classList.remove('hidden');
    
    setTimeout(() => {
        // Reset button states
        submitBtn.disabled = false;
        btnText.classList.remove('hidden');
        btnIcon.classList.remove('hidden');
        btnLoader.classList.add('hidden');
        
        // Show success toast
        showToast('Consultation Request Formed!', 'fa-solid fa-envelope-circle-check');
        
        // Generate Pre-Filled WhatsApp message
        const whatsappText = [
            `*Homeopathy Consultation Inquiry*`,
            `-----------------------------`,
            `*Name:* ${nameVal}`,
            `*Phone:* ${phoneVal}`,
            `*Type:* ${typeVal}`,
            `*Health Concern:* ${concernVal}`,
            `-----------------------------`,
            `Requested via Digital Visiting Card.`
        ].join('\n');
        
        const waLink = `https://wa.me/917730821023?text=${encodeURIComponent(whatsappText)}`;
        
        // Open WhatsApp in a new tab to complete booking
        window.open(waLink, '_blank');
        
        // Reset form
        form.reset();
        
    }, 1500);
});


/* ==========================================================================
   CUSTOM TOAST NOTIFICATION UTILITIES
   ========================================================================== */
function showToast(message, iconClass = 'fa-solid fa-info-circle') {
    const toastContainer = document.getElementById('toast-container');
    
    // Create toast element
    const toast = document.createElement('div');
    toast.className = 'toast';
    
    // Inject icon and message content
    toast.innerHTML = `<i class="${iconClass}"></i><span>${message}</span>`;
    
    // Append to container
    toastContainer.appendChild(toast);
    
    // Auto-remove toast from DOM after animations complete (2.5s delay + 0.4s fadeout)
    setTimeout(() => {
        toast.remove();
    }, 2900);
}


/* ==========================================================================
   INTERSECTION OBSERVER FOR SCROLL REVEALS
   ========================================================================== */
const observerOptions = {
    root: null,
    rootMargin: '0px',
    threshold: 0.12
};

const sectionObserver = new IntersectionObserver((entries, observer) => {
    entries.forEach(entry => {
        if (entry.isIntersecting) {
            entry.target.classList.add('visible');
            // Unobserve once shown
            observer.unobserve(entry.target);
        }
    });
}, observerOptions);

// Observe all fade-in sections
document.querySelectorAll('.fade-in-up').forEach(section => {
    sectionObserver.observe(section);
});
