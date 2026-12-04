@echo off
:: ===========================================================
:: DESATIVAR SERVICOS DE TELEMETRIA (DiagTrack e dmwappushservice)
:: Para reverter: sc config DiagTrack start= auto
:: ===========================================================
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERRO: execute como ADMINISTRADOR ^(botao direito - Executar como administrador^).
    pause
    exit /b 1
)

echo.
call :desativar DiagTrack "Experiencias do Usuario Conectado e Telemetria"
call :desativar dmwappushservice "Roteamento de Mensagens Push WAP"

echo Limpando relatorios de diagnostico em fila...
del /s /q /f "%ProgramData%\Microsoft\Windows\WER\Temp\*.*" >nul 2>&1

echo.
echo ===========================================================
echo  CONCLUIDO
echo ===========================================================
pause
exit /b

:desativar
sc query %1 >nul 2>&1
if %errorLevel% neq 0 (
    echo [AVISO] %~2: servico nao existe neste Windows
    goto :eof
)
sc stop %1 >nul 2>&1
sc config %1 start= disabled >nul 2>&1
if %errorLevel% equ 0 ( echo [OK] %~2 desativado ) else ( echo [ERRO] Nao foi possivel desativar %~2 )
goto :eof
