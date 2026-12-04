@echo off
:: ===========================================================
:: LIBERAR MEMORIA DE PROCESSOS OCIOSOS
:: Reduz o working set dos processos grandes (exceto o da janela ativa
:: e os do sistema). Seguro: o Windows devolve a memoria se o programa precisar.
:: ===========================================================

echo.
echo ===========================================================
echo LIBERANDO MEMORIA DE PROCESSOS OCIOSOS
echo ===========================================================
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\agente\Agente_Lentidao.ps1" -Agora
if %errorLevel% neq 0 echo [AVISO] Falha ao executar o agente.

echo.
echo ===========================================================
echo CONCLUIDO!
echo ===========================================================
echo.
pause
