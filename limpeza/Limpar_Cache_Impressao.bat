@echo off
:: ===========================================================
:: LIMPAR CACHE DA FILA E DO SPOOLER DE IMPRESSAO
:: Versao corrigida com tratamento de erros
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
echo LIMPANDO FILA E CACHE DO SPOOLER DE IMPRESSAO
echo ===========================================================
echo.

echo [1/3] Interrompendo o servico de Spooler...
net stop spooler >nul 2>&1
if %errorLevel% equ 0 (
    echo [OK] Servico Spooler interrompido
) else (
    echo [AVISO] Servico Spooler ja estava interrompido (ignorado)
)

echo [2/3] Apagando arquivos temporarios de impressao presos no sistema...
del /q /f /s "%systemroot%\System32\Spool\Printers\*.*" >nul 2>&1
if %errorLevel% equ 0 (
    echo [OK] Arquivos de impressao removidos
) else (
    echo [AVISO] Nenhum arquivo encontrado ou permissao negada (ignorado)
)

echo [3/3] Reiniciando o servico de Spooler...
net start spooler >nul 2>&1
if %errorLevel% equ 0 (
    echo [OK] Servico Spooler reiniciado com sucesso
) else (
    echo [ERRO] Nao foi possivel reiniciar o servico Spooler
    echo Verifique se nao ha trabalhos de impressao presos ou reinicie manualmente
)

echo.
echo ===========================================================
echo FILA DE IMPRESSAO LIMPA E REINICIADA!
echo ===========================================================
echo.
pause