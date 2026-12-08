param(
    [string]$Lang = "pl",
    [string]$OutDir = "dist\ZYX-Browser-Portable"
)

$ErrorActionPreference = "Stop"

$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$cacheDir = Join-Path $root ".cache"
$msiPath = Join-Path $cacheDir "firefox-esr-$Lang.msi"
$outPath = if ([System.IO.Path]::IsPathRooted($OutDir)) { $OutDir } else { Join-Path $root $OutDir }
$appDir = Join-Path $outPath "app"
$profileDir = Join-Path $outPath "profile"
$chromeDir = Join-Path $profileDir "chrome"
$extDir = Join-Path $profileDir "extensions"
$startpageOut = Join-Path $outPath "startpage"
$extractDir = Join-Path ([System.IO.Path]::GetTempPath()) ("zyx-esr-" + [guid]::NewGuid().ToString("N"))

if (-not (Test-Path $cacheDir)) {
    New-Item -ItemType Directory -Path $cacheDir | Out-Null
}

if (-not (Test-Path $msiPath)) {
    $url = "https://download.mozilla.org/?product=firefox-esr-msi-latest-ssl&os=win64&lang=$Lang"
    Write-Host "Downloading Firefox ESR ($Lang)..."
    Invoke-WebRequest -Uri $url -OutFile $msiPath -UseBasicParsing
}

try {
    Write-Host "Extracting Firefox ESR..."
    New-Item -ItemType Directory -Path $extractDir | Out-Null
    $proc = Start-Process -FilePath "msiexec.exe" -ArgumentList @("/a", "`"$msiPath`"", "/qn", "TARGETDIR=`"$extractDir`"") -Wait -PassThru
    if ($proc.ExitCode -ne 0) {
        throw "msiexec failed with exit code $($proc.ExitCode)"
    }

    $ffSource = Join-Path $extractDir "Mozilla Firefox"
    if (-not (Test-Path (Join-Path $ffSource "firefox.exe"))) {
        throw "firefox.exe not found in extracted MSI"
    }

    if (Test-Path $outPath) {
        Remove-Item -Path $outPath -Recurse -Force
    }
    New-Item -ItemType Directory -Path $appDir, $chromeDir, $extDir, $startpageOut | Out-Null

    Write-Host "Copying runtime and config..."
    Copy-Item -Path (Join-Path $ffSource "*") -Destination $appDir -Recurse -Force

    $distDir = Join-Path $appDir "distribution"
    New-Item -ItemType Directory -Path $distDir -Force | Out-Null
    Copy-Item -Path (Join-Path $root "config\policies.json") -Destination (Join-Path $distDir "policies.json") -Force
    Copy-Item -Path (Join-Path $root "config\zyx-prefs.js") -Destination (Join-Path $profileDir "user.js") -Force

    Copy-Item -Path (Join-Path $root "theme\userChrome.css") -Destination (Join-Path $chromeDir "userChrome.css") -Force
    Copy-Item -Path (Join-Path $root "theme\userContent.css") -Destination (Join-Path $chromeDir "userContent.css") -Force
    Copy-Item -Path (Join-Path $root "startpage\*") -Destination $startpageOut -Recurse -Force

    Write-Host "Packaging ZYX Eco extension..."
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem

    $xpiPath = Join-Path $extDir "zyx-eco@zyx.browser.xpi"
    $zip = [System.IO.Compression.ZipFile]::Open($xpiPath, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        $extSrc = Join-Path $root "extension"
        foreach ($f in Get-ChildItem -Path $extSrc -File -Recurse) {
            $rel = $f.FullName.Substring($extSrc.Length + 1).Replace("\", "/")
            [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $f.FullName, $rel) | Out-Null
        }
        $spSrc = Join-Path $root "startpage"
        foreach ($f in Get-ChildItem -Path $spSrc -File -Recurse) {
            $rel = "startpage/" + $f.FullName.Substring($spSrc.Length + 1).Replace("\", "/")
            [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $f.FullName, $rel) | Out-Null
        }
    }
    finally {
        $zip.Dispose()
    }

    $launcher = "@echo off`r`nstart `"`" `"%~dp0app\firefox.exe`" -profile `"%~dp0profile`" -no-remote`r`n"
    Set-Content -Path (Join-Path $outPath "ZYX-Browser.bat") -Value $launcher -Encoding Ascii

    Write-Host "Build complete: $outPath"
}
finally {
    if (Test-Path $extractDir) {
        Remove-Item -Path $extractDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
