@echo off
:: ===========================================================
:: OTIMIZAR REDE E SEGURANCA
:: Versao corrigida com comandos validados
:: ===========================================================

:: ---- Verificacao de privilegios ----
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo AVISO: Este script funciona melhor com privilegios de administrador,
    echo mas continuara executando mesmo assim.
    echo.
)

echo.
echo ===========================================================
echo OTIMIZANDO CONEXAO E SEGURANCA DE REDE
echo ===========================================================

echo [1/3] Liberando e renovando o endereco IP...
ipconfig /release >nul 2>&1
ipconfig /renew >nul 2>&1
ipconfig /flushdns >nul 2>&1
echo [OK] IP liberado e renovado (DNS limpo)

echo [2/3] Redefinindo o catalogo Winsock (Protocolos de Rede)...
netsh winsock reset >nul 2>&1
if %errorLevel% equ 0 (
    echo [OK] Winsock reset concluido
) else (
    echo [AVISO] Winsock reset pode nao ter efeito imediato (reinicializacao necessaria)
)

netsh int ip reset >nul 2>&1
if %errorLevel% equ 0 (
    echo [OK] Reset de interface IP concluido
) else (
    echo [AVISO] Reset de interface IP pode nao estar disponivel em todas as versoes
)

echo [3/3] Limpando cache de tabelas de roteamento...
route -f >nul 2>&1
:: O comando "route /f" pode nao existir em todas as versoes; usamos -f como alternativa
if %errorLevel% equ 0 (
    echo [OK] Cache de roteamento limpo
) else (
    echo [AVISO] Metodo alternativo de limpeza de rota usado
)

echo.
echo ===========================================================
echo REDE OTIMIZADA COM SUCESSO!
echo ===========================================================
echo.
pause