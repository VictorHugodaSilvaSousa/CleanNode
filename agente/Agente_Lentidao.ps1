# Agente de lentidao: monitora CPU/RAM/disco e age quando o PC fica lento.
#   - Otimiza: libera memoria de processos ociosos, baixa prioridade de processos que
#     estao consumindo CPU, limpa cache de DNS.
#   - Limpa (SOMENTE seguro): temporarios, caches de navegadores/apps, relatorios WER.
#   - NUNCA faz limpeza definitiva: nao apaga Windows.old, logs de eventos, Prefetch,
#     Panther, cookies/senhas/historico, nem arquivos do usuario.
# Uso: Agente_Lentidao.ps1 [-Instalar | -Remover | -Status | -Agora]   (sem opcao = monitorar)
[CmdletBinding()]
param(
    [switch]$Instalar,
    [switch]$Remover,
    [switch]$Status,
    [switch]$Agora
)

$ErrorActionPreference = 'Continue'

# ---------------- Configuracao ----------------
$Cfg = @{
    IntervaloSeg       = 15   # tempo entre medicoes
    Amostras           = 4    # lentidao = media das ultimas N medicoes (4 x 15s = 1 min)
    CpuMax             = 85   # % CPU
    RamMax             = 88   # % RAM em uso
    DiscoMax           = 95   # % tempo de atividade do disco
    DiscoLivreMinPct   = 10   # abaixo disso: limpeza profunda (ainda segura)
    CooldownMin        = 20   # minimo entre acoes do agente
    LimpezaCooldownH   = 6    # minimo entre limpezas
    TempIdadeDias      = 1    # so apaga temporarios mais antigos que isso
}
$NomeTarefa = 'AgenteLentidao'
$Dir    = Join-Path $env:ProgramData 'AgenteLentidao'
$Log    = Join-Path $Dir 'agente.log'
$Estado = Join-Path $Dir 'estado.json'
New-Item -ItemType Directory -Force -Path $Dir | Out-Null

