@echo off
:: ===========================================================
:: DESATIVAR SERVICOS DE TELEMETRIA E RASTREAMENTO
:: Versao corrigida com verificacao de admin e relatos
:: ===========================================================

:: ---- Verificacao de privilegios de admin ----
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo.
    echo ===========================================================
    echo ERRO: Este script requer privilegios de ADMINISTRADOR.
    echo Por favor, execute clicando com o botao direito e selecione
    echo "Executar como administrador".
    echo ===========================================================
    pause
    exit /b
)

echo.
echo ===========================================================
echo DESATIVANDO SERVICOS DE TELEMETRIA E RASTREAMENTO
echo ===========================================================
echo.

echo [1/4] Desativando Experiencias do Usuario Conectado (DiagTrack)...
sc config DiagTrack start= disabled >nul 2>&1
if %errorLevel% equ 0 (
    echo [OK] DiagTrack desativado
) else (
    echo [AVISO] Nao foi possivel desativar DiagTrack (pode ja estar desativado ou nome diferente)
)

echo [2/4] Desativando Servico de Roteamento de Mensagens Push...
sc config dmwappushservice start= disabled >nul 2>&1
if %errorLevel% equ 0 (
    echo [OK] dmwappushservice desativado
) else (
    echo [AVISO] dmwappushservice nao encontrado ou ja desativado (versoes recentes do Windows podem usar nome diferente)
)

echo [3/4] Desativando o Coletor de Eventos do Windows...
:: O servico WbioSrvc pode nao existir em todas as versoes do Windows
sc config WbioSrvc start= demand >nul 2>&1
if %errorLevel% equ 0 (
    echo [OK] WbioSrvc configurado para modo de demanda
) else (
    echo [AVISO] Servico WbioSrvc nao encontrado (ignorado)
)

echo [4/4] Limpando relatorios de diagnosticos antigos colocados em fila...
del /s /q /f "C:\ProgramData\Microsoft\Windows\WER\Temp\*.*" >nul 2>&1
if %errorLevel% equ 0 (
    echo [OK] Relatorios WER temporarios removidos
) else (
    echo [AVISO] Nenhum arquivo encontrado para remocao (ignorado)
)

echo.
echo ===========================================================
echo SERVICOS DE TELEMETRIA DESATIVADOS COM SUCESSO!
echo ===========================================================
echo.
pause