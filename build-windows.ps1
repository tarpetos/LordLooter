param (
    [string]$BANNERLORD_DIR = $env:BANNERLORD_DIR
)

$ErrorActionPreference = "Stop"
$ROOT_DIR = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $ROOT_DIR

if ([string]::IsNullOrWhiteSpace($BANNERLORD_DIR)) {
    Write-Error "Error: BANNERLORD_DIR environment variable is not set."
    Write-Host "Usage: .\build-windows.ps1 -BANNERLORD_DIR `"C:\path\to\game`""
    exit 1
}

$HARMONY_VERSION = "2.2.2"
$HARMONY_DIR = Join-Path $ROOT_DIR ".build-tools\harmony"
$HARMONY_DLL = Join-Path $HARMONY_DIR "0Harmony.dll"

if (-not (Test-Path $HARMONY_DLL)) {
    Write-Host "Downloading Harmony v$HARMONY_VERSION for build..."
    New-Item -ItemType Directory -Force -Path $HARMONY_DIR | Out-Null
    Invoke-WebRequest -Uri "https://www.nuget.org/api/v2/package/Lib.Harmony/$HARMONY_VERSION" -OutFile "$HARMONY_DIR\harmony.zip"
    Expand-Archive -Path "$HARMONY_DIR\harmony.zip" -DestinationPath $HARMONY_DIR -Force
    Move-Item -Path "$HARMONY_DIR\lib\net472\0Harmony.dll" -Destination $HARMONY_DLL -Force
    Remove-Item -Path "$HARMONY_DIR\lib", "$HARMONY_DIR\harmony.zip" -Recurse -Force
}

$LordCaptorDir = Join-Path $ROOT_DIR ".build-tools\lordcaptor"
$LordCaptorDll = Join-Path $LordCaptorDir "LordCaptor.dll"

if (-not (Test-Path $LordCaptorDll)) {
    Write-Host "Downloading and building LordCaptor from GitHub..."
    New-Item -ItemType Directory -Force -Path $LordCaptorDir | Out-Null
    
    $TmpRepo = Join-Path $env:TEMP "lordcaptor_src_$([guid]::NewGuid().ToString().Substring(0,8))"
    git clone "https://github.com/tarpetos/LordCaptor.git" $TmpRepo
    
    Push-Location $TmpRepo
    .\build-windows.ps1 -BannerlordDir $BANNERLORD_DIR
    Pop-Location
    
    Copy-Item -Path (Join-Path $TmpRepo "dist\LordCaptor\bin\Win64_Shipping_Client\LordCaptor.dll") -Destination $LordCaptorDll -Force
    Remove-Item -Path $TmpRepo -Recurse -Force
}

$BUILD_TOOL = "msbuild"
if (-not (Get-Command msbuild -ErrorAction SilentlyContinue)) {
    Write-Error "Error: msbuild not found in PATH. Please run this script from a Developer Command Prompt."
    exit 1
}

& $BUILD_TOOL LordLooter.csproj /t:Rebuild /p:Configuration=Release "/p:BannerlordInstallDir=$BANNERLORD_DIR"

if ($LASTEXITCODE -ne 0) {
    Write-Error "Build failed."
    exit $LASTEXITCODE
}

if (Test-Path "dist") { Remove-Item -Recurse -Force "dist" }
New-Item -ItemType Directory -Force -Path "dist\LordCaptorExecutionLoot\bin\Win64_Shipping_Client" | Out-Null
New-Item -ItemType Directory -Force -Path "dist\LordCaptorExecutionLoot\ModuleData" | Out-Null
Copy-Item "bin\Release\LordCaptorExecutionLoot.dll" "dist\LordCaptorExecutionLoot\bin\Win64_Shipping_Client\" -Force

Copy-Item "SubModule.xml" "dist\LordCaptorExecutionLoot\" -Force
if (Test-Path "ModuleData") {
    Copy-Item "ModuleData\*" "dist\LordCaptorExecutionLoot\ModuleData\" -Recurse -Force
}

Write-Host "Built self-contained dist\LordCaptorExecutionLoot" -ForegroundColor Green
