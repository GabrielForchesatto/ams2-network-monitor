# Monitor de rede: pinga modem, provedor e internet 1x por segundo e anota
# as quedas do Steam e do Discord, para descobrir onde a conexao cai.
# Iniciar: iniciar.bat   Parar: parar.bat   Ver: resumo.bat

$base  = Split-Path -Parent $MyInvocation.MyCommand.Path
$dados = Join-Path $base 'dados'
New-Item -ItemType Directory -Force $dados | Out-Null

$mutex = New-Object System.Threading.Mutex($false, 'Local\MonitorRedeAMS2')
if (-not $mutex.WaitOne(0)) { exit }
[IO.File]::WriteAllText((Join-Path $dados 'monitor.pid'), "$PID")
try { (Get-Process -Id $PID).PriorityClass = 'BelowNormal' } catch {}

$utf8 = New-Object System.Text.UTF8Encoding($false)
function Write-Linha([string]$texto) {
    $arq = Join-Path $dados ((Get-Date).ToString('yyyy-MM-dd') + '.log')
    [IO.File]::AppendAllText($arq, $texto + "`r`n", $utf8)
}

# Modem ou roteador: a saida da rota padrao.
$modem = (Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue | Where-Object { $_.NextHop -ne '0.0.0.0' } | Sort-Object { $_.RouteMetric + $_.InterfaceMetric } | Select-Object -First 1).NextHop

# Segundo salto da rota, normalmente o primeiro equipamento do provedor.
# Se o tracert nao achar, esse destino fica de fora.
$provedor = ''
try {
    $tr = tracert -d -h 2 -w 800 1.1.1.1 2>$null
    $m = $tr | Select-String '^\s*2\s.*?(\d+\.\d+\.\d+\.\d+)\s*$' | Select-Object -First 1
    if ($m) { $provedor = $m.Matches[0].Groups[1].Value }
} catch {}

# Com o Cloudflare WARP ligado, o ping ao provedor passa pelo tunel e nao
# responde. Entao o servidor do WARP (fora do tunel) toma o lugar dele.
# Sem o WARP instalado, esse destino fica de fora.
$warpCli = 'C:\Program Files\Cloudflare\Cloudflare WARP\warp-cli.exe'
function Get-WarpEndpoint {
    $ep = '162.159.198.2'
    try {
        if (Test-Path $warpCli) {
            $m = & $warpCli tunnel stats 2>$null | Select-String 'Endpoints: (\d+\.\d+\.\d+\.\d+)' | Select-Object -First 1
            if ($m) { $ep = $m.Matches[0].Groups[1].Value }
        }
    } catch {}
    return $ep
}
function Test-WarpLigado {
    $a = Get-NetAdapter -Name 'CloudflareWARP' -ErrorAction SilentlyContinue
    return ($a -and $a.Status -eq 'Up')
}

$alvos = [ordered]@{}
if ($modem) { $alvos['modem'] = $modem }
if ($provedor) { $alvos['provedor'] = $provedor }
if (Test-Path $warpCli) { $alvos['warp'] = Get-WarpEndpoint }
$alvos['cloudflare'] = '1.1.1.1'; $alvos['google'] = '8.8.8.8'
$warpOn = Test-WarpLigado
$ultimoCheck = Get-Date

# Logs que mostram as quedas
$steamLog   = 'C:\Program Files (x86)\Steam\logs\connection_log.txt'
$discordLog = Join-Path $env:APPDATA 'discord\logs\renderer_js.log'
$pos = @{}
foreach ($f in @($steamLog, $discordLog)) { if (Test-Path $f) { $pos[$f] = (Get-Item $f).Length } else { $pos[$f] = 0 } }

function Read-Novo([string]$arq) {
    if (-not (Test-Path $arq)) { return @() }
    $len = (Get-Item $arq).Length
    if ($len -lt $pos[$arq]) { $pos[$arq] = 0 }
    if ($len -eq $pos[$arq]) { return @() }
    $fs = [IO.File]::Open($arq, 'Open', 'Read', 'ReadWrite,Delete')
    try {
        $fs.Seek($pos[$arq], 'Begin') | Out-Null
        $sr = New-Object IO.StreamReader($fs)
        $txt = $sr.ReadToEnd()
        $pos[$arq] = $len
    } finally { $fs.Close() }
    return ($txt -split "`r?`n")
}

