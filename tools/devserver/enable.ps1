<#
.SYNOPSIS
    Turn the Civ V Access dev server on or off for the local game install.

.DESCRIPTION
    Writes (or, with -Disable, removes) CivVAccess_DevServer.enable next to
    the proxy DLL in the game install. The proxy reads it once at launch, so
    the change applies to the next game start. With the marker absent the
    dev server does not exist: no thread, no socket, no devserver Lua table.
    The marker never ships in a package and deploy.ps1 leaves it alone.

    See docs/llm-docs/dev-server.md.

.PARAMETER Disable
    Remove the marker.

.PARAMETER Mute
    Start every launch muted (marker line mute=1): mod speech and mod audio
    cues are silent from the first frame until /mute off or a physical key
    press. Without it the game starts audible and the first driving request
    mutes it.

.PARAMETER Port
    Listen port (marker line port=N). Default 8774.

.PARAMETER GameDir
    Game install directory; found through Steam when omitted (CIV5_DIR
    overrides).
#>
[CmdletBinding()]
param(
    [switch]$Disable,
    [switch]$Mute,
    [int]$Port = 0,
    [string]$GameDir
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
. (Join-Path $repoRoot 'tools\civ5-paths.ps1')

$game = Resolve-CivVInstallDir -ExplicitPath $GameDir
$marker = Join-Path $game 'CivVAccess_DevServer.enable'

if ($Disable) {
    if (Test-Path $marker) {
        Remove-Item $marker -Force
        Write-Host "Dev server disabled (removed $marker). Takes effect at the next launch."
    } else {
        Write-Host "Dev server already disabled (no marker at $marker)."
    }
    return
}

if (-not (Test-Path (Join-Path $game 'lua51_Win32.dll'))) {
    Write-Warning "No proxy DLL in $game; deploy the blind profile (./deploy.ps1) or the marker does nothing."
}

$lines = @('# Civ V Access dev server switch. Delete this file to turn the server off.')
if ($Port -gt 0) { $lines += "port=$Port" }
if ($Mute) { $lines += 'mute=1' }
Set-Content -Path $marker -Value $lines -Encoding ASCII
$shownPort = if ($Port -gt 0) { $Port } else { 8774 }
Write-Host "Dev server enabled at the next launch: 127.0.0.1:$shownPort$(if ($Mute) { ', starts muted' })."
Write-Host "Marker: $marker"
