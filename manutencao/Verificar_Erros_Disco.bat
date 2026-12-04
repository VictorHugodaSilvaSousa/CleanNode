@echo off
:: ===========================================================
:: VERIFICAR ERROS NO DISCO (CHKDSK)
:: Versao corrigida com parametros adequados
:: ===========================================================

:: ---- Verificacao de privilegios ----
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERRO: Este script requer privilegios de ADMINISTRADOR para executar CHKDSK.
    echo Execute clicando com o botao direito e selecione "Executar como administrador".
    pause
    exit /b
)

echo.
echo ===========================================================
echo DIAGNOSTICO PREVENTIVO DE ERROS NO DISCO
echo ===========================================================
echo Executando CHKDSK em modo de analise (Seguro)...
echo.

chkdsk C: /scan

echo.
echo ===========================================================
echo ANALISE CONCLUIDA!
echo ===========================================================
echo Se foram exibidos erros, rode manualmente "chkdsk C: /f"
echo (pede reinicializacao e roda antes do Windows iniciar).
echo.
pause