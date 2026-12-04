@echo off
cd /d "C:\"

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo ERRO: clique com o botao direito e escolha "Executar como administrador".
    pause
    exit /b 1
)

echo ==========================================
echo LIMPANDO LOGS DO WINDOWS
echo ==========================================
echo ATENCAO: o Visualizador de Eventos ficara vazio.
echo Se estiver investigando algum erro, nao execute este script.
echo.
pause

echo [1/3] Limpando todos os logs do Visualizador de Eventos...
for /f "delims=" %%e in ('wevtutil el') do wevtutil cl "%%e" >nul 2>&1

echo [2/3] Apagando logs do CBS e do Windows Update...
del /f /q "C:\Windows\Logs\CBS\*.log" >nul 2>&1
del /f /q "C:\Windows\Logs\DISM\*.log" >nul 2>&1
del /s /q /f "C:\Windows\Logs\WindowsUpdate\*.*" >nul 2>&1

echo [3/3] Apagando logs de instalacao antigos...
del /f /q "C:\Windows\*.log" >nul 2>&1
del /f /q "C:\Windows\Panther\*.log" >nul 2>&1

echo.
echo ==========================================
echo LOGS LIMPOS COM SUCESSO!
echo ==========================================
pause
