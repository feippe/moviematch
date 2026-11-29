// turns on the service worker (the app can be installed and opens faster)

if ("serviceWorker" in navigator) {
    window.addEventListener("load", function () {
        navigator.serviceWorker.register("/sw.js").catch(function (error) {
            console.error("Service worker error:", error);
        });
    });
}