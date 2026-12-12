# Starts the game with the program in this folder, in its window, and waits for it to end. Started by
# the StivenLVDK launcher (bin\launcher.ps1) or series-x/s-mvfg6x.cmd. -SeriesS: Xbox Series S;
# -Sm86 / -NativeFg / -Mvfg: frame generator mode; -Intro keeps the game's intro video.
#
# The game's folder is read from game-dir.txt (configure.cmd writes it), the frame-rate cap and the
# stream budget from options.ini, both in the package's folder, at each launch. The shader cache, the
# game's saves and settings, and the log stay there too: cache\, data\, logs\play.log (written anew at
# each launch).
# ETAPA 39 (2026-12-10): o nucleo agora e o VODKA (bin\vodka.exe, github.com/skuza-oss/vodka, GPL-3.0),
# fork do larp. O larp 1.2.4 foi para antigos\larp-1.2.4. O VODKA nao tem MVFG e vai ate 4x.
param([switch]$Intro, [switch]$SeriesS, [switch]$Mvfg, [switch]$Sm86, [switch]$NativeFg, [switch]$Larp)
$ErrorActionPreference = 'Stop'
$bin = $PSScriptRoot
$here = Split-Path -Parent $bin

# ETAPA 80: -Larp abre o nucleo do Larp (LarpCity, bin\larp-amd\larp.exe), para placas AMD: o VODKA e so NVIDIA.
# ETAPA 81: descobre a placa aqui tambem, para os atalhos series-s.cmd e series-x.cmd abrirem o nucleo certo.
. (Join-Path $bin 'placa.ps1')
$placa = Select-Gpu @(Get-GpuList)
if ($placa.Vendor -eq 'amd') { $Larp = $true }
$core = if ($Larp) { 'larp-amd\larp.exe' } else { 'vodka.exe' }
# ETAPA 26: sem o vodka.exe, quase sempre e o codigo-fonte do GitHub (Code > Download ZIP) no lugar do pacote da Release.
if (-not (Test-Path (Join-Path $bin $core))) {
    Write-Host ''
    Write-Host "  Falta o bin\$core`: esta pasta e o codigo-fonte do StivenLVDK, nao o pacote para jogar." -ForegroundColor Yellow
    Write-Host '  Baixe o StivenLVDK-vX.Y.zip em Assets, nesta pagina, e use a pasta dele:' -ForegroundColor Yellow
    Write-Host '  https://github.com/Stiven0101/StivenLVDK/releases/latest' -ForegroundColor Cyan
    Write-Host '  (o "Source code" e o botao Code > Download ZIP nao trazem o jogo pronto.)'
    Write-Host ''
    exit 1
}
$gameFile = Join-Path $here 'game-dir.txt'
if (-not (Test-Path $gameFile)) { throw 'no game-dir.txt: run configure.cmd first' }
$gameDir = (Get-Content $gameFile -TotalCount 1).Trim()
$title = Join-Path $gameDir 'game_scarlett_master.exe'
if (-not (Test-Path $title)) { throw "no game at ${title}: run configure.cmd again" }

# options.ini: `key = value` lines, `;` starts a comment. A key left out keeps the value below.
$ini = Join-Path $here 'options.ini'
$opt = @{ frame_rate = '60'; stream_budget = 'default'; fsr_fg_version = 'default' }   # fsr_fg_version: so no nucleo do Larp
if (Test-Path $ini) {
    foreach ($line in Get-Content $ini) {
        $t = ($line -replace '[;#].*$', '').Trim()
        if (-not $t) { continue }
        $k, $v = $t -split '=', 2 | ForEach-Object { $_.Trim().ToLowerInvariant() }
        if ($null -eq $v -or -not $opt.ContainsKey($k)) { throw "${ini}: not an option: $line" }
        $opt[$k] = $v
    }
}
if ($opt['frame_rate'] -notin '30', '40', '60') {
    throw "${ini}: frame_rate is 30, 40 or 60, not $($opt['frame_rate'])"
}
if ($opt['stream_budget'] -notmatch '^(default|[1-9][0-9]{0,6})$') {
    throw "${ini}: stream_budget is default or a number of MB (as 2000), not $($opt['stream_budget'])"
}

