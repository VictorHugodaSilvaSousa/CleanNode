@echo off
:: ===========================================================
:: LIMPEZA AVANCADA DE LOGS E RASTROS DO WINDOWS
:: Versao corrigida com caminhos mais seguros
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
echo LIMPEZA AVANCADA DE LOGS E RASTROS DO WINDOWS
echo ===========================================================
echo.

echo [1/3] Apagando arquivos de log de atualizacoes antigas...
del /s /q /f C:\Windows\Logs\CBS\*.* >nul 2>&1
del /s /q /f C:\Windows\Logs\MoSetup\*.* >nul 2>&1
echo [OK] Arquivos de log CBS e MoSetup removidos

echo [2/3] Limpando arquivos de instalacoes antigas do Windows...
del /s /q /f C:\Windows\panther\*.* >nul 2>&1
echo [OK] Pasta Panther limpa (arquivos de instalacao)

echo [3/3] Apagando logs de telemetria acumulados...
del /s /q /f C:\Windows\System32\LogFiles\WMI\RtBackup\*.* >nul 2>&1
echo [OK] Logs WMI removidos

echo.
echo ===========================================================
echo LOGS E CACHES APAGADOS COM SUCESSO!
echo ===========================================================
echo.
pause