$stats = @{}
function Reset-Stats { foreach ($k in $alvos.Keys) { $stats[$k] = @{ n = 0; perdas = 0; soma = 0; max = 0 } } }
Reset-Stats
$minuto = (Get-Date).ToString('yyyy-MM-dd HH:mm')

Write-Linha ("{0}  INICIO  alvos: {1}  warp: {2}" -f (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'), (($alvos.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join ' '), $(if ($warpOn) { 'ligado' } else { 'desligado' }))

while ($true) {
    $t0 = Get-Date
    if (($t0 - $ultimoCheck).TotalSeconds -ge 10) {
        $novo = Test-WarpLigado
        if ($novo -ne $warpOn) {
            $warpOn = $novo
            if ($warpOn) { $alvos['warp'] = Get-WarpEndpoint }
            Write-Linha ("{0}  WARP    {1}" -f $t0.ToString('yyyy-MM-dd HH:mm:ss'), $(if ($warpOn) { 'ligado' } else { 'desligado' }))
        }
        $ultimoCheck = $t0
    }
    $tasks = [ordered]@{}
    foreach ($k in $alvos.Keys) {
        if ($warpOn -and $k -eq 'provedor') { continue }
        $tasks[$k] = (New-Object System.Net.NetworkInformation.Ping).SendPingAsync($alvos[$k], 1000)
    }
    try { [Threading.Tasks.Task]::WaitAll([Threading.Tasks.Task[]]@($tasks.Values)) } catch {}

    $falhas = @()
    $partes = @()
    foreach ($k in $tasks.Keys) {
        $s = $stats[$k]; $s.n++
        $ok = $false; $rtt = 0
        try { $r = $tasks[$k].Result; if ($r.Status -eq 'Success') { $ok = $true; $rtt = [int]$r.RoundtripTime } } catch {}
        if ($ok) {
            $s.soma += $rtt; if ($rtt -gt $s.max) { $s.max = $rtt }
            $partes += "$k=$rtt"
            if ($rtt -ge 300) { $falhas += "$k lento" }
        } else {
            $s.perdas++
            $partes += "$k=PERDIDO"
            $falhas += $k
        }
    }
    if ($falhas.Count -gt 0) { Write-Linha ("{0}  FALHA   {1}" -f $t0.ToString('yyyy-MM-dd HH:mm:ss'), ($partes -join ' ')) }

    foreach ($l in (Read-Novo $steamLog)) {
        if ($l -match 'ConnectionDisconnected\(''([^'']+)''\)') { Write-Linha ("{0}  STEAM   queda '{1}'  | {2}" -f (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'), $matches[1], $l.Trim()) }
    }
    foreach ($l in (Read-Novo $discordLog)) {
        if ($l -match 'GatewaySocket\] \[WS CLOSED\]') { Write-Linha ("{0}  DISCORD queda | {1}" -f (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'), $l.Trim()) }
    }

    $agora = (Get-Date).ToString('yyyy-MM-dd HH:mm')
    if ($agora -ne $minuto) {
        $res = foreach ($k in $alvos.Keys) {
            $s = $stats[$k]; $okn = $s.n - $s.perdas
            $media = if ($okn -gt 0) { [math]::Round($s.soma / $okn) } else { '-' }
            "{0} perdas {1}/{2} media {3} max {4}" -f $k, $s.perdas, $s.n, $media, $s.max
        }
        Write-Linha ("{0}:00  MINUTO  {1}" -f $minuto, ($res -join ' | '))
        Reset-Stats
        $minuto = $agora
    }

    $resto = 1000 - [int]((Get-Date) - $t0).TotalMilliseconds
    if ($resto -gt 0) { Start-Sleep -Milliseconds $resto }
}
