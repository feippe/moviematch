
// MovieMatch shared menu: a header on top and a tab bar at the bottom.

(function () {
    const items = [
        {
            href: "app.html",
            label: "Home",
            pages: ["app.html"],
            icon: '<path d="M3 11l9-8 9 8"/><path d="M5 10v10h14V10"/>'
        },
        {
            href: "swiping.html",
            label: "Discover",
            pages: ["swiping.html"],
            icon: '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M7 4v16M17 4v16M3 12h18"/>'
        },
        {
            href: "matches.html",
            label: "Matches",
            pages: ["matches.html", "contact.html"],
            icon: '<path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1-1.1a5.5 5.5 0 0 0-7.8 7.8l1 1.1L12 21l7.8-7.5 1-1.1a5.5 5.5 0 0 0 0-7.8z"/>'
        },
        {
            href: "profile.html",
            label: "Profile",
            pages: ["profile.html"],
            icon: '<path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/>'
        }
    ];

    const currentPage = window.location.pathname.split("/").pop() || "app.html";

    function buildHeader() {
        const header = document.createElement("header");
        header.className = "app-header";

        header.innerHTML =
            '<div class="app-header-inner">' +
            '<a class="app-logo" href="app.html">' +
            '<img src="/pwa-icons/icon-192.png" width="34" height="34" alt="">' +
            '<span>MovieMatch</span>' +
            '</a>' +
            '<div class="app-header-actions">' +
            '<a class="app-admin-link" href="admin.html" hidden>Admin</a>' +
            '<a class="app-logout" href="#">Log out</a>' +
            '</div>' +
            '</div>';

        header.querySelector(".app-logout").addEventListener("click", async function (event) {
            event.preventDefault();

            try {
                await fetch("/api/logout.php", { method: "POST" });
            } catch (error) {
                console.error("Logout error:", error);
            }

            window.location.href = "/login.html";
        });

        return header;
    }

    function buildTabBar() {
        const nav = document.createElement("nav");
        nav.className = "app-tabbar";
        nav.setAttribute("aria-label", "Main navigation");

        let links = "";

        items.forEach(function (item) {
            const current = item.pages.indexOf(currentPage) !== -1;

            links +=
                '<a class="app-tab" href="' + item.href + '"' +
                (current ? ' aria-current="page"' : "") + ">" +
                '<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false">' +
                item.icon + "</svg>" +
                "<span>" + item.label + "</span>" +
                "</a>";
        });

        nav.innerHTML = '<div class="app-tabbar-inner">' + links + "</div>";

        return nav;
    }

    // Show Admin link only to administrators.
    async function showAdminLink(header) {
        try {
            const response = await fetch("/api/me.php");

            if (!response.ok) {
                return;
            }

            const data = await response.json();

            if (data.success && data.user.role === "admin") {
                header.querySelector(".app-admin-link").hidden = false;
            }
        } catch (error) {
            console.error("Unable to check admin status:", error);
        }
    }

    // Required TMDB attribution.
    function buildTmdbAttribution() {
        const footer = document.createElement("footer");
        footer.className = "tmdb-attribution";
        footer.setAttribute("aria-label", "Movie data attribution");

        footer.innerHTML =
            '<a href="https://www.themoviedb.org/" target="_blank" rel="noopener noreferrer" aria-label="The Movie Database (TMDB)">' +
            '<img src="https://www.themoviedb.org/assets/2/v4/logos/stacked-green.svg" alt="The Movie Database (TMDB) logo" loading="lazy">' +
            '</a>' +
            '<p>This product uses the TMDB API but is not endorsed or certified by TMDB.</p>';

        return footer;
    }

    const header = buildHeader();

    document.body.classList.add("has-app-nav");
    document.body.prepend(header);
    document.body.append(buildTmdbAttribution());
    document.body.append(buildTabBar());

    showAdminLink(header);
})();
