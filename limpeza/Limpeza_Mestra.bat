@echo off
:: ===========================================================
:: LIMPEZA MESTRA - roda as limpezas SEGURAS em sequencia
:: Nao apaga logs, Prefetch, Windows.old nem arquivos do usuario.
:: ===========================================================
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERRO: execute como ADMINISTRADOR ^(botao direito - Executar como administrador^).
    pause
    exit /b 1
)

echo.
echo ===========================================================
echo  LIMPEZA MESTRA
echo ===========================================================

echo [1/9] Temporarios do usuario...
del /s /q /f "%TEMP%\*.*" >nul 2>&1
for /d %%p in ("%TEMP%\*") do rmdir /s /q "%%p" >nul 2>&1

echo [2/9] Temporarios do sistema...
del /s /q /f "%SystemRoot%\Temp\*.*" >nul 2>&1
for /d %%p in ("%SystemRoot%\Temp\*") do rmdir /s /q "%%p" >nul 2>&1

echo [3/9] Fila do spooler de impressao...
net stop spooler >nul 2>&1
del /q /f /s "%SystemRoot%\System32\Spool\Printers\*.*" >nul 2>&1
net start spooler >nul 2>&1

echo [4/9] Cache de download do Windows Update...
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
net stop dosvc >nul 2>&1
del /f /s /q "%SystemRoot%\SoftwareDistribution\Download\*.*" >nul 2>&1
for /d %%p in ("%SystemRoot%\SoftwareDistribution\Download\*") do rmdir /s /q "%%p" >nul 2>&1
net start bits >nul 2>&1
net start wuauserv >nul 2>&1
net start dosvc >nul 2>&1

echo [5/9] Relatorios de erro do Windows (WER)...
del /s /q /f "%ProgramData%\Microsoft\Windows\WER\ReportArchive\*.*" >nul 2>&1
del /s /q /f "%ProgramData%\Microsoft\Windows\WER\ReportQueue\*.*" >nul 2>&1
del /s /q /f "%ProgramData%\Microsoft\Windows\WER\Temp\*.*" >nul 2>&1

echo [6/9] Cache de miniaturas e icones...
del /f /q /s "%LocalAppData%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1
del /f /q /s "%LocalAppData%\Microsoft\Windows\Explorer\iconcache_*.db" >nul 2>&1

echo [7/9] Componentes antigos do Windows (DISM, pode demorar)...
dism /online /Cleanup-Image /StartComponentCleanup /Quiet
if %errorLevel% neq 0 echo   [AVISO] DISM retornou erro %errorLevel% ^(nao critico^)

echo [8/9] Cache de DNS...
ipconfig /flushdns >nul 2>&1

echo [9/9] Verificando o disco (CHKDSK somente leitura)...
chkdsk %SystemDrive% /scan
if %errorLevel% neq 0 echo   [AVISO] CHKDSK encontrou problemas - rode manutencao\Verificar_Erros_Disco.bat

echo.
choice /c SN /n /m "Rodar tambem a verificacao de integridade DISM + SFC (demora ~20 min)? (S/N): "
if %errorLevel%==1 (
    dism /online /cleanup-image /restorehealth
    sfc /scannow
)

echo.
echo ===========================================================
echo  LIMPEZA MESTRA CONCLUIDA
echo ===========================================================
pause
