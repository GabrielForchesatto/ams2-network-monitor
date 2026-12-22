# Resumo do monitor de rede: para cada queda do Steam, mostra o que os pings
# viram no minuto antes e logo depois, e diz onde a conexao caiu.
param([int]$Dias = 7, [string]$Pasta = (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'dados'))

$arqs = Get-ChildItem $Pasta -Filter '*.log' | Sort-Object Name | Select-Object -Last $Dias
if (-not $arqs) { Write-Host 'Ainda nao ha dados.'; exit }

$linhas = foreach ($a in $arqs) { Get-Content $a.FullName -Encoding UTF8 }
$ev = foreach ($l in $linhas) {
    if ($l -match '^(\d{4}-\d\d-\d\d \d\d:\d\d:\d\d)  (\w+)\s+(.*)$') {
        [pscustomobject]@{ T = [datetime]$matches[1]; Tipo = $matches[2]; Txt = $matches[3] }
    }
}

$minutos = @($ev | Where-Object Tipo -eq 'MINUTO')
$inicio = ($ev | Select-Object -First 1).T
Write-Host ("Dados de {0:dd/MM HH:mm} ate {1:dd/MM HH:mm} ({2} minutos medidos)" -f $inicio, ($ev | Select-Object -Last 1).T, $minutos.Count)
Write-Host ''

# Perdas totais por alvo
$tot = [ordered]@{}
foreach ($m in $minutos) {
    foreach ($p in ($m.Txt -split ' \| ')) {
        if ($p -match '^(\w+) perdas (\d+)/(\d+)') {
            if (-not $tot.Contains($matches[1])) { $tot[$matches[1]] = @(0, 0) }
            $tot[$matches[1]][0] += [int]$matches[2]; $tot[$matches[1]][1] += [int]$matches[3]
        }
    }
}
Write-Host 'Pings perdidos no periodo:'
foreach ($k in $tot.Keys) { $v = $tot[$k]; $pct = if ($v[1]) { [math]::Round(100 * $v[0] / $v[1], 3) } else { 0 }; Write-Host ("  {0,-11} {1,6} de {2,7}  ({3}%)" -f $k, $v[0], $v[1], $pct) }
Write-Host ''

$quedas = @($ev | Where-Object { $_.Tipo -eq 'STEAM' -and $_.Txt -match 'I/O Operation Failed|Disconnected By Remote Host' })
$disc = @($ev | Where-Object Tipo -eq 'DISCORD')
Write-Host ("Quedas do Steam: {0}   Quedas do Discord: {1}" -f $quedas.Count, $disc.Count)
foreach ($q in $quedas) {
    Write-Host ''
    Write-Host ("== {0:dd/MM HH:mm:ss}  Steam: {1}" -f $q.T, (($q.Txt -split '\|')[0].Trim()))
    $d = $disc | Where-Object { [math]::Abs(($_.T - $q.T).TotalSeconds) -le 60 } | Select-Object -First 1
    if ($d) { Write-Host ("   Discord caiu junto ({0:+0;-0} s)" -f ($d.T - $q.T).TotalSeconds) } else { Write-Host '   Discord nao caiu junto' }
    $f = @($ev | Where-Object { $_.Tipo -eq 'FALHA' -and ($_.T - $q.T).TotalSeconds -ge -60 -and ($_.T - $q.T).TotalSeconds -le 10 })
    if (-not $f) {
        Write-Host '   Nenhum ping perdido no minuto anterior: a linha estava de pe.'
        Write-Host '   -> conexoes derrubadas sem perda de pacote (tabela de conexoes do modem ou rede do provedor)'
        continue
    }
    foreach ($x in $f) { Write-Host ("   {0:HH:mm:ss}  {1}" -f $x.T, $x.Txt) }
    $txt = ($f | ForEach-Object Txt) -join ' '
    if ($txt -match 'modem=PERDIDO') { Write-Host '   -> nem o modem respondeu: cabo de rede, placa do PC ou o proprio modem' }
    elseif ($txt -match 'provedor=PERDIDO|warp=PERDIDO') { Write-Host '   -> modem respondeu, provedor nao: a ligacao entre o provedor e o modem' }
    else { Write-Host '   -> modem e provedor responderam, so a internet falhou: rede do provedor mais adiante' }
}
