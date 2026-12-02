# Pre-compiles the shaders and graphics programs so the game does not stall on first sight of them.
#   scripts\precompile-nvidia.ps1 -Exe "<your game folder>\<the title's .exe>"
#   scripts\precompile-nvidia.ps1 -Exe "..." -Everything     also every program the title ever made
#   scripts\precompile-nvidia.ps1 -Exe "..." -SkipShaders     only the graphics-program steps
#
# WARNING
#  - This takes long: the shader step a few minutes; the graphics programs that earlier runs used and
#    the compute programs, tens of minutes (about 6 minutes on a 12-thread desktop after the first
#    runs, much longer from nothing); -Everything is tens of thousands of programs and takes HOURS.
#  - It uses most of your processor cores and a lot of memory (several game-sized processes at once):
#    close the game and other heavy programs, and do not use the PC meanwhile. With little free
#    memory Windows can run out of it (the game itself needs about 22 GB).
#  - The graphics driver's shader cache on disk grows (many GB with -Everything): check the free space.
#  - Build the release program first (README.md, "Build and run"). Run from a normal window, not as
#    administrator (the driver then keeps its shader cache elsewhere).
#  - Run it again after you rebuild, update this fork (translator changes) or update the graphics
#    driver. It is safe to stop (Ctrl+C) and run again: it goes on where it was.
#  - It does not touch your game files or your saves.
param(
    [Parameter(Mandatory)][string]$Exe,
    [switch]$Everything,
    [switch]$SkipShaders
)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$victory = Join-Path $repo 'target\release\victory.exe'
if (-not (Test-Path -LiteralPath $victory)) { Write-Host "No $victory. Build it first (README.md, `"Build and run`")."; exit 1 }
if (-not (Test-Path -LiteralPath $Exe)) { Write-Host "No $Exe."; exit 1 }
if (Get-Process victory -ErrorAction SilentlyContinue) { Write-Host 'Close the game first.'; exit 1 }
$game = Split-Path -Parent (Resolve-Path -LiteralPath $Exe).Path
if ($Everything) {
    Write-Host 'WARNING: -Everything takes hours, uses most of your processor and memory, and fills the driver shader cache with many GB.'
    $answer = Read-Host 'Type yes to go on'
    if ($answer -ne 'yes') { exit 0 }
}
$watch = [Diagnostics.Stopwatch]::StartNew()
if (-not $SkipShaders) {
    Write-Host '1/2 translating every shader (a few minutes) ...'
    Push-Location $repo
    try { & $victory shaders $game } finally { Pop-Location }
    if ($LASTEXITCODE -ne 0) { Write-Host "The shader step failed ($LASTEXITCODE)."; exit $LASTEXITCODE }
}
Write-Host '2/2 graphics and compute programs (with the settings of play-nvidia.ps1) ...'
$flags = if ($Everything) { @('-WarmAll') } else { @('-Warm') }
& (Join-Path $PSScriptRoot 'play-nvidia.ps1') -Exe $Exe @flags
Write-Host ("Done in {0:n0} s." -f $watch.Elapsed.TotalSeconds)
exit $LASTEXITCODE
