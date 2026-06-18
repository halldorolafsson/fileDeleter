<#
.SYNOPSIS
    Sletter filer permanent fra disk basert på konfigurasjon i config.json.

.DESCRIPTION
    Leser lokasjoner, filtyper, alder og rekursiv-innstilling fra config.json.
    Filer som matcher kriteriene slettes permanent. Alt logges til angitt loggfil.

.EXAMPLE
    .\FileDeleter.ps1
    .\FileDeleter.ps1 -ConfigPath "C:\annen\sti\config.json"
    .\FileDeleter.ps1 -WhatIf
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$ConfigPath
)

if (-not $ConfigPath) {
    $scriptDir = if ($PSScriptRoot) { $PSScriptRoot } elseif ($MyInvocation.MyCommand.Path) { Split-Path -Parent $MyInvocation.MyCommand.Path } else { $PWD.Path }
    $ConfigPath = Join-Path $scriptDir "config.json"
}

function Write-Log {
    param(
        [string]$Message,
        [string]$LogFile,
        [ValidateSet("INFO", "WARN", "ERROR")]
        [string]$Level = "INFO"
    )

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] [$Level] $Message"

    Write-Host $logEntry

    if ($LogFile) {
        $logDir = Split-Path -Path $LogFile -Parent
        if (-not (Test-Path $logDir)) {
            New-Item -ItemType Directory -Path $logDir -Force | Out-Null
        }
        $logEntry | Out-File -FilePath $LogFile -Append -Encoding UTF8
    }
}

# Valider at konfigurasjonsfilen finnes
if (-not (Test-Path $ConfigPath)) {
    Write-Error "Konfigurasjonsfil ikke funnet: $ConfigPath"
    exit 1
}

# Les konfigurasjon
try {
    $config = Get-Content -Path $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
}
catch {
    Write-Error "Kunne ikke lese konfigurasjonsfil: $_"
    exit 1
}

$logFile = $config.logFile
$totalDeleted = 0
$totalFailed = 0
$totalSizeBytes = 0

Write-Log -Message "=== Filsletting startet ===" -LogFile $logFile
Write-Log -Message "Konfigurasjon: $ConfigPath" -LogFile $logFile

foreach ($location in $config.locations) {
    $path = $location.path
    $fileTypes = $location.fileTypes
    $olderThanDays = $location.olderThanDays
    $recursive = $location.recursive

    Write-Log -Message "Behandler lokasjon: $path" -LogFile $logFile
    Write-Log -Message "  Filtyper: $($fileTypes -join ', ') | Eldre enn: $olderThanDays dager | Rekursiv: $recursive" -LogFile $logFile

    if (-not (Test-Path $path)) {
        Write-Log -Message "Lokasjon finnes ikke, hopper over: $path" -LogFile $logFile -Level "WARN"
        continue
    }

    $cutoffDate = (Get-Date).AddDays(-$olderThanDays)
    $locationDeleted = 0
    $locationFailed = 0

    foreach ($fileType in $fileTypes) {
        $params = @{
            Path   = $path
            Filter = $fileType
            File   = $true
        }

        if ($recursive) {
            $params.Recurse = $true
        }

        $files = Get-ChildItem @params -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTime -lt $cutoffDate }

        foreach ($file in $files) {
            try {
                $fileSize = $file.Length
                if ($PSCmdlet.ShouldProcess($file.FullName, "Slett fil ($([math]::Round($fileSize / 1KB, 1)) KB)")) {
                    Remove-Item -Path $file.FullName -Force -ErrorAction Stop
                    Write-Log -Message "  Slettet: $($file.FullName) ($('{0:N1}' -f ($fileSize / 1KB)) KB, sist endret: $($file.LastWriteTime.ToString('yyyy-MM-dd')))" -LogFile $logFile
                    $locationDeleted++
                    $totalSizeBytes += $fileSize
                }
            }
            catch {
                Write-Log -Message "  Feil ved sletting: $($file.FullName) - $_" -LogFile $logFile -Level "ERROR"
                $locationFailed++
            }
        }
    }

    $totalDeleted += $locationDeleted
    $totalFailed += $locationFailed
    Write-Log -Message "  Lokasjon ferdig: $locationDeleted slettet, $locationFailed feilet" -LogFile $logFile
}

$totalSizeMB = [math]::Round($totalSizeBytes / 1MB, 2)
Write-Log -Message "=== Filsletting fullført ===" -LogFile $logFile
Write-Log -Message "Totalt: $totalDeleted filer slettet ($totalSizeMB MB frigjort), $totalFailed feilet" -LogFile $logFile

