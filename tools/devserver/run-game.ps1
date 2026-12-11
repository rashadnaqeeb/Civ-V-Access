<#
.SYNOPSIS
    Launch Civ V with the dev server enabled and wait until it answers.

.DESCRIPTION
    Enables the dev server (tools/devserver/enable.ps1; muted unless -Speak),
    launches the game through Steam (steam://rungameid/8930), then blocks
    until the requested state is
    reached through tools/devserver/civdev.py gamewait. Prints the final
    /health or /state reply. Exit code: 0 reached, 1 timeout, 2 the game
    process died.

    The game goes through Steam rather than an exe started directly: Steam's
    DRM relaunches a directly started exe anyway, as whichever executable
    the Steam launch choice names (DX9, DX11 or Tablet), so pick the API in
    Steam's launch dialog or the game's properties, not here. The wait only
    counts the game as gone once a Civ process has appeared and then
    vanished, so a slow Steam start (a first-run install script behind UAC)
    is not mistaken for a crash.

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

.PARAMETER TimeoutSeconds
    How long to wait for the state. Default 240.
#>
[CmdletBinding()]
param(
    [ValidateSet('health', 'menu', 'ingame')]
    [string]$Wait = 'health',
    [switch]$Speak,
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
    Write-Host "Launching Civ V through Steam"
    Start-Process 'steam://rungameid/8930' | Out-Null
}

$client = Join-Path $PSScriptRoot 'civdev.py'
$clientArgs = @($client)
if ($Port -gt 0) { $clientArgs += @('--port', "$Port") }
$clientArgs += @('gamewait', $Wait, '--timeout', "$TimeoutSeconds")
& py @clientArgs
exit $LASTEXITCODE
