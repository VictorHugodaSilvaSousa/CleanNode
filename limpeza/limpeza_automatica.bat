@echo off
:: ===========================================================
:: LIMPEZA AUTOMATICA: temporarios, cache do Windows Update e Limpeza de Disco
:: ===========================================================
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERRO: execute como ADMINISTRADOR ^(botao direito - Executar como administrador^).
    pause
    exit /b 1
)

echo.
echo [1/5] Cache de DNS...
ipconfig /flushdns >nul 2>&1

echo [2/5] Temporarios do usuario...
del /s /q /f "%TEMP%\*.*" >nul 2>&1
for /d %%p in ("%TEMP%\*") do rmdir /s /q "%%p" >nul 2>&1

echo [3/5] Temporarios do sistema...
del /s /q /f "%SystemRoot%\Temp\*.*" >nul 2>&1
for /d %%p in ("%SystemRoot%\Temp\*") do rmdir /s /q "%%p" >nul 2>&1

echo [4/5] Atualizacoes baixadas do Windows Update...
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
del /f /s /q "%SystemRoot%\SoftwareDistribution\Download\*.*" >nul 2>&1
for /d %%p in ("%SystemRoot%\SoftwareDistribution\Download\*") do rmdir /s /q "%%p" >nul 2>&1
net start bits >nul 2>&1
net start wuauserv >nul 2>&1

echo [5/5] Limpeza de Disco do Windows (categorias seguras, sem Lixeira)...
:: cleanmgr /sagerun so executa o que foi marcado antes (StateFlags); marcamos aqui.
for %%k in ("Temporary Files" "Temporary Setup Files" "Update Cleanup" "Delivery Optimization Files" "Old ChkDsk Files" "Windows Error Reporting Files" "Thumbnail Cache") do (
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\%%~k" /v StateFlags0001 /t REG_DWORD /d 2 /f >nul 2>&1
)
cleanmgr /sagerun:1

echo.
echo ===========================================================
echo  CONCLUIDO
echo ===========================================================
pause
