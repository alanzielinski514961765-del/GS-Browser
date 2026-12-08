// GS Core — lekkość, prywatność i kontrola pamięci w silniku Gecko
user_pref("toolkit.telemetry.enabled", false);
user_pref("toolkit.telemetry.unified", false);
user_pref("datareporting.healthreport.uploadEnabled", false);
user_pref("browser.newtabpage.activity-stream.feeds.telemetry", false);
user_pref("browser.newtabpage.activity-stream.telemetry", false);
user_pref("extensions.pocket.enabled", false);

// GS Snooze — oszczędzanie pamięci na nieaktywnych kartach
user_pref("browser.tabs.unloadOnLowMemory", true);
user_pref("browser.low_commit_memory_threshold_mb", 512);

// Ograniczenie zapisu sesji na dysk (mniejsze obciążenie I/O)
user_pref("browser.sessionstore.interval", 60000);

// Wsparcie dla własnych stylów interfejsu GS Skins / GS Dock
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
