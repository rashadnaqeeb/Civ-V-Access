<#
.SYNOPSIS
    Launch Civ V with the dev server enabled for this one launch, and wait
    until it answers.

.DESCRIPTION
    Writes the dev server marker (tools/devserver/enable.ps1; muted unless
    -Speak), launches the game through Steam (steam://rungameid/8930), waits
    until a mod menu is up in the front end, and then removes the marker
    again, as the sibling mods' launchers do. The proxy reads the marker once
    at launch, so the running game keeps its dev server while the next launch,
    by the owner or anyone, starts without one. The marker is removed even
    when the wait fails or the script is interrupted.

    With -Wait ingame it then keeps waiting until a game has finished loading.
    Prints the final /state reply. Exit code: 0 reached, 1 timeout, 2 the game
    process died.

    The game goes through Steam rather than an exe started directly: Steam's
    DRM relaunches a directly started exe anyway, as whichever executable
    the Steam launch choice names (DX9, DX11 or Tablet), so pick the API in
    Steam's launch dialog or the game's properties, not here. The marker is
    only removed once Lua answers in the front end, so a DRM relaunch still
    finds it. The wait only counts the game as gone once a Civ process has
    appeared and then vanished, so a slow Steam start (a first-run install
    script behind UAC) is not mistaken for a crash.

    Starting the game starts Steam when it is not running. On the owner's
    VM that signs Steam out on their other machines, so only launch when the
    owner has asked for it. Deploy first (./deploy.ps1) when the mod changed;
    this script does not build or deploy.

    Quit afterwards with: py tools/devserver/civdev.py quit

.PARAMETER Wait
    menu (default): a mod menu is up in the front end. ingame: a game has
    finished loading (LoadScreenClose ran).

.PARAMETER Speak
    Leave speech audible; by default the game starts muted (mute=1).

.PARAMETER TimeoutSeconds
    How long to wait for each state. Default 240.
#>
[CmdletBinding()]
param(
    [ValidateSet('menu', 'ingame')]
    [string]$Wait = 'menu',
    [switch]$Speak,
    [int]$Port = 0,
    [int]$TimeoutSeconds = 240,
    [string]$GameDir
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
. (Join-Path $repoRoot 'tools\civ5-paths.ps1')
$game = Resolve-CivVInstallDir -ExplicitPath $GameDir
$enable = Join-Path $PSScriptRoot 'enable.ps1'
$client = Join-Path $PSScriptRoot 'civdev.py'

function Invoke-GameWait([string]$state) {
    $clientArgs = @($client)
    if ($Port -gt 0) { $clientArgs += @('--port', "$Port") }
    $clientArgs += @('gamewait', $state, '--timeout', "$TimeoutSeconds")
    & py @clientArgs
    return $LASTEXITCODE
}

$running = Get-Process -Name 'CivilizationV*' -ErrorAction SilentlyContinue
if ($running) {
    Write-Host "Civ V is already running (pid $($running[0].Id)); not starting another. Its dev server exists only if it was launched with the marker."
    exit (Invoke-GameWait $Wait)
}

$enableArgs = @{ GameDir = $game }
if (-not $Speak) { $enableArgs.Mute = $true }
if ($Port -gt 0) { $enableArgs.Port = $Port }

$code = 1
try {
    & $enable @enableArgs
    Write-Host "Launching Civ V through Steam"
    Start-Process 'steam://rungameid/8930' | Out-Null
    $code = Invoke-GameWait 'menu'
} finally {
    & $enable -Disable -GameDir $game
}

if ($code -eq 0 -and $Wait -eq 'ingame') {
    $code = Invoke-GameWait 'ingame'
}
exit $code
