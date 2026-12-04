@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"

net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Pedindo privilegios de administrador...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:main
cls
echo ==========================================
echo  SCRIPTS DE LIMPEZA E OTIMIZACAO
echo ==========================================
echo  1 - Agente de lentidao (automatico)
echo  2 - Otimizar
echo  3 - Limpeza segura
echo  4 - Manutencao e diagnostico
echo  5 - Limpeza DEFINITIVA (irreversivel)
echo  0 - Sair
echo.
choice /c 123450 /n /m "Escolha: "
set "op=%errorlevel%"
if %op%==6 exit /b
set "dir="
if %op%==1 set "dir=agente"
if %op%==2 set "dir=otimizar"
if %op%==3 set "dir=limpeza"
if %op%==4 set "dir=manutencao"
if %op%==5 set "dir=limpeza-definitiva"

:lista
cls
echo === %dir% ===
set n=0
for %%f in ("%dir%\*.bat") do (
    set /a n+=1
    set "f!n!=%%f"
    echo  !n! - %%~nf
)
echo  0 - Voltar
echo.
set "sel="
set /p "sel=Numero: "
if "%sel%"=="0" goto main
if not defined f%sel% goto lista
if "%dir%"=="limpeza-definitiva" (
    echo.
    echo ATENCAO: esta acao NAO pode ser desfeita.
    choice /c SN /n /m "Continuar? (S/N): "
    if errorlevel 2 goto lista
)
call "!f%sel%!"
cd /d "%~dp0"
goto lista