function Test-Admin {
    $p = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Write-Log([string]$Msg) {
    $linha = '{0:yyyy-MM-dd HH:mm:ss}  {1}' -f (Get-Date), $Msg
    try {
        if ((Test-Path $Log) -and (Get-Item $Log).Length -gt 1MB) {
            Move-Item $Log "$Log.old" -Force
        }
        Add-Content -Path $Log -Value $linha -Encoding UTF8
    } catch {}
    Write-Host $linha
}

function Get-Estado {
    $e = @{ UltimaAcao = '2000-01-01'; UltimaLimpeza = '2000-01-01' }
    try {
        if (Test-Path $Estado) {
            $j = Get-Content $Estado -Raw | ConvertFrom-Json
            if ($j.UltimaAcao)    { $e.UltimaAcao    = $j.UltimaAcao }
            if ($j.UltimaLimpeza) { $e.UltimaLimpeza = $j.UltimaLimpeza }
        }
    } catch {}
    $e
}
function Save-Estado($e) { try { $e | ConvertTo-Json | Set-Content $Estado -Encoding UTF8 } catch {} }

# ---------------- Instalar / Remover / Status ----------------
function Stop-Agente {
    # encerra instancias em execucao (exceto este processo e o PowerShell que o chamou)
    $pai = (Get-CimInstance Win32_Process -Filter "ProcessId=$PID").ParentProcessId
    Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
        Where-Object { $_.CommandLine -like '*Agente_Lentidao.ps1*' -and $_.ProcessId -notin $PID, $pai } |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
}
if ($Instalar -or $Remover) {
    if (-not (Test-Admin)) {
        $arg = '-NoProfile -ExecutionPolicy Bypass -File "{0}" {1}' -f $PSCommandPath, $(if ($Instalar) { '-Instalar' } else { '-Remover' })
        Start-Process powershell.exe -Verb RunAs -ArgumentList $arg -Wait
        exit
    }
    if ($Remover) {
        Stop-ScheduledTask -TaskName $NomeTarefa -ErrorAction SilentlyContinue
        Unregister-ScheduledTask -TaskName $NomeTarefa -Confirm:$false -ErrorAction SilentlyContinue
        Stop-Agente
        Remove-Item -LiteralPath (Join-Path $Dir 'Agente_Lentidao.ps1') -Force -ErrorAction SilentlyContinue
        Write-Host 'Agente removido.'
        Start-Sleep 2; exit
    }
    Stop-Agente
    $usuario = "$env:USERDOMAIN\$env:USERNAME"
    # A tarefa roda com privilegios maximos: o script instalado fica em pasta so-leitura
    # para usuarios comuns (nao em OneDrive/Downloads, onde qualquer processo poderia alterar).
    $Instalado = Join-Path $Dir 'Agente_Lentidao.ps1'
    & icacls.exe $Dir /setowner '*S-1-5-32-544' | Out-Null
    & icacls.exe $Dir /inheritance:r /grant:r '*S-1-5-32-544:(OI)(CI)F' '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-545:(OI)(CI)RX' | Out-Null
    Copy-Item -LiteralPath $PSCommandPath -Destination $Instalado -Force
    $acao = New-ScheduledTaskAction -Execute 'powershell.exe' `
        -Argument ('-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "{0}"' -f $Instalado)
    $gat  = New-ScheduledTaskTrigger -AtLogOn -User $usuario
    $set  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
        -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew -StartWhenAvailable
    $prin = New-ScheduledTaskPrincipal -UserId $usuario -LogonType Interactive -RunLevel Highest
    Register-ScheduledTask -TaskName $NomeTarefa -Action $acao -Trigger $gat -Settings $set -Principal $prin -Force | Out-Null
    Start-ScheduledTask -TaskName $NomeTarefa
    Write-Host "Agente instalado em $Dir (inicia a cada logon e ja esta rodando). Log: $Log"
    Start-Sleep 3; exit
}

if ($Status) {
    $t = Get-ScheduledTask -TaskName $NomeTarefa -ErrorAction SilentlyContinue
    if ($t) { "Tarefa: $($t.State)" } else { 'Tarefa: nao instalada' }
    if (Test-Path $Log) { "--- ultimas linhas do log ---"; Get-Content $Log -Tail 15 }
    exit
}

# ---------------- Metricas ----------------
function Get-Metricas {
    $os  = Get-CimInstance Win32_OperatingSystem
    $ram = 100 * ($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / $os.TotalVisibleMemorySize
    $cpu = (Get-CimInstance Win32_Processor | Measure-Object LoadPercentage -Average).Average
    # classe WMI nao e traduzida (os contadores do Get-Counter sao, em PT-BR)
    $d = Get-CimInstance Win32_PerfFormattedData_PerfDisk_PhysicalDisk -Filter "Name='_Total'" -ErrorAction SilentlyContinue
    [pscustomobject]@{
        Cpu   = [int]$cpu
        Ram   = [int]$ram
        Disco = [int]$(if ($d) { [math]::Min($d.PercentDiskTime, 100) } else { 0 })
    }
}

function Get-LivrePct {
    $drv = New-Object IO.DriveInfo($env:SystemDrive)
    [int](100 * $drv.AvailableFreeSpace / $drv.TotalSize)
}

# ---------------- Utilidades de processo ----------------
Add-Type -ErrorAction SilentlyContinue -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class AgenteNative {
    [DllImport("psapi.dll")]  public static extern bool EmptyWorkingSet(IntPtr h);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
}
'@

# processos que o agente nunca toca
$Protegidos = @('Idle','System','Registry','smss','csrss','wininit','services','lsass','winlogon','svchost',
    'explorer','dwm','sihost','ctfmon','fontdrvhost','audiodg','taskmgr','conhost','RuntimeBroker',
    'ApplicationFrameHost','ShellExperienceHost','StartMenuExperienceHost','SearchHost','SearchApp',
    'TextInputHost','MsMpEng','powershell','pwsh')

function Get-PidPrimeiroPlano {
    $pidFg = [uint32]0
    [void][AgenteNative]::GetWindowThreadProcessId([AgenteNative]::GetForegroundWindow(), [ref]$pidFg)
    [int]$pidFg
}

function Get-ProcessosUsuario {
    $sessao = [Diagnostics.Process]::GetCurrentProcess().SessionId
    $fg = Get-PidPrimeiroPlano
    Get-Process -ErrorAction SilentlyContinue | Where-Object {
        $_.SessionId -eq $sessao -and $_.Id -ne $PID -and $_.Id -ne $fg -and $Protegidos -notcontains $_.ProcessName
    }
}

# ---------------- Acoes de OTIMIZACAO ----------------
function Invoke-Otimizar([string[]]$Causas) {
    Write-Log ('Otimizando (causa: {0})' -f ($Causas -join ', '))

    if ($Causas -contains 'RAM') {
        $antes = (Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory
        $n = 0
        foreach ($p in (Get-ProcessosUsuario | Where-Object { $_.WorkingSet64 -gt 150MB })) {
            try { if ([AgenteNative]::EmptyWorkingSet($p.Handle)) { $n++ } } catch {}
        }
        $depois = (Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory
        Write-Log ('  memoria: {0} processo(s) liberados, {1} MB recuperados' -f $n, [math]::Round(($depois - $antes) / 1024))
    }

    if ($Causas -contains 'CPU' -or $Causas -contains 'DISCO') {
        $ids = Get-CimInstance Win32_PerfFormattedData_PerfProc_Process -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -notin '_Total','Idle' -and $_.PercentProcessorTime -ge 25 } |
            Sort-Object PercentProcessorTime -Descending | Select-Object -First 3 -ExpandProperty IDProcess
        $permitidos = @{}; Get-ProcessosUsuario | ForEach-Object { $permitidos[$_.Id] = $_ }
        foreach ($id in $ids) {
            $p = $permitidos[[int]$id]
            if ($p -and $p.PriorityClass -in 'Normal','AboveNormal','High') {
                try { $p.PriorityClass = 'BelowNormal'; Write-Log ('  prioridade reduzida: {0} (PID {1})' -f $p.ProcessName, $p.Id) } catch {}
            }
        }
    }

    ipconfig /flushdns | Out-Null
    Write-Log '  cache DNS limpo'
}

# ---------------- Acoes de LIMPEZA (somente segura) ----------------
function Remove-Conteudo([string]$Caminho, [double]$IdadeDias = 0) {
    if (-not (Test-Path -LiteralPath $Caminho)) { return 0 }
    $limite = (Get-Date).AddDays(-$IdadeDias)
    $script:bytes = 0
    Get-ChildItem -LiteralPath $Caminho -Recurse -Force -File -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -lt $limite } |
        ForEach-Object {
            $len = $_.Length
            try { Remove-Item -LiteralPath $_.FullName -Force -ErrorAction Stop; $script:bytes += $len } catch {}
        }
    # pastas vazias, das mais profundas para as mais rasas
    Get-ChildItem -LiteralPath $Caminho -Recurse -Force -Directory -ErrorAction SilentlyContinue |
        Sort-Object { $_.FullName.Length } -Descending |
        Where-Object { -not (Get-ChildItem -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue) } |
        ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue }
    $script:bytes
}

function Test-Rodando([string[]]$Nomes) {
    [bool](Get-Process -Name $Nomes -ErrorAction SilentlyContinue)
}

function Invoke-Limpar([bool]$Profunda) {
    Write-Log ('Limpando (modo {0})' -f $(if ($Profunda) { 'profundo-seguro' } else { 'normal' }))
    $total = 0
    $alvos = New-Object System.Collections.ArrayList

    # temporarios (so arquivos antigos: os recentes podem estar em uso)
    [void]$alvos.Add(@($env:TEMP, $Cfg.TempIdadeDias, $null))
    if (Test-Admin) {
        [void]$alvos.Add(@("$env:SystemRoot\Temp", $Cfg.TempIdadeDias, $null))
        [void]$alvos.Add(@("$env:ProgramData\Microsoft\Windows\WER\ReportArchive", 0, $null))
        [void]$alvos.Add(@("$env:ProgramData\Microsoft\Windows\WER\ReportQueue", 0, $null))
    }

    # caches de navegadores (so se o navegador estiver fechado)
    $chromium = @(
        @('chrome', "$env:LOCALAPPDATA\Google\Chrome\User Data"),
        @('msedge', "$env:LOCALAPPDATA\Microsoft\Edge\User Data"),
        @('brave',  "$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\User Data"))
    foreach ($b in $chromium) {
        if ((Test-Path $b[1]) -and -not (Test-Rodando $b[0])) {
            foreach ($perfil in Get-ChildItem $b[1] -Directory -ErrorAction SilentlyContinue) {
                foreach ($c in 'Cache','Code Cache','GPUCache','Service Worker\CacheStorage') {
                    [void]$alvos.Add(@((Join-Path $perfil.FullName $c), 0, $null))
                }
            }
        }
    }
    if (-not (Test-Rodando 'firefox')) {
        Get-ChildItem "$env:LOCALAPPDATA\Mozilla\Firefox\Profiles" -Directory -ErrorAction SilentlyContinue |
            ForEach-Object { [void]$alvos.Add(@((Join-Path $_.FullName 'cache2'), 0, $null)) }
    }

    # caches de apps (so se fechado)
    $apps = @(
        @('Discord', "$env:APPDATA\discord"), @('slack', "$env:APPDATA\Slack"), @('Code', "$env:APPDATA\Code"))
    foreach ($a in $apps) {
        if (-not (Test-Rodando $a[0])) {
            foreach ($c in 'Cache','Code Cache','GPUCache','CachedData') {
                [void]$alvos.Add(@((Join-Path $a[1] $c), 0, $null))
            }
        }
    }

    foreach ($t in $alvos) { $total += Remove-Conteudo $t[0] $t[1] }

    if ($Profunda) {
        # miniaturas/icones regeneram sozinhos; cache do Windows Update e baixado de novo se preciso
        Get-ChildItem "$env:LOCALAPPDATA\Microsoft\Windows\Explorer" -Filter 'thumbcache_*.db' -Force -ErrorAction SilentlyContinue |
            ForEach-Object { $len = $_.Length; try { Remove-Item $_.FullName -Force -ErrorAction Stop; $total += $len } catch {} }
        if (Test-Admin) {
            $parados = @()
            foreach ($s in 'wuauserv','bits','dosvc') {
                if ((Get-Service $s -ErrorAction SilentlyContinue).Status -eq 'Running') {
                    Stop-Service $s -Force -ErrorAction SilentlyContinue; $parados += $s
                }
            }
            $total += Remove-Conteudo "$env:SystemRoot\SoftwareDistribution\Download" 0
            $total += Remove-Conteudo "$env:SystemRoot\SoftwareDistribution\DeliveryOptimization" 0
            foreach ($s in $parados) { Start-Service $s -ErrorAction SilentlyContinue }
        }
    }
    Write-Log ('  liberados {0} MB' -f [math]::Round($total / 1MB))
}

# ---------------- Execucao ----------------
if ($Agora) {
    Invoke-Otimizar @('RAM','CPU')
    Invoke-Limpar ((Get-LivrePct) -lt $Cfg.DiscoLivreMinPct)
    exit
}

$mutex = New-Object Threading.Mutex($false, 'Global\AgenteLentidaoMutex')
if (-not $mutex.WaitOne(0)) { Write-Host 'Agente ja esta em execucao.'; exit }

Write-Log ('Agente iniciado (admin={0}). Limites: CPU {1}%, RAM {2}%, Disco {3}%' -f (Test-Admin), $Cfg.CpuMax, $Cfg.RamMax, $Cfg.DiscoMax)
$hist = New-Object System.Collections.Generic.Queue[object]
$e = Get-Estado

while ($true) {
    try {
        $hist.Enqueue((Get-Metricas))
        while ($hist.Count -gt $Cfg.Amostras) { [void]$hist.Dequeue() }

        $tAgora = Get-Date
        $podeAgir = ($tAgora - [datetime]$e.UltimaAcao).TotalMinutes -ge $Cfg.CooldownMin
        $livre = Get-LivrePct
        $pouco = $livre -lt $Cfg.DiscoLivreMinPct

        $causas = @()
        if ($hist.Count -eq $Cfg.Amostras) {
            $mCpu = ($hist | Measure-Object Cpu -Average).Average
            $mRam = ($hist | Measure-Object Ram -Average).Average
            $mDsk = ($hist | Measure-Object Disco -Average).Average
            if ($mCpu -ge $Cfg.CpuMax)   { $causas += 'CPU' }
            if ($mRam -ge $Cfg.RamMax)   { $causas += 'RAM' }
            if ($mDsk -ge $Cfg.DiscoMax) { $causas += 'DISCO' }
        }

        if ($podeAgir -and ($causas.Count -gt 0 -or $pouco)) {
            if ($pouco) { $causas += 'ESPACO' }
            Write-Log ('PC lento: CPU {0}% RAM {1}% Disco {2}% Livre {3}%' -f $hist.ToArray()[-1].Cpu, $hist.ToArray()[-1].Ram, $hist.ToArray()[-1].Disco, $livre)
            Invoke-Otimizar $causas
            if ($pouco -or ($tAgora - [datetime]$e.UltimaLimpeza).TotalHours -ge $Cfg.LimpezaCooldownH) {
                Invoke-Limpar $pouco
                $e.UltimaLimpeza = $tAgora.ToString('o')
            }
            $e.UltimaAcao = $tAgora.ToString('o')
            Save-Estado $e
            $hist.Clear()
        }
    } catch {
        Write-Log ('Erro no ciclo: {0}' -f $_.Exception.Message)
    }
    Start-Sleep -Seconds $Cfg.IntervaloSeg
}
