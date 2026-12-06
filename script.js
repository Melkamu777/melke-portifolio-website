// ==================== SERVICES DATA ====================
const servicesData = [
    {
        category: "frontend",
        title: "Frontend Development",
        description: `
            <p>
                I build responsive, accessible, and interactive user interfaces using modern HTML5,
                CSS3, JavaScript, and React. Every layout is engineered to look sharp and perform
                smoothly across mobile phones, tablets, and desktop monitors.
            </p>
            <p>
                From pixel-accurate landing pages to dynamic web applications, I focus on clean
                component architecture, semantic markup, and fast page load times.
            </p>
        `
    },
    {
        category: "backend",
        title: "Backend Development",
        description: `
            <p>
                I architect reliable server-side APIs and data models using Node.js, Express, and
                relational or document databases with strong authentication and input validation.
            </p>
            <p>
                Every endpoint is built for predictable performance, clean error handling, and
                seamless integration with web and mobile clients.
            </p>
        `
    },
    {
        category: "fullstack",
        title: "Full-Stack Applications",
        description: `
            <p>
                From database schema and API routes to polished user-facing interfaces, I deliver
                complete end-to-end web products ready for production deployment.
            </p>
            <p>
                I handle state synchronization, responsive layouts, form workflows, and performance
                optimization across the entire stack.
            </p>
        `
    }
];


// ==================== SERVICES TOGGLE ====================
const serviceButtons = document.querySelectorAll('.services_item');
const serviceDetails = document.querySelector('.services_right');

const updateServiceContent = (serviceKey) => {
    if (!serviceDetails) return;
    const matchedService = servicesData.find((item) => item.category === serviceKey);
    if (!matchedService) return;

    serviceDetails.innerHTML = `
        <h3>${matchedService.title}</h3>
        ${matchedService.description}
    `;
};

serviceButtons.forEach((item) => {
    item.addEventListener('click', () => {
        serviceButtons.forEach((btn) => btn.classList.remove('active'));
        item.classList.add('active');
        updateServiceContent(item.dataset.service);
    });
});


// ==================== MIXITUP / PROJECTS FILTER ====================
const projectsContainer = document.querySelector('.projects_container');
const projectFilterButtons = document.querySelectorAll('.projects_categories li');

if (projectsContainer && typeof mixitup === 'function') {
    mixitup(projectsContainer, {
        selectors: {
            target: '.mix'
        },
        animation: {
            duration: 300
        }
    });
}

projectFilterButtons.forEach((button) => {
    button.addEventListener('click', () => {
        projectFilterButtons.forEach((btn) => btn.classList.remove('active'));
        button.classList.add('active');

        // Fallback if MixItUp CDN is unavailable
        if (typeof mixitup !== 'function') {
            const filter = button.dataset.filter;
            document.querySelectorAll('.projects_container .project').forEach((card) => {
                if (filter === 'all' || card.matches(filter)) {
                    card.style.display = 'block';
                } else {
                    card.style.display = 'none';
                }
            });
        }
    });
});


// ==================== SWIPER (TESTIMONIALS) ====================
if (typeof Swiper === 'function') {
    new Swiper('.swiper', {
        slidesPerView: 1,
        spaceBetween: 30,
        pagination: {
            el: '.swiper-pagination',
            clickable: true
        },
        breakpoints: {
            600: {
                slidesPerView: 2
            }
        }
    });
}


// ==================== MOBILE NAV TOGGLE ====================
const navMenu = document.querySelector('.nav_menu');
const navOpenBtn = document.querySelector('.nav_toggle-open');
const navCloseBtn = document.querySelector('.nav_toggle-close');

const openNavHandler = () => {
    if (!navMenu || !navOpenBtn || !navCloseBtn) return;
    navMenu.style.display = 'flex';
    navOpenBtn.style.display = 'none';
    navCloseBtn.style.display = 'inline-block';
};

const closeNavHandler = () => {
    if (!navMenu || !navOpenBtn || !navCloseBtn) return;
    navMenu.style.display = 'none';
    navOpenBtn.style.display = 'inline-block';
    navCloseBtn.style.display = 'none';
};

if (navOpenBtn) {
    navOpenBtn.addEventListener('click', openNavHandler);
}

if (navCloseBtn) {
    navCloseBtn.addEventListener('click', closeNavHandler);
}

document.querySelectorAll('.nav_menu a').forEach((navLink) => {
    navLink.addEventListener('click', () => {
        if (window.innerWidth <= 768) {
            closeNavHandler();
        }
    });
});

window.addEventListener('resize', () => {
    if (!navMenu || !navOpenBtn || !navCloseBtn) return;
    if (window.innerWidth > 768) {
        navMenu.style.display = '';
        navOpenBtn.style.display = '';
        navCloseBtn.style.display = '';
    }
});


// ==================== DARK / LIGHT THEME TOGGLE ====================
const themeBtn = document.querySelector('.nav_theme-btn');
const themeIcon = themeBtn ? themeBtn.querySelector('i') : null;

const applyTheme = (mode) => {
    if (mode === 'light') {
        document.body.classList.remove('dark');
        if (themeIcon) {
            themeIcon.className = 'uil uil-moon';
        }
    } else {
        document.body.classList.add('dark');
        if (themeIcon) {
            themeIcon.className = 'uil uil-sun';
        }
    }
};

const savedTheme = localStorage.getItem('portfolio-theme') || 'dark';
applyTheme(savedTheme);

if (themeBtn) {
    themeBtn.addEventListener('click', () => {
        const nextTheme = document.body.classList.contains('dark') ? 'light' : 'dark';
        applyTheme(nextTheme);
        localStorage.setItem('portfolio-theme', nextTheme);
    });
}