@echo off
cd /d "C:\"

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo ERRO: clique com o botao direito e escolha "Executar como administrador".
    pause
    exit /b 1
)

echo ==========================================
echo REMOVENDO VERSOES ANTERIORES DO WINDOWS
echo ==========================================
echo Procurando sobras de atualizacoes de versao...
echo.

set "ACHOU=0"
for %%d in ("C:\Windows.old" "C:\$WINDOWS.~BT" "C:\$WINDOWS.~WS" "C:\$WinREAgent") do (
    if exist "%%~d" (
        set "ACHOU=1"
        echo Encontrado: %%~d
    )
)

if "%ACHOU%"=="0" (
    echo Nenhuma sobra encontrada. Nada a fazer!
    echo.
    pause
    exit /b
)

echo.
echo ATENCAO: depois disso NAO sera mais possivel voltar para a versao
echo anterior do Windows. Se o PC esta funcionando bem, pode apagar.
choice /c SN /n /m "Deseja apagar essas pastas? (S/N): "
if errorlevel 2 exit /b

for %%d in ("C:\Windows.old" "C:\$WINDOWS.~BT" "C:\$WINDOWS.~WS" "C:\$WinREAgent") do (
    if exist "%%~d" (
        echo Apagando %%~d ...
        :: /d responde ao prompt: S no Windows em portugues, Y em ingles
        takeown /f "%%~d" /r /d s >nul 2>&1 || takeown /f "%%~d" /r /d y >nul 2>&1
        icacls "%%~d" /grant *S-1-5-32-544:F /t /c /q >nul 2>&1
        rmdir /s /q "%%~d" >nul 2>&1
    )
)

echo.
echo ==========================================
echo CONCLUIDO!
echo ==========================================
pause
