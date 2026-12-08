param(
    [string]$EsrVersion = "153.9.0esr",
    [string]$WorkDir = "gecko-src"
)

$ErrorActionPreference = "Stop"

$root = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$cacheDir = Join-Path $root ".cache"
$tarName = "firefox-$EsrVersion.source.tar.xz"
$tarPath = Join-Path $cacheDir $tarName
$workPath = if ([System.IO.Path]::IsPathRooted($WorkDir)) { $WorkDir } else { Join-Path $root $WorkDir }

if (-not (Test-Path $cacheDir)) {
    New-Item -ItemType Directory -Path $cacheDir | Out-Null
}

if (-not (Test-Path $tarPath)) {
    $url = "https://archive.mozilla.org/pub/firefox/releases/$EsrVersion/source/$tarName"
    Write-Host "Downloading Gecko source ($EsrVersion)..."
    Invoke-WebRequest -Uri $url -OutFile $tarPath -UseBasicParsing
}

if (-not (Test-Path $workPath)) {
    New-Item -ItemType Directory -Path $workPath | Out-Null
}

$srcRoot = Get-ChildItem -Path $workPath -Directory -Filter "firefox-*" | Select-Object -First 1 -ExpandProperty FullName
if (-not $srcRoot) {
    Write-Host "Extracting Gecko source..."
    & tar.exe -xf "$tarPath" -C "$workPath"
    if ($LASTEXITCODE -ne 0) {
        throw "tar.exe failed with exit code $LASTEXITCODE"
    }
    $srcRoot = Get-ChildItem -Path $workPath -Directory -Filter "firefox-*" | Select-Object -First 1 -ExpandProperty FullName
    if (-not $srcRoot) {
        throw "extracted source directory not found"
    }
}

$unofficial = Join-Path $srcRoot "browser\branding\unofficial"
$brandingDest = Join-Path $srcRoot "browser\branding\zyx"
if (Test-Path $brandingDest) {
    Remove-Item -Path $brandingDest -Recurse -Force
}
Copy-Item -Path $unofficial -Destination $brandingDest -Recurse -Force

$overlay = Join-Path $root "gecko\branding\zyx"
Copy-Item -Path (Join-Path $overlay "*") -Destination $brandingDest -Recurse -Force

$icoSrc = Join-Path $root "assets\zyx.ico"
foreach ($name in @("firefox.ico", "firefox64.ico", "document.ico", "newwindow.ico", "newtab.ico", "pbmode.ico")) {
    Copy-Item -Path $icoSrc -Destination (Join-Path $brandingDest $name) -Force
}

$contentDir = Join-Path $brandingDest "content"
if (-not (Test-Path $contentDir)) {
    New-Item -ItemType Directory -Path $contentDir -Force | Out-Null
}
$logoSrc = Join-Path $root "assets\logo.png"
Copy-Item -Path $logoSrc -Destination (Join-Path $contentDir "about-logo.png") -Force
Copy-Item -Path $logoSrc -Destination (Join-Path $contentDir "about-logo@2x.png") -Force

Add-Type -AssemblyName System.Drawing
$bmp = [System.Drawing.Bitmap]::FromFile($logoSrc)
try {
    foreach ($sz in @(16, 32, 48, 64, 128)) {
        $dest = New-Object System.Drawing.Bitmap($sz, $sz, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $g = [System.Drawing.Graphics]::FromImage($dest)
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        $g.DrawImage($bmp, 0, 0, $sz, $sz)
        $g.Dispose()
        $dest.Save((Join-Path $brandingDest "default$sz.png"), [System.Drawing.Imaging.ImageFormat]::Png)
        $dest.Dispose()
    }
}
finally {
    $bmp.Dispose()
}

Copy-Item -Path (Join-Path $root "gecko\mozconfig") -Destination (Join-Path $srcRoot "mozconfig") -Force
Write-Host "Gecko source prepared: $srcRoot"
