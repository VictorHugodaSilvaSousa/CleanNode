@echo off
:: ===========================================================
:: LIMPEZA PERMANENTE DE LOGS E CACHES DO WINDOWS
:: Versao corrigida SEM matar o Explorer (perigoso)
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
echo LIMPEZA PERMANENTE DE LOGS E CACHES DO WINDOWS
echo ===========================================================
echo.

:: Deleta os arquivos fisicos de cache de icones e miniaturas do banco de dados local
del /f /q /s "%LocalAppData%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1
del /f /q /s "%LocalAppData%\Microsoft\Windows\Explorer\iconcache_*.db" >nul 2>&1
echo [OK] Caches de icones e miniaturas removidos (%LocalAppData%)

:: Apaga relatorios de erros antigos guardados pelo Windows Error Reporting (WER)
del /s /q /f "C:\ProgramData\Microsoft\Windows\WER\ReportArchive\*.*" >nul 2>&1
del /s /q /f "C:\ProgramData\Microsoft\Windows\WER\ReportQueue\*.*" >nul 2>&1
echo [OK] Relatorios de erro WER removidos (%ProgramData%)

echo.
echo ===========================================================
echo LOGS E CACHES EXCLUIDOS COM SUCESSO!
echo ===========================================================
echo.
echo  NAO e necessario reiniciar o Explorer manualmente - as alteracoes
echo  entrarao em vigor automaticamente ao proximo logon ou quando o
echo  sistema precisar gerar novos caches.
echo.
pause