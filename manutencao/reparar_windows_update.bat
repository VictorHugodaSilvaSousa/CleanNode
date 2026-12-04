@echo off
cd /d "C:\"
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERRO: execute como ADMINISTRADOR ^(botao direito - Executar como administrador^).
    pause
    exit /b 1
)

echo ==========================================
echo REPARANDO COMPONENTES DO WINDOWS UPDATE
echo ==========================================
echo Use quando as atualizacoes travarem ou derem erro.
echo.

echo [1/4] Parando servicos...
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
net stop cryptsvc /y >nul 2>&1
net stop msiserver >nul 2>&1

echo [2/4] Removendo copias antigas (.old)...
rmdir /s /q "%SystemRoot%\SoftwareDistribution.old" >nul 2>&1
rmdir /s /q "%SystemRoot%\System32\catroot2.old" >nul 2>&1

echo [3/4] Renomeando as pastas de cache...
set "FALHOU=0"
ren "%SystemRoot%\SoftwareDistribution" SoftwareDistribution.old >nul 2>&1
if exist "%SystemRoot%\SoftwareDistribution\" set "FALHOU=1"
ren "%SystemRoot%\System32\catroot2" catroot2.old >nul 2>&1
if exist "%SystemRoot%\System32\catroot2\" set "FALHOU=1"

echo [4/4] Reiniciando servicos...
net start cryptsvc >nul 2>&1
net start bits >nul 2>&1
net start wuauserv >nul 2>&1
net start msiserver >nul 2>&1

echo.
echo ==========================================
if "%FALHOU%"=="1" (
    echo ERRO: nao foi possivel renomear alguma pasta ^(em uso^).
    echo Reinicie o computador e rode este script de novo.
) else (
    echo CONCLUIDO! Abra o Windows Update e verifique novamente.
)
echo ==========================================
pause
