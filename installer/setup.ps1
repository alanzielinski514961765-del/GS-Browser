Write-Host "=== GS BROWSER Installer ===" -ForegroundColor Cyan

$defaultDir = Join-Path $env:LOCALAPPDATA "GS-BROWSER"
$installDir = Read-Host "Folder instalacji [Enter = $defaultDir]"
if ([string]::IsNullOrWhiteSpace($installDir)) {
    $installDir = $defaultDir
}

New-Item -ItemType Directory -Path $installDir -Force | Out-Null

$tmpDir = "C:\Temp\gs_setup_" + [guid]::NewGuid().ToString("N")
New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

function Get-GsAsset {
    param(
        [string]$RepoPath,
        [string]$OutFile
    )

    $localCandidate = Join-Path (Get-Location) $RepoPath
    if (Test-Path $localCandidate) {
        Copy-Item $localCandidate -Destination $OutFile -Force
        return $true
    }

    $rawUrl = "https://raw.githubusercontent.com/alanzielinski514961765-del/GS-Browser/main/$RepoPath"
    try {
        Invoke-WebRequest -Uri $rawUrl -OutFile $OutFile -UseBasicParsing -ErrorAction Stop
        return $true
    } catch {
        Write-Host "Uwaga: nie udalo sie pobrac $RepoPath" -ForegroundColor DarkYellow
        return $false
    }
}

$ffExe = Join-Path $tmpDir "firefox-esr-setup.exe"
Write-Host "Pobieranie silnika Gecko (Firefox ESR)..." -ForegroundColor Yellow
Invoke-WebRequest -Uri "https://download.mozilla.org/?product=firefox-esr-latest-ssl&os=win64&lang=pl" -OutFile $ffExe -UseBasicParsing

Write-Host "Instalacja bazowego silnika..." -ForegroundColor Yellow
$ffTarget = Join-Path $tmpDir "gecko-base"
New-Item -ItemType Directory -Path $ffTarget -Force | Out-Null
Start-Process -FilePath $ffExe -ArgumentList "/S" -Wait -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

$foundEngine = $false
$possibleDirs = @(
    $ffTarget,
    "C:\Program Files\Mozilla Firefox",
    "C:\Program Files (x86)\Mozilla Firefox"
)

foreach ($cand in $possibleDirs) {
    if (Test-Path (Join-Path $cand "firefox.exe")) {
        Write-Host "Kopiowanie silnika z: $cand" -ForegroundColor Yellow
        Copy-Item "$cand\*" -Destination $installDir -Recurse -Force -ErrorAction SilentlyContinue
        $foundEngine = $true
        break
    }
}

if (-not $foundEngine) {
    Write-Host "UWAGA: Nie znaleziono firefox.exe po instalacji bazowego silnika!" -ForegroundColor Red
}

New-Item -ItemType Directory -Path "$installDir\distribution" -Force | Out-Null
New-Item -ItemType Directory -Path "$installDir\gs-profile\chrome\startpage" -Force | Out-Null

Write-Host "Pobieranie plikow GS BROWSER z repozytorium..." -ForegroundColor Yellow

$filesMap = @{
    "core-gecko/policies.json"         = "$installDir\distribution\policies.json"
    "core-gecko/user.js"               = "$installDir\gs-profile\user.js"
    "ui-gx/userChrome.css"             = "$installDir\gs-profile\chrome\userChrome.css"
    "ui-gx/startpage/index.html"       = "$installDir\gs-profile\chrome\startpage\index.html"
    "control-panel/gs-control.ps1"     = "$installDir\gs-control.ps1"
}

foreach ($entry in $filesMap.GetEnumerator()) {
    $ok = Get-GsAsset -RepoPath $entry.Key -OutFile $entry.Value
    if ($ok) {
        Write-Host "  [OK] $($entry.Key)" -ForegroundColor Green
    } else {
        Write-Host "  [POMINIETO] $($entry.Key)" -ForegroundColor DarkYellow
    }
}

$startpagePath = "$installDir\gs-profile\chrome\startpage\index.html"
if (-not (Test-Path $startpagePath)) {
    @(
        '<!DOCTYPE html>',
        '<html lang="pl">',
        '<head><meta charset="UTF-8" /><title>GS Grid</title></head>',
        '<body style="background:#0d0f14;color:#e8ecf3;font-family:Segoe UI,sans-serif;display:grid;place-items:center;height:100vh;margin:0;">',
        '  <div><h1>GS BROWSER</h1><p>GS Grid gotowy</p></div>',
        '</body></html>'
    ) | Set-Content -Path $startpagePath -Encoding UTF8
}

$startpageUrl = "file:///" + ($startpagePath -replace "\\", "/")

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

$desktop = [Environment]::GetFolderPath("Desktop")
$shortcutPath = Join-Path $desktop "GS BROWSER.lnk"
$wsh = New-Object -ComObject WScript.Shell
$shortcut = $wsh.CreateShortcut($shortcutPath)
$shortcut.TargetPath = Join-Path $installDir "firefox.exe"
$shortcut.Arguments = "-profile `"$installDir\gs-profile`" -no-remote"
$shortcut.WorkingDirectory = $installDir
$shortcut.Save()

try {
    if (Test-Path $tmpDir) {
        Remove-Item -Path $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
    }
} catch {}

Write-Host "GS BROWSER zainstalowany w: $installDir" -ForegroundColor Green
Start-Sleep -Seconds 3
