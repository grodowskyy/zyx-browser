param(
    [string]$Lang = "pl",
    [string]$OutDir = "dist\ZYX-Browser-Portable",
    [switch]$CopyToDesktop
)

$ErrorActionPreference = "Stop"

$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$cacheDir = Join-Path $root ".cache"
$installerPath = Join-Path $cacheDir "firefox-esr-$Lang.exe"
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

if (-not (Test-Path $installerPath)) {
    $url = "https://download.mozilla.org/?product=firefox-esr-latest-ssl&os=win64&lang=$Lang"
    Write-Host "Downloading Firefox ESR ($Lang)..."
    Invoke-WebRequest -Uri $url -OutFile $installerPath -UseBasicParsing
}

try {
    Write-Host "Extracting Firefox ESR..."
    New-Item -ItemType Directory -Path $extractDir | Out-Null

    $sig = [byte[]](0x37, 0x7A, 0xBC, 0xAF, 0x27, 0x1C)
    $sevenZipPath = Join-Path $extractDir "payload.7z"
    $inStream = [System.IO.File]::OpenRead($installerPath)
    try {
        $probeLen = [Math]::Min($inStream.Length, 2MB)
        $buf = New-Object byte[] $probeLen
        $null = $inStream.Read($buf, 0, $probeLen)
        $offset = -1
        for ($i = 0; $i -le ($probeLen - $sig.Length); $i++) {
            $match = $true
            for ($j = 0; $j -lt $sig.Length; $j++) {
                if ($buf[$i + $j] -ne $sig[$j]) { $match = $false; break }
            }
            if ($match) { $offset = $i; break }
        }
        if ($offset -lt 0) {
            throw "7z payload not found in installer"
        }
        $inStream.Position = $offset
        $outStream = [System.IO.File]::Create($sevenZipPath)
        try {
            $inStream.CopyTo($outStream)
        }
        finally {
            $outStream.Dispose()
        }
    }
    finally {
        $inStream.Dispose()
    }

    & tar.exe -xf "$sevenZipPath" -C "$extractDir"
    if ($LASTEXITCODE -ne 0) {
        throw "tar.exe failed with exit code $LASTEXITCODE"
    }

    $ffExe = Get-ChildItem -Path $extractDir -Filter "firefox.exe" -Recurse | Select-Object -First 1
    if (-not $ffExe) {
        throw "firefox.exe not found in extracted archive"
    }
    $ffSource = $ffExe.Directory.FullName

    if (Test-Path $outPath) {
        Remove-Item -Path $outPath -Recurse -Force
    }
    New-Item -ItemType Directory -Path $appDir, $chromeDir, $extDir, $startpageOut | Out-Null

    Write-Host "Copying runtime and config..."
    Copy-Item -Path (Join-Path $ffSource "*") -Destination $appDir -Recurse -Force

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
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, (Join-Path $root "assets\logo.png"), "startpage/logo.png") | Out-Null
    }
    finally {
        $zip.Dispose()
    }

    $launcher = "@echo off`r`nstart `"`" `"%~dp0app\firefox.exe`" -profile `"%~dp0profile`" -no-remote`r`n"
    Set-Content -Path (Join-Path $outPath "ZYX-Browser.bat") -Value $launcher -Encoding Ascii

    $csc = Get-ChildItem "C:\Windows\Microsoft.NET\Framework64\v4.*\csc.exe" -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
    if (-not $csc) {
        throw "csc.exe not found"
    }

    Write-Host "Compiling ZYX Browser.exe..."
    $launcherSrc = Join-Path $root "launcher\Program.cs"
    $icoPath = Join-Path $root "assets\zyx.ico"
    $exeOut = Join-Path $outPath "ZYX Browser.exe"
    & $csc /nologo /target:winexe /optimize+ "/win32icon:$icoPath" /reference:System.Windows.Forms.dll "/out:$exeOut" "$launcherSrc"
    if ($LASTEXITCODE -ne 0) {
        throw "csc.exe failed with exit code $LASTEXITCODE"
    }

    if ($CopyToDesktop) {
        $desktop = [Environment]::GetFolderPath("Desktop")
        Copy-Item -Path $exeOut -Destination (Join-Path $desktop "ZYX Browser.exe") -Force
        Write-Host "Copied to Desktop: $(Join-Path $desktop 'ZYX Browser.exe')"
    }

    Write-Host "Build complete: $outPath"
}
finally {
    if (Test-Path $extractDir) {
        Remove-Item -Path $extractDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
