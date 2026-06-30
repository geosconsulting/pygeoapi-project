param (
    [Parameter(Mandatory=$false, Position=0)]
    [ValidateSet("start", "stop", "status", "restart")]
    [string]$Action = "start"
)

$JobNames = @("pg_tileserv_job", "pg_featureserv_job", "pygeoapi_job", "viewer_job")
$ScriptFiles = @{
    "pg_tileserv_job"     = ".\start_pgtileserv.ps1"
    "pg_featureserv_job"  = ".\start_pgfeatureserv.ps1"
    "pygeoapi_job"        = ".\start_pygeoapi.ps1"
    "viewer_job"          = ".\start_viewer.ps1"
}

function Start-Services {
    Write-Host "Starting background services..." -ForegroundColor Cyan
    foreach ($jobName in $JobNames) {
        $existing = Get-Job -Name $jobName -ErrorAction SilentlyContinue
        if ($existing) {
            if ($existing.State -eq "Running") {
                Write-Host "Job '$jobName' is already running." -ForegroundColor Yellow
                continue
            } else {
                Remove-Job -Name $jobName -Force
            }
        }
        $scriptPath = $ScriptFiles[$jobName]
        Write-Host "Starting job '$jobName' ($scriptPath)..." -ForegroundColor Green
        Start-Job -Name $jobName -FilePath $scriptPath > $null
    }
}

function Stop-Services {
    Write-Host "Stopping background services..." -ForegroundColor Cyan
    foreach ($jobName in $JobNames) {
        $job = Get-Job -Name $jobName -ErrorAction SilentlyContinue
        if ($job) {
            Write-Host "Stopping job '$jobName'..." -ForegroundColor Yellow
            Stop-Job -Name $jobName
            Remove-Job -Name $jobName -Force
        } else {
            Write-Host "Job '$jobName' not found or already stopped." -ForegroundColor DarkGray
        }
    }
}

function Get-ServicesStatus {
    $Ports = @{
        "pg_tileserv_job"    = "7800"
        "pg_featureserv_job" = "9000"
        "pygeoapi_job"       = "5000"
        "viewer_job"         = "8081"
    }

    Write-Host "`nService Jobs Status:" -ForegroundColor Cyan
    Write-Host "--------------------" -ForegroundColor Cyan
    foreach ($jobName in $JobNames) {
        $job = Get-Job -Name $jobName -ErrorAction SilentlyContinue
        $port = $Ports[$jobName]
        if ($job) {
            $color = if ($job.State -eq "Running") { "Green" } else { "Red" }
            Write-Host ("{0,-20} : {1,-7} (Port: {2})" -f $jobName, $job.State, $port) -ForegroundColor $color
        } else {
            Write-Host ("{0,-20} : Stopped / Not Running" -f $jobName) -ForegroundColor Red
        }
    }
    Write-Host ""
}

switch ($Action) {
    "start" {
        Start-Services
        Get-ServicesStatus
    }
    "stop" {
        Stop-Services
        Get-ServicesStatus
    }
    "status" {
        Get-ServicesStatus
    }
    "restart" {
        Stop-Services
        Start-Services
        Get-ServicesStatus
    }
}
