$ErrorActionPreference = 'Stop'

$cacheRoot = 'G:\StudyFlowCache'
$sdkDir = Join-Path $cacheRoot 'firebase_cpp_sdk_windows'
$zipPath = Join-Path $cacheRoot 'firebase_cpp_sdk_windows_12.7.0.zip'
$url = 'https://dl.google.com/firebase/sdk/cpp/firebase_cpp_sdk_windows_12.7.0.zip'
$projectRoot = Split-Path -Parent $PSScriptRoot

function Test-SdkReady {
    param([string]$Path)
    Test-Path (Join-Path $Path 'CMakeLists.txt') -and
        Test-Path (Join-Path $Path 'include\firebase\version.h')
}

if (Test-SdkReady $sdkDir) {
    Write-Host "Firebase C++ SDK already cached at $sdkDir"
    exit 0
}

New-Item -ItemType Directory -Path $cacheRoot -Force | Out-Null

$localExtracted = Join-Path $projectRoot 'build\windows\x64\extracted\firebase_cpp_sdk_windows'
if (Test-SdkReady $localExtracted) {
    Write-Host "Copying Firebase SDK from local build cache..."
    if (Test-Path $sdkDir) { Remove-Item $sdkDir -Recurse -Force }
    Copy-Item $localExtracted $sdkDir -Recurse -Force
    Write-Host "Done: $sdkDir"
    exit 0
}

if (-not (Test-Path $zipPath)) {
    $localZip = Join-Path $projectRoot 'build\windows\x64\firebase_cpp_sdk_windows_12.7.0.zip'
    if (Test-Path $localZip) {
        Write-Host "Copying Firebase SDK zip from local build cache..."
        Copy-Item $localZip $zipPath -Force
    } else {
        Write-Host "Downloading Firebase C++ SDK (~800 MB). This may take several minutes..."
        Invoke-WebRequest -Uri $url -OutFile $zipPath -UseBasicParsing
    }
}

Write-Host "Extracting Firebase C++ SDK..."
$extractRoot = Join-Path $cacheRoot 'firebase_extract_tmp'
if (Test-Path $extractRoot) { Remove-Item $extractRoot -Recurse -Force }
New-Item -ItemType Directory -Path $extractRoot -Force | Out-Null
Expand-Archive -Path $zipPath -DestinationPath $extractRoot -Force

$extractedSdk = Get-ChildItem $extractRoot -Directory | Where-Object { $_.Name -like 'firebase_cpp_sdk_windows*' } | Select-Object -First 1
if (-not $extractedSdk) {
    throw "Firebase SDK folder not found after extraction."
}

if (Test-Path $sdkDir) { Remove-Item $sdkDir -Recurse -Force }
Move-Item $extractedSdk.FullName $sdkDir
Remove-Item $extractRoot -Recurse -Force

if (-not (Test-SdkReady $sdkDir)) {
    throw "Firebase SDK extraction failed."
}

Write-Host "Done: $sdkDir"
