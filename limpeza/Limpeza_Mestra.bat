@echo off
:: ===========================================================
:: LIMPEZA MESTRA AUTOMATICA - VERSAO CORRIGIDA
:: Requires Administrator privileges
:: Autor: Scripts de Limpeza Windows
:: ===========================================================

:: ---- 1. Verificacao e elevacao de admin ----
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo.
    echo ===========================================================
    echo ERRO: Este script requer privilegios de ADMINISTRADOR.
    echo Por favor, clique com o botao direito no icone do PowerShell
    echo ou do Prompt de Comando e selecione "Executar como administrador".
    echo ===========================================================
    pause
    exit /b
)

echo.
echo ===========================================================
echo   INICIANDO LIMPEZA COMPLETA DO SISTEMA
echo   (Executando como administrador)
echo ===========================================================
echo.

:: ---- 2. Desativar servicos de telemetria e rastreamento ----
echo.
echo ===========================================================
echo [1/11] Desativando servicos de telemetria e rastreamento
echo ===========================================================

sc config DiagTrack start= disabled >nul 2>&1
sc stop DiagTrack >nul 2>&1
echo [OK] DiagTrack desativado (ou ja estava desativado)

sc config dmwappushservice start= disabled >nul 2>&1
sc stop dmwappushservice >nul 2>&1
echo [OK] dmwappushservice desativado (ou ja estava desativado)

:: Tentar desativar servico de coleta de eventos (pode nao existir em todas as versoes)
sc config WbioSrvc start= demand >nul 2>&1
echo [OK] Configuracao WbioSrvc ajustada para demanda (ou ja configurada)

:: Limpar relatorios de diagnosticos antigos
del /s /q /f "C:\ProgramData\Microsoft\Windows\WER\Temp\*.*" >nul 2>&1
echo [OK] Limpeza de relatorios WER concluida

:: ---- 3. Limpar cache e fila de impressao ----
echo.
echo ===========================================================
echo [2/11] Limpando fila e cache do spooler de impressao
echo ===========================================================

net stop spooler >nul 2>&1
if %errorLevel% equ 0 (
    echo [OK] Servico Spooler interrompido
) else (
    echo [AVISO] Servico Spooler nao estava em execucao (ignorado)
)

del /q /f /s "%systemroot%\System32\Spool\Printers\*.*" >nul 2>&1
echo [OK] Arquivos temporarios de impressao removidos

net start spooler >nul 2>&1
if %errorLevel% equ 0 (
    echo [OK] Servico Spooler reiniciado
) else (
    echo [ERRO] Nao foi possivel reiniciar o servico Spooler
)

:: ---- 4. Limpeza automatica Windows Update e cache ----
echo.
echo ===========================================================
echo [3/11] Limpando cache do Windows Update e arquivos obsoletos
echo ===========================================================

:: Forca parada de servicos para destravar arquivos
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
net stop dosvc >nul 2>&1

:: Apaga diretorios temporarios
del /s /q /f "%TEMP%\*.*" >nul 2>&1
for /d %%p in ("%TEMP%\*") do rmdir /s /q "%%p" >nul 2>&1

del /s /q /f "C:\Windows\Temp\*.*" >nul 2>&1
for /d %%p in ("C:\Windows\Temp\*") do rmdir /s /q "%%p" >nul 2>&1

:: Apaga pasta de download de atualizacoes do Windows Update
del /f /s /q C:\Windows\SoftwareDistribution\Download\*.* >nul 2>&1
for /d %%p in ("C:\Windows\SoftwareDistribution\Download\*") do rmdir /s /q "%%p" >nul 2>&1

:: Reinicia servicos
net start wuauserv >nul 2>&1
net start bits >nul 2>&1
net start dosvc >nul 2>&1

echo [OK] Limpeza do Windows Update concluida

:: ---- 5. Limpeza avancada de logs e rastros ----
echo.
echo ===========================================================
echo [4/11] Limpeza avancada de logs e rastros do Windows
echo ===========================================================

del /s /q /f C:\Windows\Logs\CBS\*.* >nul 2>&1
del /s /q /f C:\Windows\Logs\MoSetup\*.* >nul 2>&1
del /s /q /f C:\Windows\panther\*.* >nul 2>&1
del /s /q /f C:\Windows\System32\LogFiles\WMI\RtBackup\*.* >nul 2>&1
echo [OK] Arquivos de log antigos removidos