# Only these switches: none taken over from the shell this is started in.
Get-ChildItem env:LARP_* | ForEach-Object { Remove-Item "env:$($_.Name)" }
$env:LARP_CACHE_DIR = Join-Path $here 'cache'
$env:LARP_DATA_DIR = Join-Path $here 'data'
$env:LARP_FRAME_RATE = $opt['frame_rate']
$env:LARP_DLSS_PATH = Join-Path $bin 'dlss'
$env:LARP_FSR_PATH = Join-Path $bin 'fsr'
$env:LARP_DLSS_PRESET = 'K'   # DLSS K. Etapa 11: E -> K (E deu menos fluidez). Original do larp: M.
# ETAPA 1 (2026-12-07, docs larpcity/larp): menos engasgos. Para voltar, apague estas 3 linhas.
# $env:LARP_PIPELINE_WAIT_MS = '8'   # ETAPA 39: o VODKA nao tem esta chave (ele espera pelos shaders do seu jeito)
# $env:LARP_KEEP_WORLD_LOAD = '1'    # ETAPA 13: desligado, segurava shaders extras na RAM (16 GB ficava sem RAM livre)
$env:LARP_PRELOAD_THREADS = '4'      # ETAPA 30/31: 4 threads compilando shaders, como o larp original (mais rapido; usa mais RAM ao compilar). Faltou RAM? Use '2'.
# $env:LARP_SKIP_INTRO = '1'       # ETAPA 39: o VODKA nao tem esta chave; o -skipToIIS abaixo ja pula a abertura
# ETAPA 2: resolucao interna fina. 0.5 = performance (atual). Tire o # e teste 0.45 (mais FPS) ou 0.55 (mais nitido).
# $env:LARP_UPSCALER_SCALE = '0.5'
$env:LARP_DS_TRIGGERS = '1'
$env:LARP_PROMPTS = 'auto'
# ETAPA 40: cores do StivenLVDK (preto e rosa) no F9 (HUD), no F10 (menu) e no aviso "Compiling pipelines".
# Formato do VODKA: preset base + cores trocadas, separados por ';'. Para voltar ao laranja do VODKA, apague a linha.
$env:LARP_OVERLAY_THEME = 'obsidian;bg=#0B0B0F;bg-elevated=#121218;surface=#18141A;surface-hover=#24161F;border=#2A2A36;border-strong=#5A2440;fg=#F2F2F5;fg-muted=#A3A3B5;fg-subtle=#7C7C8E;accent=#FF2E88'
# $env:LARP_TRAINER = '1'          # ETAPA 39: o VODKA nao tem esta chave
# ETAPA 39: resolucao. O VODKA ignora a "resolution" do settings.ini e so aceita LARP_RESOLUTION.
$setIni = Join-Path $here 'data\7952987A\settings.ini'
if (Test-Path $setIni) {
    $res = Select-String -Path $setIni -Pattern '^\s*resolution\s*=\s*([0-9]+x[0-9]+)' | Select-Object -First 1
    if ($res) { $env:LARP_RESOLUTION = $res.Matches[0].Groups[1].Value }
}
if ($Larp) {
    # ETAPA 80: nucleo do Larp (AMD). Os shaders dele nao servem no VODKA: cache em outra pasta. Saves e settings.ini sao os mesmos.
    $env:LARP_CACHE_DIR = Join-Path $here 'cache-amd'
    Remove-Item env:LARP_DLSS_PRESET, env:LARP_OVERLAY_THEME, env:LARP_RESOLUTION -ErrorAction SilentlyContinue   # o Larp le a resolution do settings.ini
    $env:LARP_LANGUAGE = 'pt-BR'
    # o gerador da NVIDIA (dlss) nao existe na AMD: usa o MVFG
    if ((Test-Path $setIni) -and (Select-String -Path $setIni -Pattern '^\s*frame_generator\s*=\s*dlss\s*$' -Quiet)) { $env:LARP_FRAME_GENERATOR = 'mvfg' }
    if ($opt['fsr_fg_version'] -ne 'default') { $env:LARP_FSR_FG_VERSION = $opt['fsr_fg_version'] }
} elseif ($Sm86) {
    # ETAPA 14/39: MFG Super Motion (dlssg_sm86) libera o DLSS Frame Generation na RTX 30 -> gerador 'dlss' no F10.
    # No VODKA, LARP_MFG_UNLOCKER recebe o caminho da DLL (bin\sm86\version.dll + dlssg_sm86.ini + dlssg_sm86\).
    # O VODKA vai ate 4x (o Super Motion aceitaria 6x: MaxGeneratedFrames=5 no dlssg_sm86.ini).
    $env:LARP_MFG_UNLOCKER = Join-Path $bin 'sm86\version.dll'
    $env:LARP_STREAMLINE_DIR = Join-Path $bin 'streamline'
} elseif ($NativeFg) {
    # ETAPA 18/39: DLSS Frame Generation nativo da NVIDIA (RTX 40/50), sem nenhum mod: so o Streamline.
    # No VODKA o multiplicador vai ate 4x (RTX 40 pode ficar em 2x, conforme o driver).
    $env:LARP_STREAMLINE_DIR = Join-Path $bin 'streamline'
} elseif ($Mvfg) {
    # ETAPA 39: o VODKA nao tem o MVFG. Sem mod: no F10 sobra o FSR 2x.
} else {
    # ETAPA 19: o modo antigo (DLSS Enabler, bin\mfg\winmm.dll) foi para antigos\. Sem chave nenhuma,
    # abre como -Mvfg (gerador do proprio larp). Para voltar o modo antigo, veja HISTORICO-MUDANCAS.txt.
}
# $env:LARP_HDR = '1'

$logs = Join-Path $here 'logs'
New-Item -ItemType Directory -Force $env:LARP_CACHE_DIR, $env:LARP_DATA_DIR, $logs | Out-Null
$log = Join-Path $logs 'play.log'
Set-Location $here
$args_ = @('run', "`"$title`"", '--execute')
if ($SeriesS) { $args_ += @('--console', 'series-s') }
if ($opt['stream_budget'] -ne 'default') { $args_ += @('--stream-budget', $opt['stream_budget']) }
$args_ += '--'
if (-not $Intro) { $args_ += '-skipToIIS' }
Write-Host "placa: $($placa.Name) -> nucleo $core"
Write-Host "game: $title, as an Xbox Series $(if ($SeriesS) { 'S' } else { 'X' })"
Write-Host "options.ini: $($opt['frame_rate']) frames a second, stream budget $($opt['stream_budget'])"
Write-Host "log:  $log"
$p = Start-Process -FilePath (Join-Path $bin $core) -ArgumentList $args_ -NoNewWindow -PassThru `
    -RedirectStandardOutput $log -RedirectStandardError "$log.err"
$null = $p.Handle
$p.WaitForExit()
Get-Content "$log.err" | Add-Content $log
Remove-Item -LiteralPath "$log.err"
Write-Host "exit $($p.ExitCode)"
exit $p.ExitCode
