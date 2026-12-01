// MovieMatch service worker. it saves the static files, so the app opens fast.
// if you change this file, the browser installs the new version by itself.

// change the number when you want to throw away all the saved files
const CACHE_NAME = "moviematch-v2";

// files we save when the service worker is installed
const FILES_TO_SAVE = [
    "/offline.html",
    "/css/app.css",
    "/pwa-icons/icon-192.png",
    "/pwa-icons/icon-512.png"
];

// install: save the first files
self.addEventListener("install", function (event) {
    event.waitUntil(saveFiles());

    // use this version right away, do not wait
    self.skipWaiting();
});

async function saveFiles() {
    const cache = await caches.open(CACHE_NAME);

    for (const file of FILES_TO_SAVE) {
        try {
            await cache.add(file);
        } catch (error) {
            // one missing file must not break the install
            console.error("Could not save " + file, error);
        }
    }
}

// activate: delete the files saved by old versions
self.addEventListener("activate", function (event) {
    event.waitUntil(removeOldCaches());

    // take control of the open pages
    self.clients.claim();
});

async function removeOldCaches() {
    const names = await caches.keys();

    for (const name of names) {
        if (name !== CACHE_NAME) {
            await caches.delete(name);
        }
    }
}

// every request of the pages goes through here
self.addEventListener("fetch", function (event) {
    const request = event.request;

    // we only look at GET requests (never saves, logins or swipes)
    if (request.method !== "GET") {
        return;
    }

    const url = new URL(request.url);

    // only our own site
    if (url.origin !== self.location.origin) {
        return;
    }

    // never touch the api, the profile photos or the php pages.
    // they have private data, and they must always be new.
    if (
        url.pathname.startsWith("/api/") ||
        url.pathname.startsWith("/uploads/") ||
        url.pathname.endsWith(".php")
    ) {
        return;
    }

    // html pages: ask the internet first, use the saved page if there is no internet
    if (request.mode === "navigate") {
        if (url.pathname.endsWith(".html")) {
            event.respondWith(getPage(request));
        }
        return;
    }

    // css and js: ask the internet first, so a new deploy shows right away.
    // the saved file is used only when there is no internet
    if (url.pathname.startsWith("/css/") || url.pathname.startsWith("/js/")) {
        event.respondWith(getFreshFile(request));
        return;
    }

    // icons and manifest almost never change: show the saved file now, update it in the background
    if (
        url.pathname.startsWith("/pwa-icons/") ||
        url.pathname === "/manifest.webmanifest"
    ) {
        event.respondWith(getStaticFile(event, request));
    }
});

async function getPage(request) {
    try {
        const response = await fetch(request);

        // save only good answers
        if (response.ok && !response.redirected) {
            const cache = await caches.open(CACHE_NAME);
            cache.put(request, response.clone());
        }

        return response;

    } catch (error) {
        // no internet: use the saved page, or the offline page
        const saved = await caches.match(request);

        if (saved) {
            return saved;
        }

        return caches.match("/offline.html");
    }
}

async function getFreshFile(request) {
    try {
        const response = await fetch(request);

        if (response.ok) {
            const cache = await caches.open(CACHE_NAME);
            cache.put(request, response.clone());
        }

        return response;

    } catch (error) {
        // no internet: use the saved file
        const saved = await caches.match(request);
        return saved || Response.error();
    }
}

async function getStaticFile(event, request) {
    const cache = await caches.open(CACHE_NAME);
    const saved = await cache.match(request);

    // ask the internet too, to keep the saved file new
    const fromInternet = fetch(request)
        .then(function (response) {
            if (response.ok) {
                cache.put(request, response.clone());
            }
            return response;
        })
        .catch(function () {
            return saved;
        });

    // let the browser finish the update in the background
    event.waitUntil(fromInternet);

    // we have a saved file, so the app opens fast
    if (saved) {
        return saved;
    }

    return fromInternet;
}