// userChrome.css / userContent.css activate
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// Trim https:// in urlbar (Firefox default is false)
user_pref("browser.urlbar.trimHttps", true);

// Keep the floating urlbar open/centered while an IME is composing
user_pref("browser.urlbar.keepPanelOpenDuringImeComposition", true);

// Allow transparent pages (Tabliss new tab) to show the window background
user_pref("browser.tabs.allow_transparent_browser", true);

// fx-autoconfig
user_pref("userChromeJS.persistent_domcontent_callback", true);

// ---- performance ----
// 32G RAM / 32 threads: more content processes
user_pref("dom.ipc.processCount", 12);
user_pref("dom.ipc.processCount.webIsolated", 8);

// caches (KB): 1GB disk, 512MB memory
user_pref("browser.cache.disk.smart_size.enabled", false);
user_pref("browser.cache.disk.capacity", 1048576);
user_pref("browser.cache.memory.capacity", 524288);

// fewer session-store writes (ms); default is 15000
user_pref("browser.sessionstore.interval", 60000);

// no screen reader / accessibility tools
user_pref("accessibility.force_disabled", 1);

// experimental GPU paths (vaapi pref is uint32: 1 = force zero-copy)
user_pref("gfx.webrender.batched-texture-uploads", true);
user_pref("media.ffmpeg.vaapi.force-surface-zero-copy", 1);

// Restore Firefox defaults. These also clear the stale opposite values that
// are still in prefs.js; once Firefox has exited cleanly they can be removed.
user_pref("network.dns.disablePrefetch", false);
user_pref("network.prefetch-next", true);
user_pref("network.http.speculative-parallel-limit", 20);
user_pref("widget.gtk.ignore-bogus-leave-notify", 2);
