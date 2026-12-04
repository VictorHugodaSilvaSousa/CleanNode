@echo off
:: ===========================================================
:: LIMPAR OUTROS ARQUIVOS INVISIVEIS DO SISTEMA
:: Versao corrigida com limpeza mais abrangante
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
echo LIMPENDO ARQUIVOS DA CATEGORIA "OUTROS" (SEGURO)
echo ===========================================================
echo.

echo [1/3] Limpando arquivos temporarios do Windows Installer...
:: O cache do Windows Installer tem muitas extensoes, limpamos arquivos temporarios
:: Removemos arquivos .tmp e tambem limpamos a pasta de forma mais segura
:: A pasta C:\Windows\Installer contem os arquivos de instalacao originais,
:: remove-los completamente pode impedir desinstalacoes futuras, entao apenas limpamos cache
del /s /q /f "C:\Windows\Installer\*.tmp" >nul 2>&1
echo [OK] Limpeza parcial de cache do Windows Installer (arquivos .tmp)

echo [2/3] Limpando Cache de Otimizacao de Entrega do Windows Update...
net stop wuauserv >nul 2>&1
net stop dosvc >nul 2>&1
del /s /q /f "C:\Windows\SoftwareDistribution\DeliveryOptimization\*.*" >nul 2>&1
for /d %%p in ("C:\Windows\SoftwareDistribution\DeliveryOptimization\*") do rmdir /s /q "%%p" >nul 2>&1
net start dosvc >nul 2>&1
net start wuauserv >nul 2>&1
echo [OK] Cache de Delivery Optimization removido

echo [3/3] Apagando logs redundantes de telemetria do sistema...
del /s /q /f "C:\Windows\System32\LogFiles\WMI\RtBackup\*.*" >nul 2>&1
if %errorLevel% equ 0 (
    echo [OK] Logs de telemetria removidos
) else (
    echo [AVISO] Nenhum arquivo de log encontrado (ignorado)
)

echo.
echo ===========================================================
echo LIMPEZA CONCLUIDA COM SUCESSO!
echo ===========================================================
echo.
pause