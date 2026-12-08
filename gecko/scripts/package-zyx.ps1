param(
    [Parameter(Mandatory = $true)]
    [string]$ObjDir,
    [string]$OutDir = "dist\ZYX-Browser-Gecko-win64"
)

$ErrorActionPreference = "Stop"

$root = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$outPath = if ([System.IO.Path]::IsPathRooted($OutDir)) { $OutDir } else { Join-Path $root $OutDir }
$appDir = Join-Path $outPath "app"
$profileDir = Join-Path $outPath "profile"
$chromeDir = Join-Path $profileDir "chrome"
$startpageOut = Join-Path $outPath "startpage"

$distSearch = Join-Path $ObjDir "dist"
$pkgZip = Get-ChildItem -Path $distSearch -Filter "*.win64.zip" -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $pkgZip) {
    throw "packaged win64 zip not found in $distSearch"
}

$tmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("zyx-pkg-" + [guid]::NewGuid().ToString("N"))
try {
    New-Item -ItemType Directory -Path $tmpDir | Out-Null
    & tar.exe -xf "$($pkgZip.FullName)" -C "$tmpDir"
    if ($LASTEXITCODE -ne 0) {
        throw "tar.exe failed with exit code $LASTEXITCODE"
    }

    $exeFile = Get-ChildItem -Path $tmpDir -Filter "zyx.exe" -Recurse | Select-Object -First 1
    if (-not $exeFile) {
        $exeFile = Get-ChildItem -Path $tmpDir -Filter "firefox.exe" -Recurse | Select-Object -First 1
    }
    if (-not $exeFile) {
        throw "browser executable not found in $($pkgZip.Name)"
    }

    if (Test-Path $outPath) {
        Remove-Item -Path $outPath -Recurse -Force
    }
    New-Item -ItemType Directory -Path $appDir, $chromeDir, $startpageOut | Out-Null

    Copy-Item -Path (Join-Path $exeFile.Directory.FullName "*") -Destination $appDir -Recurse -Force

    $distDir = Join-Path $appDir "distribution"
    $prefDir = Join-Path $appDir "defaults\pref"
    $iconDir = Join-Path $appDir "browser\chrome\icons\default"
    New-Item -ItemType Directory -Path $distDir, $prefDir, $iconDir -Force | Out-Null

    Copy-Item -Path (Join-Path $root "config\policies.json") -Destination (Join-Path $distDir "policies.json") -Force
    Copy-Item -Path (Join-Path $root "config\autoconfig.js") -Destination (Join-Path $prefDir "autoconfig.js") -Force
    Copy-Item -Path (Join-Path $root "config\zyx.cfg") -Destination (Join-Path $appDir "zyx.cfg") -Force
    Copy-Item -Path (Join-Path $root "config\zyx-prefs.js") -Destination (Join-Path $profileDir "user.js") -Force

    Copy-Item -Path (Join-Path $root "theme\userChrome.css") -Destination (Join-Path $chromeDir "userChrome.css") -Force
    Copy-Item -Path (Join-Path $root "theme\userContent.css") -Destination (Join-Path $chromeDir "userContent.css") -Force
    Copy-Item -Path (Join-Path $root "startpage\*") -Destination $startpageOut -Recurse -Force
    Copy-Item -Path (Join-Path $root "assets\logo.png") -Destination (Join-Path $startpageOut "logo.png") -Force
    Copy-Item -Path (Join-Path $root "assets\zyx.ico") -Destination (Join-Path $iconDir "main-window.ico") -Force

    $exeName = $exeFile.Name
    $bat = "@echo off`r`nstart `"`" `"%~dp0app\$exeName`" -profile `"%~dp0profile`" -no-remote`r`n"
    Set-Content -Path (Join-Path $outPath "ZYX-Browser.bat") -Value $bat -Encoding Ascii

    $archivePath = Join-Path $root "dist\ZYX-Browser-win64.zip"
    if (Test-Path $archivePath) {
        Remove-Item -Path $archivePath -Force
    }
    Compress-Archive -Path (Join-Path $outPath "*") -DestinationPath $archivePath -Force
    Write-Host "Packaged ZYX Browser: $archivePath"
}
finally {
    if (Test-Path $tmpDir) {
        Remove-Item -Path $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
