/* ─────────────────────────────────────────────────────────────────────────────
   es-layout.js — Earth Strong layout runtime
   Handles: Lenis smooth scroll · Header scroll/mobile-menu · PageLoader stairs
   Called from EarthStrongLayout.razor via IJSRuntime
───────────────────────────────────────────────────────────────────────────── */

window.esLayout = (() => {
    let lenis = null;
    let _scrollHandler = null;

    /* ── Lenis ─────────────────────────────────────────────────────────────── */
    function initLenis() {
        if (lenis) { lenis.destroy(); lenis = null; }
        if (typeof Lenis === 'undefined') return;

        lenis = new Lenis({
            duration: 1.2,
            easing: (t) => Math.min(1, 1.001 - Math.pow(2, -10 * t)),
            smoothWheel: true,
        });

        if (typeof gsap !== 'undefined') {
            gsap.ticker.add((time) => lenis.raf(time * 1000));
            gsap.ticker.lagSmoothing(0);
        } else {
            function raf(time) {
                lenis.raf(time);
                requestAnimationFrame(raf);
            }
            requestAnimationFrame(raf);
        }
    }

    /* ── Header ────────────────────────────────────────────────────────────── */
    function initHeader() {
        const header    = document.querySelector('.es-header');
        const headerBg  = document.querySelector('.es-header__bg');
        const hamburger = document.querySelector('.es-header__hamburger');
        const mobileMenu = document.querySelector('.es-mobile-menu');
        const hamOpen   = document.querySelector('.es-header__ham-open');
        const hamClose  = document.querySelector('.es-header__ham-close');
        if (!header) return;

        // Transparent header on earth-strong page (has dark hero)
        const hasHero = true;
        let scrolled  = window.scrollY > 50;
        let menuOpen  = false;

        function updateHeader() {
            const isLight = !hasHero || scrolled || menuOpen;
            header.style.height = scrolled ? '58px' : '138px';

            if (headerBg) {
                headerBg.style.transform = isLight
                    ? 'translate3d(0,0,0)'
                    : 'translate3d(0,-100%,0)';
            }

            document.querySelectorAll('.es-header__nav-link').forEach(el => {
                el.style.color = isLight ? '#000' : '#fff';
            });

            document.querySelectorAll('.es-header__ham-open span').forEach(el => {
                el.style.backgroundColor = isLight ? '#141414' : '#fff';
            });

            const logo = header.querySelector('.es-header__logo img');
            if (logo) logo.style.filter = isLight ? 'none' : 'brightness(0) invert(1)';
        }

        // Remove old listener if any
        if (_scrollHandler) window.removeEventListener('scroll', _scrollHandler, true);
        _scrollHandler = () => { scrolled = window.scrollY > 50; updateHeader(); };
        window.addEventListener('scroll', _scrollHandler, { passive: true });

        // Mobile menu toggle
        if (hamburger && mobileMenu) {
            hamburger.addEventListener('click', () => {
                menuOpen = !menuOpen;

                mobileMenu.style.clipPath = menuOpen
                    ? 'polygon(0 0, 100% 0, 100% 100%, 0 100%)'
                    : 'polygon(100% 0, 100% 0, 100% 100%, 100% 100%)';
                mobileMenu.style.opacity       = menuOpen ? '1' : '0';
                mobileMenu.style.pointerEvents = menuOpen ? 'auto' : 'none';

                if (hamOpen)  hamOpen.style.opacity  = menuOpen ? '0' : '1';
                if (hamClose) hamClose.style.opacity = menuOpen ? '1' : '0';

                document.body.style.overflow = menuOpen ? 'hidden' : '';
                hamburger.setAttribute('aria-expanded', String(menuOpen));
                hamburger.setAttribute('aria-label', menuOpen ? 'Close menu' : 'Open menu');

                mobileMenu.querySelectorAll('.es-mobile-menu__link').forEach((link, i) => {
                    if (menuOpen) {
                        link.style.transition = `transform 0.8s cubic-bezier(0.23,1,0.32,1) ${i * 0.07}s, opacity 0.2s linear ${i * 0.07 + 0.2}s`;
                        link.style.transform  = 'translateX(0)';
                        link.style.opacity    = '1';
                    } else {
                        link.style.transition = 'transform 0.8s cubic-bezier(0.755,0.05,0.855,0.06), opacity 0.2s linear 0.4s';
                        link.style.transform  = 'translateX(3em)';
                        link.style.opacity    = '0';
                    }
                });

                updateHeader();
            });
        }

        updateHeader();
    }

    /* ── PageLoader stairs ─────────────────────────────────────────────────── */
    function playLoader(isInitial) {
        const bg   = document.querySelector('.es-loader__bg');
        const cols = Array.from(document.querySelectorAll('.es-loader__col'));
        if (!bg || cols.length === 0 || typeof gsap === 'undefined') return;

        const STAGGER  = 0.07;
        const COVER_D  = 0.45;
        const REVEAL_D = 0.55;

        gsap.killTweensOf([bg, ...cols]);

        const tl = gsap.timeline({
            onComplete() {
                gsap.set(bg,   { display: 'none' });
                gsap.set(cols, { display: 'none' });
            }
        });

        if (isInitial) {
            gsap.set(bg,   { display: 'block', opacity: 1 });
            gsap.set(cols, { display: 'block', scaleY: 1, transformOrigin: 'top center' });

            tl.to(bg,   { opacity: 0, duration: 0.4, ease: 'none' }, 0);
            tl.to(cols, {
                scaleY: 0, duration: REVEAL_D, ease: 'power3.inOut',
                stagger: { each: STAGGER, from: 'start' }
            }, 0.1);
        } else {
            gsap.set(bg,   { display: 'block', opacity: 0 });
            gsap.set(cols, { display: 'block', scaleY: 0, transformOrigin: 'bottom center' });

            tl.to(bg,   { opacity: 1, duration: 0.15, ease: 'none' }, 0);
            tl.to(cols, {
                scaleY: 1, duration: COVER_D, ease: 'power3.in',
                stagger: { each: STAGGER, from: 'start' }
            }, 0);

            const revealStart = COVER_D + STAGGER * 4 + 0.05;
            tl.call(() => gsap.set(cols, { transformOrigin: 'top center' }), [], revealStart);
            tl.to(cols, {
                scaleY: 0, duration: REVEAL_D, ease: 'power3.inOut',
                stagger: { each: STAGGER, from: 'start' }
            }, revealStart);
            tl.to(bg, { opacity: 0, duration: 0.3, ease: 'none' }, revealStart + REVEAL_D);
        }
    }

    /* ── Public API ────────────────────────────────────────────────────────── */
    return {
        init() {
            initLenis();
            initHeader();
            playLoader(true);
        },
        playPageTransition() {
            playLoader(false);
            // Reset scroll state after new page content renders
            window.scrollTo({ top: 0, behavior: 'instant' });
            if (lenis) lenis.scrollTo(0, { immediate: true });
        }
    };
})();
