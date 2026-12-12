<#
.SYNOPSIS
  OneDrive and git safety check for the AetherSDR-Android folder.

.DESCRIPTION
  Run before each work session and before branch switches, merges or large edits.
  It only reads. It never deletes lock files, never stops OneDrive and never changes settings.

  Checks:
    1. OneDrive is running.
    2. Every file's OneDrive "Availability status" (File Explorer column) is settled.
    3. No cloud-only (online-only) files.
    4. No OneDrive conflict copies (name-COMPUTERNAME.ext).
    5. No git lock files, and whether a git process is running.
    6. No files locked by another process (recently changed files and .git\index by default; all with -Full).

  Exit code 0 means clear to proceed. 1 means something needs a look. Windows does not always
  report sync completion reliably, so when in doubt check the OneDrive tray icon.

.PARAMETER Path
  Folder to check. Defaults to the repo root (parent of this script's folder).

.PARAMETER Full
  Check every file for locks, not just ones changed in the last 24 hours.

.PARAMETER SkipStatus
  Skip the File Explorer availability column check (it is the slow part on big trees).
#>
[CmdletBinding()]
param(
    [string]$Path = (Split-Path -Parent $PSScriptRoot),
    [switch]$Full,
    [switch]$SkipStatus
)

$ErrorActionPreference = 'Stop'
$problems = [System.Collections.Generic.List[string]]::new()
$warnings = [System.Collections.Generic.List[string]]::new()

function Write-Section($text) { Write-Host "`n== $text" -ForegroundColor Cyan }

$Path = (Resolve-Path $Path).Path
Write-Host "Preflight for $Path"

# 1. OneDrive running
Write-Section 'OneDrive process'
$od = Get-Process OneDrive -ErrorAction SilentlyContinue
if ($od) { Write-Host "OneDrive is running (pid $($od.Id -join ', '))." }
else { $warnings.Add('OneDrive is not running, so nothing is syncing. Changes will sync when it starts.') }

$files = Get-ChildItem -LiteralPath $Path -File -Recurse -Force -ErrorAction SilentlyContinue

# 2. Availability status column (Garrett's check, with a guard for the column number)
if (-not $SkipStatus) {
    Write-Section 'OneDrive availability status'
    $shell = New-Object -ComObject Shell.Application
    $rootNs = $shell.Namespace($Path)
    $col = 303
    if ($rootNs.GetDetailsOf($null, $col) -ne 'Availability status') {
        $col = -1
        for ($i = 0; $i -lt 400; $i++) {
            if ($rootNs.GetDetailsOf($null, $i) -eq 'Availability status') { $col = $i; break }
        }
    }
    if ($col -lt 0) {
        $warnings.Add('Could not find the "Availability status" column on this Windows build. Sync state not confirmed: check the OneDrive tray icon.')
    }
    else {
        $nsCache = @{}
        $inProgress = foreach ($f in $files) {
            $dir = $f.DirectoryName
            if (-not $nsCache.ContainsKey($dir)) { $nsCache[$dir] = $shell.Namespace($dir) }
            $ns = $nsCache[$dir]
            $item = $ns.ParseName($f.Name)
            $status = if ($item) { $ns.GetDetailsOf($item, $col) } else { '' }
            if ($status -match 'Sync|Pending|Downloading|Uploading' -or [string]::IsNullOrWhiteSpace($status)) {
                [PSCustomObject]@{ FileName = $f.Name; Status = $status; FullPath = $f.FullName }
            }
        }
        $inProgress = @($inProgress)
        if ($inProgress.Count -eq 0) {
            Write-Host "All $($files.Count) files are synced or available online (column $col)." -ForegroundColor Green
        }
        else {
            $problems.Add("$($inProgress.Count) file(s) are still syncing or have an unconfirmed status.")
            $inProgress | Select-Object -First 25 | Format-Table FileName, Status, FullPath -AutoSize | Out-Host
            if ($inProgress.Count -gt 25) { Write-Host "... and $($inProgress.Count - 25) more." }
        }
    }
}

# 3. Cloud-only files (FILE_ATTRIBUTE_RECALL_ON_DATA_ACCESS 0x400000, RECALL_ON_OPEN 0x40000, OFFLINE)
Write-Section 'Cloud-only files'
$cloudOnly = @($files | Where-Object {
    $a = [int]$_.Attributes
    ($a -band 0x400000) -or ($a -band 0x40000) -or ($a -band [int][IO.FileAttributes]::Offline)
})
if ($cloudOnly.Count -eq 0) { Write-Host 'None.' -ForegroundColor Green }
else {
    $problems.Add("$($cloudOnly.Count) cloud-only file(s). Right-click the folder in Explorer and choose 'Always keep on this device'.")
    $cloudOnly | Select-Object -First 25 -ExpandProperty FullName | Out-Host
}

# 4. Conflict copies
Write-Section 'OneDrive conflict copies'
$pc = [regex]::Escape($env:COMPUTERNAME)
$conflicts = @($files | Where-Object { $_.BaseName -match "-$pc(-\d+)?$" })
if ($conflicts.Count -eq 0) { Write-Host 'None.' -ForegroundColor Green }
else {
    $problems.Add("$($conflicts.Count) conflict copy file(s). Compare each with its original before deleting anything.")
    $conflicts | Select-Object -ExpandProperty FullName | Out-Host
}

# 5. Git lock files
Write-Section 'Git lock files'
$gitDir = Join-Path $Path '.git'
if (Test-Path $gitDir) {
    $locks = @(Get-ChildItem -LiteralPath $gitDir -Recurse -Force -Filter '*.lock' -ErrorAction SilentlyContinue)
    $gitProcs = @(Get-Process git, git-remote-https, gh -ErrorAction SilentlyContinue)
    if ($locks.Count -eq 0) { Write-Host 'None.' -ForegroundColor Green }
    elseif ($gitProcs.Count -gt 0) {
        $problems.Add("$($locks.Count) git lock file(s) and a git process is running. Wait for it to finish. Do not delete the locks.")
        $locks | Select-Object -ExpandProperty FullName | Out-Host
    }
    else {
        $problems.Add("$($locks.Count) stale git lock file(s) with no git process running. Ask Garrett before removing them.")
        $locks | Select-Object -ExpandProperty FullName | Out-Host
    }
}
else { Write-Host 'Not a git repo yet.' }

# 6. Files locked by another process
Write-Section 'Locked files'
$cutoff = (Get-Date).AddHours(-24)
$toCheck = if ($Full) { $files } else { $files | Where-Object { $_.LastWriteTime -gt $cutoff } }
$idx = Join-Path $gitDir 'index'
if ((Test-Path $idx) -and -not $Full) { $toCheck = @($toCheck) + @(Get-Item -LiteralPath $idx -Force) }
$locked = foreach ($f in @($toCheck)) {
    $a = [int]$f.Attributes
    if (($a -band 0x400000) -or ($a -band 0x40000)) { continue }  # opening would download it
    try {
        $s = [IO.File]::Open($f.FullName, 'Open', 'Read', 'ReadWrite')
        $s.Close()
    }
    catch [System.IO.IOException] { $f.FullName }
    catch { }
}
$locked = @($locked)
if ($locked.Count -eq 0) { Write-Host "None ($(@($toCheck).Count) checked)." -ForegroundColor Green }
else {
    $problems.Add("$($locked.Count) file(s) locked by another process.")
    $locked | Out-Host
}

# Summary
Write-Section 'Result'
foreach ($w in $warnings) { Write-Host "WARNING: $w" -ForegroundColor Yellow }
if ($problems.Count -eq 0) {
    Write-Host 'Clear to proceed.' -ForegroundColor Green
    exit 0
}
foreach ($p in $problems) { Write-Host "PROBLEM: $p" -ForegroundColor Red }
Write-Host 'Stop and sort these out (or ask Garrett) before continuing.' -ForegroundColor Red
exit 1