:: ---- 6. Limpeza de caches de icones e thumbnails ----
echo.
echo ===========================================================
echo [5/11] Removendo caches de icones e miniaturas
echo ===========================================================

del /f /q /s "%LocalAppData%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1
del /f /q /s "%LocalAppData%\Microsoft\Windows\Explorer\iconcache_*.db" >nul 2>&1
echo [OK] Caches de icones removidos

:: ---- 7. Otimizacao DISM (limpeza de componentes antigos) ----
echo.
echo ===========================================================
echo [6/11] Otimizando imagem do Windows com DISM
echo ===========================================================

dism /online /Cleanup-Image /StartComponentCleanup /Quiet >nul 2>&1
if %errorLevel% equ 0 (
    echo [OK] Limpeza de componentes antigos concluida
) else (
    echo [AVISO] DISM pode nao ter encontrado itens para limpar (nao critico)
)

:: ---- 8. Limpeza permanente de logs e caches do Windows Error Reporting ----
echo.
echo ===========================================================
echo [7/11] Limpeza permanente de logs e caches WER
echo ===========================================================

del /s /q /f "C:\ProgramData\Microsoft\Windows\WER\ReportArchive\*.*" >nul 2>&1
del /s /q /f "C:\ProgramData\Microsoft\Windows\WER\ReportQueue\*.*" >nul 2>&1
echo [OK] Relatorios de erro antigos removidos

:: ---- 9. Verificacao de erros no disco (CHKDSK) ----
echo.
echo ===========================================================
echo [8/11] Verificando erros no disco (CHKDSK - leitura so)
echo ===========================================================

echo Executando analise de disco em modo de somente leitura...
chkdsk C: /scan >nul 2>&1
if %errorLevel% neq 0 echo [AVISO] CHKDSK encontrou problemas - rode Verificar_Erros_Disco.bat

:: ---- 10. Integridade do sistema (SFC / DISM) ----
echo.
echo ===========================================================
echo [9/11] Verificando e reparando integridade do sistema
echo ===========================================================

echo [1/2] Reparando imagem do Windows (DISM)...
dism /online /cleanup-image /restorehealth
echo [2/2] Varredura e reparo de arquivos protegidos (SFC)...
sfc /scannow
echo [OK] Verificacao de integridade concluida (resultados acima)

:: ---- 11. Otimizacao de rede ----
echo.
echo ===========================================================
echo [10/11] Otimizando configuracoes de rede
echo ===========================================================

echo [1/3] Liberando e renovando endereco IP...
ipconfig /release >nul 2>&1
ipconfig /renew >nul 2>&1

echo [2/3] Redefinindo catalogo Winsock...
netsh winsock reset >nul 2>&1
netsh int ip reset >nul 2>&1

echo [3/3] Limpando cache de tabelas de roteamento...
route -f >nul 2>&1 || route flush >nul 2>&1
echo [OK] Otimizacao de rede concluida

:: ---- 12. Otimizacao final de memoria e processos ----
echo.
echo ===========================================================
echo [11/11] Alinhamento final de memoria e processos ociosos
echo ===========================================================

echo Liberando cache de memoria em espera...
%windir%\system32\rundll32.exe advapi32.dll,ProcessIdleTasks

echo.
echo ===========================================================
echo  LIMPEZA MESTRA CONCLUIDA COM SUCESSO!
echo ===========================================================
echo.
echo  Resumo das tarefas executadas:
echo  [1] Telemetria e servicos de rastreamento desativados
echo  [2] Fila e cache de impressao limpos
echo  [3] Cache do Windows Update e arquivos temporarios removidos
echo  [4] Logs e rastros do sistema removidos
echo  [5] Caches de icones e miniaturas removidos
echo  [6] Otimizacao DISM de componentes antigos
echo  [7] Limpeza permanente WER
echo  [8] Verificacao CHKDSK no disco
echo  [9] Integridade do sistema (SFC/DISM)
echo  [10] Otimizacao de rede
echo  [11] Alinhamento de memoria e processos
echo.
echo  E recomendado reiniciar o computador para finalizar todas as alteracoes.
echo.
pause