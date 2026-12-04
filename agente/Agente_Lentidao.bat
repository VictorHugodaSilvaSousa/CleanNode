@echo off
cd /d "%~dp0"
:menu
echo ==========================================
echo  AGENTE DE LENTIDAO (otimiza e limpa sozinho)
echo ==========================================
echo  1 - Instalar (inicia com o Windows)
echo  2 - Remover
echo  3 - Status e ultimo log
echo  4 - Agir agora (otimizar + limpeza segura)
echo  5 - Sair
echo.
choice /c 12345 /n /m "Escolha: "
if errorlevel 5 exit /b
if errorlevel 4 powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Agente_Lentidao.ps1" -Agora & goto fim
if errorlevel 3 powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Agente_Lentidao.ps1" -Status & goto fim
if errorlevel 2 powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Agente_Lentidao.ps1" -Remover & goto fim
if errorlevel 1 powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Agente_Lentidao.ps1" -Instalar & goto fim
:fim
echo.
pause
goto menu
