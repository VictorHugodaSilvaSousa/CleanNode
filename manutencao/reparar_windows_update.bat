@echo off
cd /d "C:\"

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo ERRO: clique com o botao direito e escolha "Executar como administrador".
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
net stop cryptsvc >nul 2>&1
net stop msiserver >nul 2>&1

echo [2/4] Removendo copias de seguranca antigas...
rmdir /s /q "C:\Windows\SoftwareDistribution.old" >nul 2>&1
rmdir /s /q "C:\Windows\System32\catroot2.old" >nul 2>&1

echo [3/4] Renomeando as pastas de cache do Windows Update...
ren "C:\Windows\SoftwareDistribution" SoftwareDistribution.old >nul 2>&1
ren "C:\Windows\System32\catroot2" catroot2.old >nul 2>&1

echo [4/4] Reiniciando servicos...
net start cryptsvc >nul 2>&1
net start bits >nul 2>&1
net start wuauserv >nul 2>&1
net start msiserver >nul 2>&1

echo.
echo ==========================================
echo CONCLUIDO! Abra o Windows Update e verifique novamente.
echo ==========================================
pause
