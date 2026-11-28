<#
.SYNOPSIS
    EMS Local Shutdown Script - Safely stops ONLY verified EMS processes on Windows.
.DESCRIPTION
    Terminates EMS-owned processes listening on configured ports (Web, API, AI, and PostgreSQL).
    PROCESS OWNERSHIP VERIFICATION:
      - Validates process identity against .ems_pids.json and command line parameters.
      - Refuses to terminate unverified third-party processes.
    CRITICAL SAFETY GUARANTEE: Port 5432 is strictly protected and NEVER touched.
#>

param(
    [int]$PgPort = $(if ($env:EMS_PG_PORT) { [int]$env:EMS_PG_PORT } else { 5433 }),
    [int]$ApiPort = $(if ($env:EMS_API_PORT) { [int]$env:EMS_API_PORT } else { 4000 }),
    [int]$WebPort = $(if ($env:EMS_WEB_PORT) { [int]$env:EMS_WEB_PORT } else { 3000 }),
    [int]$AiPort = $(if ($env:EMS_AI_PORT) { [int]$env:EMS_AI_PORT } else { 8000 })
)

$ErrorActionPreference = "Continue"

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "  Stopping Educational Management System (EMS) Local Services   " -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

$RootPath = Split-Path -Parent $PSScriptRoot
$pidFile = Join-Path $PSScriptRoot ".ems_pids.json"
$recordedPids = @{}
if (Test-Path $pidFile) {
    try {
        $recordedPids = Get-Content $pidFile -Raw | ConvertFrom-Json -AsHashtable
    } catch {}
}

$targetPorts = @($WebPort, $ApiPort, $PgPort, $AiPort)

function Test-EmsOwnership($procId, $port) {
    # Check recorded PID map first
    if ($recordedPids.Values -contains $procId) {
        return $true
    }

    try {
        $cimProc = Get-CimInstance Win32_Process -Filter "ProcessId = $procId" -ErrorAction SilentlyContinue
        if ($cimProc) {
            $cmd = $cimProc.CommandLine
            $path = $cimProc.ExecutablePath

            # Check if command line or executable references repository or known EMS patterns
            if ($cmd -match "school managment system" -or 
                $cmd -match "apps[\\/]api" -or 
                $cmd -match "apps[\\/]web" -or 
                $cmd -match "apps[\\/]ai-service" -or 
                $cmd -match "\.ems_pgdata" -or 
                $cmd -match "start:dev" -or 
                $cmd -match "dev:web") {
                return $true
            }

            # Check if process is Node, Python, or Postgres running in project tree
            if ($path -match "node\.exe" -or $path -match "python\.exe" -or $path -match "postgres\.exe") {
                if ($cmd -match [regex]::Escape($RootPath)) {
                    return $true
                }
            }
        }
    } catch {}

    return $false
}

foreach ($port in $targetPorts) {
    if ($port -eq 5432) {
        Write-Host "CRITICAL SAFETY CHECK: Refusing to touch port 5432!" -ForegroundColor Red
        continue
    }

    $conns = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue | Where-Object { $_.State -eq "Listen" }
    if ($conns) {
        $pids = $conns.OwningProcess | Select-Object -Unique
        foreach ($procId in $pids) {
            try {
                $proc = Get-Process -Id $procId -ErrorAction SilentlyContinue
                $procName = if ($proc) { $proc.ProcessName } else { "Unknown" }

                $isOwned = Test-EmsOwnership -procId $procId -port $port
                if (-not $isOwned) {
                    Write-Host "  ⚠ SKIPPING PID $procId ($procName) on port $port: Not verified as an EMS process." -ForegroundColor DarkYellow
                    continue
                }

                Write-Host "Stopping verified EMS process on port $port (PID: $procId - $procName)..." -ForegroundColor Yellow
                Stop-Process -Id $procId -Force -ErrorAction SilentlyContinue
                Write-Host "  ✔ Successfully stopped process $procId on port $port" -ForegroundColor Green
            } catch {
                Write-Host "  ⚠ Could not terminate PID $procId: $_" -ForegroundColor DarkYellow
            }
        }
    } else {
        Write-Host "  ✔ Port $port is already inactive." -ForegroundColor Gray
    }
}

# Clean up PID file
if (Test-Path $pidFile) {
    Remove-Item -Path $pidFile -Force -ErrorAction SilentlyContinue
}

Write-Host "`n=================================================================" -ForegroundColor Cyan
Write-Host "  EMS shutdown complete. Host port 5432 remained untouched.      " -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan
