document.addEventListener('DOMContentLoaded', function () {
    // Mobile Navigation Toggle
    document.querySelectorAll('.navbar').forEach(function (nav) {
        let btn = nav.querySelector('.nav-toggle');
        if (!btn) {
            btn = document.createElement('button');
            btn.className = 'nav-toggle';
            btn.setAttribute('aria-expanded', 'false');
            btn.setAttribute('aria-label', 'Toggle Navigation Menu');
            btn.innerHTML = '&#9776;';
            nav.insertBefore(btn, nav.querySelector('.nav-links'));
        }

        const links = nav.querySelector('.nav-links');
        if (links) {
            btn.addEventListener('click', function () {
                const open = links.classList.toggle('open');
                btn.setAttribute('aria-expanded', String(open));
            });

            // Close when clicking outside
            document.addEventListener('click', function (e) {
                if (!nav.contains(e.target)) {
                    links.classList.remove('open');
                    btn.setAttribute('aria-expanded', 'false');
                }
            });
        }
    });

    // Glassmorphic Navbar Scrolled Effect
    const nav = document.querySelector('.navbar');
    if (nav) {
        window.addEventListener('scroll', function () {
            if (window.scrollY > 40) {
                nav.classList.add('scrolled');
            } else {
                nav.classList.remove('scrolled');
            }
        });
    }
});
