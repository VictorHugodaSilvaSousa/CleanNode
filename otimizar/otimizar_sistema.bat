@echo off
:: ===========================================================
:: OTIMIZAR SISTEMA: MEMORIA, LOGS E CACHES DO WINDOWS
:: Versao corrigida com verificacao de admin e comandos consistentes
:: ===========================================================

:: ---- Verificacao de privilegios ----
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERRO: Este script requer privilegios de ADMINISTRADOR.
    echo Execute clicando com o botao direito e selecione "Executar como administrador".
    pause
    exit /b
)

echo.
echo ===========================================================
echo OTIMIZANDO MEMORIA, LOGS E CACHES DO WINDOWS
echo ===========================================================

echo [1/3] Apagando relatorios de erros antigos (WER)...
del /s /q /f "C:\ProgramData\Microsoft\Windows\WER\ReportArchive\*.*" >nul 2>&1
del /s /q /f "C:\ProgramData\Microsoft\Windows\WER\ReportQueue\*.*" >nul 2>&1
echo [OK] Relatorios WER removidos

echo [2/3] Atualizando cache de icones do Windows Explorer...
del /f /q /s "%LocalAppData%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1
del /f /q /s "%LocalAppData%\Microsoft\Windows\Explorer\iconcache_*.db" >nul 2>&1
echo [OK] Caches de icones removidos

echo [3/3] Forcando alinhamento de tarefas ociosas (ProcessIdleTasks)..
Rundll32.exe advapi32.dll,ProcessIdleTasks
echo [OK] ProcessIdleTasks executado

echo.
echo ===========================================================
echo SISTEMA OTIMIZADO COM SUCESSO!
echo ===========================================================
echo.
pause