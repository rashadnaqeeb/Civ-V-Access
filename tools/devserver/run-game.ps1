<#
.SYNOPSIS
    Launch Civ V with the dev server enabled and wait until it answers.

.DESCRIPTION
    Enables the dev server (tools/devserver/enable.ps1; muted unless -Speak),
    starts the game executable, then blocks until the requested state is
    reached through tools/devserver/civdev.py gamewait. Prints the final
    /health or /state reply. Exit code: 0 reached, 1 timeout, 2 the game
    process died.

    Starting the game starts Steam when it is not running. On the owner's
    VM that signs Steam out on their other machines, so only launch when the
    owner has asked for it. Deploy first (./deploy.ps1) when the mod changed;
    this script does not build or deploy.

    Quit afterwards with: py tools/devserver/civdev.py quit

.PARAMETER Wait
    health (default): the dev server answers. menu: a mod menu is up in the
    front end. ingame: a game has finished loading (LoadScreenClose ran).

.PARAMETER Speak
    Leave speech audible; by default the game starts muted (mute=1).

.PARAMETER Exe
    Game executable in the install folder. Default CivilizationV_DX11.exe.

.PARAMETER TimeoutSeconds
    How long to wait for the state. Default 240.
#>
[CmdletBinding()]
param(
    [ValidateSet('health', 'menu', 'ingame')]
    [string]$Wait = 'health',
    [switch]$Speak,
    [string]$Exe = 'CivilizationV_DX11.exe',
    [int]$Port = 0,
    [int]$TimeoutSeconds = 240,
    [string]$GameDir
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
. (Join-Path $repoRoot 'tools\civ5-paths.ps1')
$game = Resolve-CivVInstallDir -ExplicitPath $GameDir

$enableArgs = @{ GameDir = $game }
if (-not $Speak) { $enableArgs.Mute = $true }
if ($Port -gt 0) { $enableArgs.Port = $Port }
& (Join-Path $PSScriptRoot 'enable.ps1') @enableArgs

$running = Get-Process -Name 'CivilizationV*' -ErrorAction SilentlyContinue
if ($running) {
    Write-Host "Civ V is already running (pid $($running[0].Id)); not starting another. The marker only applies at launch."
} else {
    $exePath = Join-Path $game $Exe
    if (-not (Test-Path $exePath)) { throw "No $Exe in $game" }
    Write-Host "Starting $exePath"
    Start-Process -FilePath $exePath -WorkingDirectory $game | Out-Null
}

$client = Join-Path $PSScriptRoot 'civdev.py'
$clientArgs = @($client)
if ($Port -gt 0) { $clientArgs += @('--port', "$Port") }
$clientArgs += @('gamewait', $Wait, '--timeout', "$TimeoutSeconds")
& py @clientArgs
exit $LASTEXITCODE
