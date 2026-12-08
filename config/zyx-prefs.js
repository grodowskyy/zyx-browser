user_pref("browser.tabs.unloadOnLowMemory", true);
// Disable in-memory bfcache to cut RAM retention on back/forward history
user_pref("browser.sessionhistory.max_total_viewers", 0);
user_pref("browser.cache.memory.capacity", 65536);
user_pref("media.memory_cache_max_size", 32768);
user_pref("network.prefetch-next", false);
user_pref("network.dns.disablePrefetch", true);
user_pref("network.predictor.enabled", false);
user_pref("browser.newtab.preload", false);
user_pref("browser.urlbar.speculativeConnect.enabled", false);
user_pref("toolkit.cosmeticAnimations.enabled", false);
user_pref("ui.prefersReducedMotion", 1);

user_pref("dom.security.https_only_mode", true);
// Total Cookie Protection (dFPI)
user_pref("network.cookie.cookieBehavior", 5);
user_pref("privacy.fingerprintingProtection", true);
user_pref("privacy.donottrackheader.enabled", true);
user_pref("privacy.globalprivacycontrol.enabled", true);
user_pref("privacy.trackingprotection.enabled", true);
user_pref("privacy.trackingprotection.socialtracking.enabled", true);
user_pref("media.peerconnection.ice.default_address_only", true);
user_pref("beacon.enabled", false);
user_pref("geo.enabled", false);
user_pref("browser.send_pings", false);
user_pref("datareporting.healthreport.uploadEnabled", false);
user_pref("datareporting.policy.dataSubmissionEnabled", false);
user_pref("toolkit.telemetry.enabled", false);
user_pref("toolkit.telemetry.unified", false);
user_pref("toolkit.telemetry.archive.enabled", false);
user_pref("browser.ml.enable", false);
user_pref("browser.ml.chat.enabled", false);
user_pref("browser.urlbar.suggest.quicksuggest.sponsored", false);
user_pref("browser.urlbar.suggest.quicksuggest.nonsponsored", false);
user_pref("browser.search.suggest.enabled", false);

user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
// Allow sideloading the unsigned local ZYX Eco XPI in Firefox ESR
user_pref("xpinstall.signatures.required", false);
user_pref("extensions.autoDisableScopes", 0);
user_pref("browser.startup.page", 1);
user_pref("browser.tabs.inTitlebar", 1);
user_pref("browser.toolbars.bookmarks.visibility", "never");
user_pref("browser.newtabpage.activity-stream.showWeather", false);
user_pref("browser.newtabpage.activity-stream.feeds.weatherfeed", false);
user_pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);
