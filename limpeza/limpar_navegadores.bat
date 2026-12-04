@echo off
cd /d "C:\"

echo ==========================================
echo LIMPANDO CACHE DOS NAVEGADORES
echo ==========================================
echo Feche os navegadores antes de continuar.
echo Senhas, cookies e historico NAO sao apagados.
echo.
pause

call :chromium "Google Chrome" "%LocalAppData%\Google\Chrome\User Data"
call :chromium "Microsoft Edge" "%LocalAppData%\Microsoft\Edge\User Data"
call :chromium "Brave" "%LocalAppData%\BraveSoftware\Brave-Browser\User Data"

echo Limpando Firefox...
if exist "%LocalAppData%\Mozilla\Firefox\Profiles" (
    for /d %%p in ("%LocalAppData%\Mozilla\Firefox\Profiles\*") do (
        if exist "%%p\cache2" rmdir /s /q "%%p\cache2" >nul 2>&1
    )
) else (
    echo   nao encontrado
)

echo.
echo ==========================================
echo CACHE DOS NAVEGADORES LIMPO!
echo ==========================================
pause
exit /b

:chromium
echo Limpando %~1...
if not exist "%~2" (
    echo   nao encontrado
    goto :eof
)
for /d %%p in ("%~2\*") do (
    for %%c in ("Cache" "Code Cache" "GPUCache" "Service Worker\CacheStorage") do (
        if exist "%%p\%%~c" rmdir /s /q "%%p\%%~c" >nul 2>&1
    )
)
goto :eof
