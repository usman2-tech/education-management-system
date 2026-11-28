<#
.SYNOPSIS
    EMS Health Check Script - Verifies runtime health of all 4 EMS services.
.DESCRIPTION
    Tests TCP connectivity and HTTP response codes for:
    - PostgreSQL Database (default port 5433)
    - FastAPI AI Microservice (default port 8000)
    - NestJS Backend API (default port 4000)
    - Next.js Frontend Web (default port 3000)
#>

param(
    [int]$PgPort = $(if ($env:EMS_PG_PORT) { [int]$env:EMS_PG_PORT } else { 5433 }),
    [int]$ApiPort = $(if ($env:EMS_API_PORT) { [int]$env:EMS_API_PORT } else { 4000 }),
    [int]$WebPort = $(if ($env:EMS_WEB_PORT) { [int]$env:EMS_WEB_PORT } else { 3000 }),
    [int]$AiPort = $(if ($env:EMS_AI_PORT) { [int]$env:EMS_AI_PORT } else { 8000 })
)

$ErrorActionPreference = "Continue"

Write-Host "`n=================================================================" -ForegroundColor Cyan
Write-Host "   Educational Management System (EMS) - Health Verification     " -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

$services = @(
    @{ Name = "PostgreSQL Database"; Port = $PgPort; Url = $null; Type = "TCP" },
    @{ Name = "FastAPI AI Microservice"; Port = $AiPort; Url = "http://127.0.0.1:$AiPort/health"; Type = "HTTP" },
    @{ Name = "NestJS Backend API"; Port = $ApiPort; Url = "http://127.0.0.1:$ApiPort/api/v1/health"; Type = "HTTP" },
    @{ Name = "Next.js Frontend Web"; Port = $WebPort; Url = "http://127.0.0.1:$WebPort"; Type = "HTTP" }
)

$results = @()

foreach ($svc in $services) {
    $port = $svc.Port
    $name = $svc.Name
    $sw = [System.Diagnostics.Stopwatch]::StartNew()

    $conn = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue | Where-Object { $_.State -eq "Listen" }
    if (-not $conn) {
        $sw.Stop()
        $results += [PSCustomObject]@{
            Service = $name
            Port = $port
            PID = "-"
            Status = "DOWN"
            Latency = "-"
            Details = "Port not listening"
        }
        continue
    }

    $pidVal = $conn.OwningProcess[0]

    if ($svc.Type -eq "HTTP" -and $svc.Url) {
        try {
            $resp = Invoke-WebRequest -Uri $svc.Url -Method Get -TimeoutSec 15 -UseBasicParsing -ErrorAction Stop
            $sw.Stop()
            $results += [PSCustomObject]@{
                Service = $name
                Port = $port
                PID = $pidVal
                Status = "UP"
                Latency = "$($sw.ElapsedMilliseconds) ms"
                Details = "HTTP $($resp.StatusCode) OK"
            }
        } catch {
            $sw.Stop()
            $results += [PSCustomObject]@{
                Service = $name
                Port = $port
                PID = $pidVal
                Status = "ERROR"
                Latency = "$($sw.ElapsedMilliseconds) ms"
                Details = $_.Exception.Message
            }
        }
    } else {
        $sw.Stop()
        $results += [PSCustomObject]@{
            Service = $name
            Port = $port
            PID = $pidVal
            Status = "UP"
            Latency = "$($sw.ElapsedMilliseconds) ms"
            Details = "TCP listening"
        }
    }
}

$results | Format-Table -AutoSize

# Check safety of port 5432
$port5432 = Get-NetTCPConnection -LocalPort 5432 -ErrorAction SilentlyContinue | Where-Object { $_.State -eq "Listen" }
if ($port5432) {
    Write-Host "SAFETY NOTICE: Port 5432 is running independently (PID: $($port5432.OwningProcess[0])). Untouched by EMS." -ForegroundColor DarkCyan
}

Write-Host "=================================================================`n" -ForegroundColor Cyan
