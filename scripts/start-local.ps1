<#
.SYNOPSIS
    EMS Local Startup Script - Safely starts all 4 EMS services on Windows.
.DESCRIPTION
    Starts the local PostgreSQL instance (default port 5433), FastAPI AI microservice
    (default port 8000), NestJS API (default port 4000), and Next.js Frontend (default port 3000).
    SAFETY GUARANTEE: Port 5432 is NEVER touched or modified.
.PARAMETER PgPort
    PostgreSQL port (Default: 5433 or $env:EMS_PG_PORT).
.PARAMETER ApiPort
    NestJS API port (Default: 4000 or $env:EMS_API_PORT).
.PARAMETER WebPort
    Next.js Web port (Default: 3000 or $env:EMS_WEB_PORT).
.PARAMETER AiPort
    FastAPI AI microservice port (Default: 8000 or $env:EMS_AI_PORT).
#>

param(
    [int]$PgPort = $(if ($env:EMS_PG_PORT) { [int]$env:EMS_PG_PORT } else { 5433 }),
    [int]$ApiPort = $(if ($env:EMS_API_PORT) { [int]$env:EMS_API_PORT } else { 4000 }),
    [int]$WebPort = $(if ($env:EMS_WEB_PORT) { [int]$env:EMS_WEB_PORT } else { 3000 }),
    [int]$AiPort = $(if ($env:EMS_AI_PORT) { [int]$env:EMS_AI_PORT } else { 8000 })
)

$ErrorActionPreference = "Stop"

if ($PgPort -eq 5432) {
    Write-Error "SAFETY LOCKOUT: Port 5432 is reserved for host system databases. Refusing to run EMS on 5432."
}

$RootPath = Split-Path -Parent $PSScriptRoot
Set-Location $RootPath

$pidFile = Join-Path $PSScriptRoot ".ems_pids.json"
$pidMap = @{}
if (Test-Path $pidFile) {
    try {
        $pidMap = Get-Content $pidFile -Raw | ConvertFrom-Json -AsHashtable
    } catch {}
}

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "  Starting Educational Management System (EMS) Local Stack       " -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "  Project Root: $RootPath" -ForegroundColor DarkGray
Write-Host "  Target Ports: PG=$PgPort | AI=$AiPort | API=$ApiPort | WEB=$WebPort`n" -ForegroundColor DarkGray

