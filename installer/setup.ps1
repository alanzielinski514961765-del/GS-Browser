Write-Host "=== GS BROWSER Installer ===" -ForegroundColor Cyan

$defaultDir = Join-Path $env:LOCALAPPDATA "GS-BROWSER"
$installDir = Read-Host "Folder instalacji [Enter = $defaultDir]"
if ([string]::IsNullOrWhiteSpace($installDir)) {
    $installDir = $defaultDir
}

New-Item -ItemType Directory -Path $installDir -Force | Out-Null

$tmpDir = Join-Path $env:TEMP ("gs_setup_" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null

$ffExe = Join-Path $tmpDir "firefox-esr-setup.exe"
Write-Host "Pobieranie silnika Gecko (Firefox ESR)..." -ForegroundColor Yellow
Invoke-WebRequest -Uri "https://download.mozilla.org/?product=firefox-esr-latest-ssl&os=win64&lang=pl" -OutFile $ffExe

Write-Host "Instalacja bazowego silnika..." -ForegroundColor Yellow
$ffTarget = Join-Path $tmpDir "gecko-base"
New-Item -ItemType Directory -Path $ffTarget -Force | Out-Null
Start-Process -FilePath $ffExe -ArgumentList "/S /D=$ffTarget" -Wait -ErrorAction SilentlyContinue

if (Test-Path "$ffTarget\firefox.exe") {
    Copy-Item "$ffTarget\*" -Destination $installDir -Recurse -Force
} elseif (Test-Path "C:\Program Files\Mozilla Firefox\firefox.exe") {
    Copy-Item "C:\Program Files\Mozilla Firefox\*" -Destination $installDir -Recurse -Force
}

New-Item -ItemType Directory -Path "$installDir\distribution" -Force | Out-Null
New-Item -ItemType Directory -Path "$installDir\gs-profile\chrome\startpage" -Force | Out-Null

# Kopiowanie plikow z biezacego katalogu roboczego (jesli uruchomiono z folderu repo)
$repoRoot = Get-Location
if (Test-Path "$repoRoot\core-gecko\policies.json") {
    Copy-Item "$repoRoot\core-gecko\policies.json" -Destination "$installDir\distribution\policies.json" -Force
}
if (Test-Path "$repoRoot\core-gecko\user.js") {
    Copy-Item "$repoRoot\core-gecko\user.js" -Destination "$installDir\gs-profile\user.js" -Force
}
if (Test-Path "$repoRoot\ui-gx\userChrome.css") {
    Copy-Item "$repoRoot\ui-gx\userChrome.css" -Destination "$installDir\gs-profile\chrome\userChrome.css" -Force
}
if (Test-Path "$repoRoot\ui-gx\startpage\index.html") {
    Copy-Item "$repoRoot\ui-gx\startpage\index.html" -Destination "$installDir\gs-profile\chrome\startpage\index.html" -Force
}
if (Test-Path "$repoRoot\control-panel\gs-control.ps1") {
    Copy-Item "$repoRoot\control-panel\gs-control.ps1" -Destination "$installDir\gs-control.ps1" -Force
}

$startpageUrl = "file:///" + ((Join-Path $installDir "gs-profile\chrome\startpage\index.html") -replace "\\", "/")

New-Item -ItemType Directory -Path "$installDir\defaults\pref" -Force | Out-Null
@(
    'pref("general.config.filename", "gs-browser.cfg");',
    'pref("general.config.obscure_value", 0);'
) | Set-Content -Path "$installDir\defaults\pref\gs-browser.js" -Encoding UTF8

@(
    'try {',
    "  defaultPref(""browser.startup.homepage"", ""$startpageUrl"");",
    '  defaultPref("toolkit.legacyUserProfileCustomizations.stylesheets", true);',
    '} catch(e) {}'
) | Set-Content -Path "$installDir\gs-browser.cfg" -Encoding UTF8

# Skrot na pulpicie uruchamiajacy profil GS BROWSER
$desktop = [Environment]::GetFolderPath("Desktop")
$shortcutPath = Join-Path $desktop "GS BROWSER.lnk"
$wsh = New-Object -ComObject WScript.Shell
$shortcut = $wsh.CreateShortcut($shortcutPath)
$shortcut.TargetPath = Join-Path $installDir "firefox.exe"
$shortcut.Arguments = "-profile `"$installDir\gs-profile`" -no-remote"
$shortcut.WorkingDirectory = $installDir
$shortcut.Save()

Remove-Item -Path $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
Write-Host "Gotowe! Zainstalowano w: $installDir" -ForegroundColor Green
Start-Sleep -Seconds 2
