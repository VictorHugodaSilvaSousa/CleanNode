@echo off
:: ===========================================================
:: ANALISANDO INTEGRIDADE DOS ARQUIVOS (SFC E DISM)
:: Versao corrigida com melhor fluxo e relatos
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
echo ANALISANDO INTEGRIDADE DOS ARQUIVOS (SFC E DISM)
echo ===========================================================
echo ATENCAO: Este processo e profundo e pode demorar alguns minutos.
echo.

echo [1/2] Corrigindo a imagem do Windows com os servidores Microsoft (DISM)...
dism /online /cleanup-image /restorehealth
echo.
echo [2/2] Varrendo e reparando arquivos protegidos do sistema (SFC)...
sfc /scannow

echo.
echo ===========================================================
echo CONCLUIDO! VERIFIQUE OS RESULTADOS ACIMA.
echo ===========================================================
echo.
echo  Dicas:
echo  - Se o SFC diz que nao pode reparar alguns arquivos, execute novamente
echo  - O DISM deve ser concluido primeiro antes de novos intentos SFC
echo  - Reinicie o computador apos a conclusao para melhores resultados
echo.
pause