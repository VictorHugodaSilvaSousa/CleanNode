@echo off
cd /d "C:\"

echo ==========================================
echo LIMPANDO CACHE DE APLICATIVOS
echo ==========================================
echo Feche os aplicativos antes de continuar.
echo.
pause

echo [Discord]
call :apagar "%AppData%\discord\Cache"
call :apagar "%AppData%\discord\Code Cache"
call :apagar "%AppData%\discord\GPUCache"

echo [Slack]
call :apagar "%AppData%\Slack\Cache"
call :apagar "%AppData%\Slack\Code Cache"
call :apagar "%AppData%\Slack\GPUCache"

echo [Visual Studio Code]
call :apagar "%AppData%\Code\Cache"
call :apagar "%AppData%\Code\CachedData"
call :apagar "%AppData%\Code\GPUCache"

echo [Microsoft Office]
call :apagar "%LocalAppData%\Microsoft\Office\16.0\OfficeFileCache"

echo [Cache de miniaturas do Windows]
del /f /q /s "%LocalAppData%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1

echo.
echo ==========================================
echo CACHE DOS APLICATIVOS LIMPO!
echo ==========================================
pause
exit /b

:apagar
if exist "%~1" (
    echo   limpando %~nx1
    rmdir /s /q "%~1" >nul 2>&1
) else (
    echo   ignorado - nao encontrado: %~nx1
)
goto :eof