<#
.SYNOPSIS
    Sletter filer permanent fra disk basert på konfigurasjon i config.json.

.DESCRIPTION
    Leser lokasjoner, filtyper, alder og rekursiv-innstilling fra config.json.
    Filer som matcher kriteriene slettes permanent. Alt logges til angitt loggfil.

.EXAMPLE
    .\FileDeleter.ps1
    .\FileDeleter.ps1 -ConfigPath "C:\annen\sti\config.json"
    .\FileDeleter.ps1 -WhatIf
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$ConfigPath
)

if (-not $ConfigPath) {
    $scriptDir = if ($PSScriptRoot) { $PSScriptRoot } elseif ($MyInvocation.MyCommand.Path) { Split-Path -Parent $MyInvocation.MyCommand.Path } else { $PWD.Path }
    $ConfigPath = Join-Path $scriptDir "config.json"
}

function Write-Log {
    param(
        [string]$Message,
        [string]$LogFile,
        [ValidateSet("INFO", "WARN", "ERROR")]
        [string]$Level = "INFO"
    )

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] [$Level] $Message"

    Write-Host $logEntry

    if ($LogFile) {
        $logDir = Split-Path -Path $LogFile -Parent
        if (-not (Test-Path $logDir)) {
            New-Item -ItemType Directory -Path $logDir -Force | Out-Null
        }
        $logEntry | Out-File -FilePath $LogFile -Append -Encoding UTF8
    }
}

# Valider at konfigurasjonsfilen finnes
if (-not (Test-Path $ConfigPath)) {
    Write-Error "Konfigurasjonsfil ikke funnet: $ConfigPath"
    exit 1
}

# Les konfigurasjon
try {
    $config = Get-Content -Path $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
}
catch {
    Write-Error "Kunne ikke lese konfigurasjonsfil: $_"
    exit 1
}

$logFile = $config.logFile
$totalDeleted = 0
$totalFailed = 0
$totalSizeBytes = 0

Write-Log -Message "=== Filsletting startet ===" -LogFile $logFile
Write-Log -Message "Konfigurasjon: $ConfigPath" -LogFile $logFile

foreach ($location in $config.locations) {
    $path = $location.path
    $fileTypes = $location.fileTypes
    $olderThanDays = $location.olderThanDays
    $recursive = $location.recursive

    Write-Log -Message "Behandler lokasjon: $path" -LogFile $logFile
    Write-Log -Message "  Filtyper: $($fileTypes -join ', ') | Eldre enn: $olderThanDays dager | Rekursiv: $recursive" -LogFile $logFile

    if (-not (Test-Path $path)) {
        Write-Log -Message "Lokasjon finnes ikke, hopper over: $path" -LogFile $logFile -Level "WARN"
        continue
    }

    $cutoffDate = (Get-Date).AddDays(-$olderThanDays)
    $locationDeleted = 0
    $locationFailed = 0

    foreach ($fileType in $fileTypes) {
        $params = @{
            Path   = $path
            Filter = $fileType
            File   = $true
        }

        if ($recursive) {
            $params.Recurse = $true
        }

        $files = Get-ChildItem @params -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTime -lt $cutoffDate }

        foreach ($file in $files) {
            try {
                $fileSize = $file.Length
                if ($PSCmdlet.ShouldProcess($file.FullName, "Slett fil ($([math]::Round($fileSize / 1KB, 1)) KB)")) {
                    Remove-Item -Path $file.FullName -Force -ErrorAction Stop
                    Write-Log -Message "  Slettet: $($file.FullName) ($('{0:N1}' -f ($fileSize / 1KB)) KB, sist endret: $($file.LastWriteTime.ToString('yyyy-MM-dd')))" -LogFile $logFile
                    $locationDeleted++
                    $totalSizeBytes += $fileSize
                }
            }
            catch {
                Write-Log -Message "  Feil ved sletting: $($file.FullName) - $_" -LogFile $logFile -Level "ERROR"
                $locationFailed++
            }
        }
    }

    $totalDeleted += $locationDeleted
    $totalFailed += $locationFailed
    Write-Log -Message "  Lokasjon ferdig: $locationDeleted slettet, $locationFailed feilet" -LogFile $logFile
}

$totalSizeMB = [math]::Round($totalSizeBytes / 1MB, 2)
Write-Log -Message "=== Filsletting fullført ===" -LogFile $logFile
Write-Log -Message "Totalt: $totalDeleted filer slettet ($totalSizeMB MB frigjort), $totalFailed feilet" -LogFile $logFile
