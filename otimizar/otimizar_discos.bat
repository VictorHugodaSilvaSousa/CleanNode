@echo off
:: ===========================================================
:: OTIMIZAR O SSD (COMANDO TRIM)
:: Versao corrigida com verificacao de admin
:: ===========================================================

:: ---- Verificacao de privilegios ----
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERRO: Este script requer privilegios de ADMINISTRADOR.
    echo Execute clicando com o botao direito e selecione "Executar como administrador".
    pause
    exit /b
)

echo.
echo ===========================================================
echo OTIMIZANDO O SSD (COMANDO TRIM)
echo ===========================================================
echo Rodando defrag /O /U no disco C:...
echo Aguarde um momento...
echo.

defrag C: /O /U /V

echo.
echo ===========================================================
echo PROCESSO CONCLUIDO!
echo ===========================================================
echo.
pause