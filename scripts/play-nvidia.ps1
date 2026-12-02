# Starts the title with this fork's settings for 8 GB NVIDIA cards (NVIDIA.md, "Settings used"),
# Series S profile, and keeps a log of the run to send with a report.
#   scripts\play-nvidia.ps1 -Exe "<path of your own copy's executable>"
# On the first start the game itself shows a black screen with only subtitles and credits for
# several minutes, while graphics programs are built. Let it run.
# -Warm        instead of starting: builds the graphics programs earlier runs drew with and every
#              compute program they asked for (after a first session or an update), so that the
#              next start has them.
# -WarmAll     with -Warm: also every other pipeline the title ever created (hours; see precompile-nvidia.ps1)
# -Cap30       frames capped at 30 a second: steadier, with a lower average (README.md, "Results")
# -NoKeyboard  controller only (leaves out VICTORY_KBM_GTA, the keyboard and mouse controls)
# -More        other settings, or other values: -More @{VICTORY_HAZE='1'}
# Build the release program and translate the shaders first (README.md, "Build and run").
# Run it from a normal window, not as administrator: the driver then keeps its shader cache elsewhere.
param(
    [Parameter(Mandatory)][string]$Exe,
    [switch]$NoKeyboard,
    [switch]$Warm,
    [switch]$WarmAll,
    [switch]$Cap30,
    [hashtable]$More = @{}
)
$settings = [ordered]@{
    VICTORY_AMBIENT = '0.8'
    VICTORY_AMBIENT_AIR = '0.8'
    VICTORY_AMBIENT_SPECULAR = '1'
    VICTORY_BLOCK_FILL = '1'
    VICTORY_D3D12_BACKGROUND = '0'
    VICTORY_CARD_AWAKE = '1'
    VICTORY_CARD_BUFFERS_MB = '1024'
    VICTORY_CARD_BUFFERS_MIN_KB = '64'
    VICTORY_CARD_REHASH_RUNS = '1'
    VICTORY_CARD_STEPS = '2'
    VICTORY_CLEAN_STAMP = '1'
    VICTORY_FETCH_CHECK = '1'
    VICTORY_FRAME_INTERVAL_MS = '16.667'
    VICTORY_HAZE = '0.15'
    VICTORY_INDIRECT_BATCH = '2'
    VICTORY_INDIRECT_WINDOW = '1'
    VICTORY_JOIN_COPIES = '1'
    VICTORY_JOIN_PARTS = '8'
    VICTORY_LEAVE_OUT = '02384a60fda6f2d0,1a61a99e8379f7d6'
    VICTORY_MAP_THREADS = '1'
    VICTORY_PARTIAL_WRITTEN = '1'
    VICTORY_PC_TEXTURE_MB = '1024'
    VICTORY_PIPELINE_BOOK = '1'
    VICTORY_PLACED_ORDER = '1'
    VICTORY_POOL_CAP_MB = '2048'
    VICTORY_POOL_BLOCK_MB = '16'
    VICTORY_POOL_FULLEST = '1'
    VICTORY_POOL_NO_GROW = '1'
    VICTORY_RAW_VIEW_CLAMP = '0'
    VICTORY_RELAY = '2'
    VICTORY_RELAY_COPY = '1'
    VICTORY_RESIDENCY = '1'
    VICTORY_SHOW_AFTER = '1'
    VICTORY_SLOT_CHUNKS = '1'
    VICTORY_SMALL_TEXTURE_KB = '0'
    VICTORY_STALE_TEXTURES = '0'
    VICTORY_SYNC_FINE = '1'
    VICTORY_TEXTURE_NO_WAIT = '0'
    VICTORY_THIN = '1'
    VICTORY_TITLE_PRIORITIES = '0'
    VICTORY_UPLOAD_AHEAD = '1'
    VICTORY_UPSCALER = '6'
    VICTORY_VIEW_BYTES = '0'
    VICTORY_WC_NO_BACK = '1'
    VICTORY_WC_NO_BACK_MIN_KB = '1024'
    VICTORY_WIDE_BACK = '1'
}
if (-not $NoKeyboard) { $settings.VICTORY_KBM_GTA = '1' }
if ($Cap30) { $settings.VICTORY_FRAME_INTERVAL_MS = '33.333' }
foreach ($k in $More.Keys) { $settings[$k] = $More[$k] }

$repo = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$victory = Join-Path $repo 'target\release\victory.exe'
if (-not (Test-Path -LiteralPath $victory)) { Write-Host "No $victory. Build it first (README.md, `"Build and run`")."; exit 1 }
if (-not (Test-Path -LiteralPath $Exe)) { Write-Host "No $Exe."; exit 1 }
$Exe = (Resolve-Path -LiteralPath $Exe).Path

# Other settings left over in this window go; where your files are stays.
$paths = 'VICTORY_CONFIG', 'VICTORY_GAME_DIR', 'VICTORY_CACHE_DIR', 'VICTORY_DATA_DIR', 'VICTORY_FIDELITYFX_DIR'
Get-ChildItem Env:VICTORY_* | Where-Object { $_.Name -notin $paths } | ForEach-Object { Remove-Item "Env:$($_.Name)" }
foreach ($k in $settings.Keys) { Set-Item "Env:$k" $settings[$k] }

$logs = Join-Path $env:LOCALAPPDATA 'victory\logs'
New-Item -ItemType Directory -Force $logs | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$log = Join-Path $logs "run-$stamp.log"
$about = Join-Path $logs "run-$stamp.about.txt"
$commit = try { (& git -C $repo log -1 --format='%h %cd %s' 2>$null) } catch { '' }
@(
    "commit: $commit"
    "built: $((Get-Item -LiteralPath $victory).LastWriteTime)"
    Get-CimInstance Win32_VideoController | ForEach-Object { "card: $($_.Name), driver $($_.DriverVersion)" }
    "processor: $((Get-CimInstance Win32_Processor).Name)"
    "memory: $([math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)) GB"
    $settings.Keys | ForEach-Object { "$_=$($settings[$_])" }
) | Set-Content -Encoding utf8 -LiteralPath $about

Write-Host "Starting (Series S profile). On a first start the screen stays black for several minutes while graphics programs are built: let it run."
if ($Warm -or $WarmAll) {
    # Builds, with these settings, the graphics programs earlier runs drew with, then every compute
    # program the title has asked for (the long freezes). Not all it has asked for: that is tens
    # of thousands, and hours.
    Push-Location $repo
    try {
        & $victory warm --used
        if ($LASTEXITCODE -eq 0) { & $victory warm --compute }
        if ($WarmAll -and $LASTEXITCODE -eq 0) { & $victory warm }
    } finally { Pop-Location }
    exit $LASTEXITCODE
}
$p = Start-Process -FilePath $victory -ArgumentList @('run', "`"$Exe`"", '--execute', '--console', 'series-s') `
    -WorkingDirectory $repo -NoNewWindow -PassThru -Wait `
    -RedirectStandardError $log -RedirectStandardOutput "$log.out"
Write-Host "The game ended (code $($p.ExitCode))."
Write-Host "To report a problem, send these two files (they can contain your folder names):"
Write-Host "  $about"
Write-Host "  $log"