# 1. Start PostgreSQL on dedicated port
Write-Host "[1/4] Verifying PostgreSQL on port $PgPort..." -ForegroundColor Yellow
$pgConn = Get-NetTCPConnection -LocalPort $PgPort -ErrorAction SilentlyContinue | Where-Object { $_.State -eq "Listen" }
if ($pgConn) {
    $existingPid = $pgConn.OwningProcess[0]
    $pidMap["postgres"] = $existingPid
    Write-Host "  [OK] PostgreSQL is already listening on port $PgPort (PID: $existingPid)" -ForegroundColor Green
} else {
    $pgCmd = Get-Command postgres.exe -ErrorAction SilentlyContinue
    $pgExe = if ($env:PG_EXE) { 
        $env:PG_EXE 
    } elseif (Test-Path "C:\Program Files\PostgreSQL\18\bin\postgres.exe") { 
        "C:\Program Files\PostgreSQL\18\bin\postgres.exe" 
    } elseif (Test-Path "C:\Program Files\PostgreSQL\16\bin\postgres.exe") { 
        "C:\Program Files\PostgreSQL\16\bin\postgres.exe" 
    } elseif ($pgCmd) { 
        $pgCmd.Source 
    } else {
        $null
    }

    $userProfileData = Join-Path $env:USERPROFILE ".ems_pgdata"
    $localRepoData = Join-Path $RootPath "infrastructure\postgres\data"
    $pgData = if ($env:PG_DATA) { 
        $env:PG_DATA 
    } elseif (Test-Path $userProfileData) { 
        $userProfileData 
    } elseif (Test-Path $localRepoData) {
        $localRepoData
    } else {
        $userProfileData
    }

    if (-not $pgExe -or -not (Test-Path $pgExe)) {
        Write-Error "PostgreSQL executable not found! Set `$env:PG_EXE or install PostgreSQL."
    }
    if (-not (Test-Path $pgData)) {
        Write-Error "Database cluster directory not found at '$pgData'! Set `$env:PG_DATA or initialize cluster."
    }
    Write-Host "  Starting PostgreSQL on port $PgPort using '$pgData'..." -ForegroundColor Yellow
    $pgProc = Start-Process -FilePath $pgExe -ArgumentList "-D `"$pgData`" -p $PgPort" -WindowStyle Hidden -PassThru
    $pidMap["postgres"] = $pgProc.Id
    Start-Sleep -Seconds 3
    Write-Host "  [OK] PostgreSQL started on port $PgPort (PID: $($pgProc.Id))" -ForegroundColor Green
}

# 2. Start FastAPI AI Microservice
Write-Host "`n[2/4] Verifying FastAPI AI Service on port $AiPort..." -ForegroundColor Yellow
$aiConn = Get-NetTCPConnection -LocalPort $AiPort -ErrorAction SilentlyContinue | Where-Object { $_.State -eq "Listen" }
if ($aiConn) {
    $existingPid = $aiConn.OwningProcess[0]
    $pidMap["ai"] = $existingPid
    Write-Host "  [OK] FastAPI AI Service is already listening on port $AiPort (PID: $existingPid)" -ForegroundColor Green
} else {
    $aiVenv310 = Join-Path $RootPath "apps\ai-service\.venv310\Scripts\python.exe"
    $aiVenvDefault = Join-Path $RootPath "apps\ai-service\.venv\Scripts\python.exe"
    $pyCmd = Get-Command python.exe -ErrorAction SilentlyContinue
    $sysPython = if ($pyCmd) { $pyCmd.Source } else { $null }

    $aiVenv = if ($env:AI_PYTHON) {
        $env:AI_PYTHON
    } elseif (Test-Path $aiVenv310) {
        $aiVenv310
    } elseif (Test-Path $aiVenvDefault) {
        $aiVenvDefault
    } elseif ($sysPython) {
        $sysPython
    } else {
        $null
    }

    $aiDir = Join-Path $RootPath "apps\ai-service"
    if (-not $aiVenv -or -not (Test-Path $aiVenv)) {
        Write-Error "Python executable not found! Set `$env:AI_PYTHON or create apps/ai-service/.venv."
    }
    Write-Host "  Starting FastAPI AI Service on port $AiPort..." -ForegroundColor Yellow
    $aiProc = Start-Process -FilePath $aiVenv -ArgumentList "-m uvicorn src.main:app --host 127.0.0.1 --port $AiPort" -WorkingDirectory $aiDir -WindowStyle Hidden -PassThru
    $pidMap["ai"] = $aiProc.Id
    Start-Sleep -Seconds 3
    Write-Host "  [OK] FastAPI AI Service started on port $AiPort (PID: $($aiProc.Id))" -ForegroundColor Green
}

# 3. Start NestJS Backend API
Write-Host "`n[3/4] Verifying NestJS API on port $ApiPort..." -ForegroundColor Yellow
$apiConn = Get-NetTCPConnection -LocalPort $ApiPort -ErrorAction SilentlyContinue | Where-Object { $_.State -eq "Listen" }
if ($apiConn) {
    $existingPid = $apiConn.OwningProcess[0]
    $pidMap["api"] = $existingPid
    Write-Host "  [OK] NestJS API is already listening on port $ApiPort (PID: $existingPid)" -ForegroundColor Green
} else {
    Write-Host "  Starting NestJS API on port $ApiPort..." -ForegroundColor Yellow
    $apiProc = Start-Process -FilePath "cmd.exe" -ArgumentList "/c npm run start:dev --workspace=apps/api" -WorkingDirectory $RootPath -WindowStyle Hidden -PassThru
    $pidMap["api"] = $apiProc.Id
    Start-Sleep -Seconds 5
    Write-Host "  [OK] NestJS API startup initiated on port $ApiPort (PID: $($apiProc.Id))" -ForegroundColor Green
}

# 4. Start Next.js Frontend
Write-Host "`n[4/4] Verifying Next.js Web on port $WebPort..." -ForegroundColor Yellow
$webConn = Get-NetTCPConnection -LocalPort $WebPort -ErrorAction SilentlyContinue | Where-Object { $_.State -eq "Listen" }
if ($webConn) {
    $existingPid = $webConn.OwningProcess[0]
    $pidMap["web"] = $existingPid
    Write-Host "  [OK] Next.js Frontend is already listening on port $WebPort (PID: $existingPid)" -ForegroundColor Green
} else {
    Write-Host "  Starting Next.js Frontend on port $WebPort..." -ForegroundColor Yellow
    $webProc = Start-Process -FilePath "cmd.exe" -ArgumentList "/c npm run dev:web" -WorkingDirectory $RootPath -WindowStyle Hidden -PassThru
    $pidMap["web"] = $webProc.Id
    Start-Sleep -Seconds 5
    Write-Host "  [OK] Next.js Frontend startup initiated on port $WebPort (PID: $($webProc.Id))" -ForegroundColor Green
}

# Persist PID map for verified shutdown
try {
    $pidMap | ConvertTo-Json | Out-File -FilePath $pidFile -Encoding UTF8 -Force
} catch {}

Write-Host "`n=================================================================" -ForegroundColor Cyan
Write-Host "  All services initialized! Run .\scripts\check-health.ps1 to verify." -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan
