@echo off
:: ===========================================================
:: OTIMIZAR REDE: limpa DNS, renova o IP e reinicia a pilha de rede
:: ATENCAO: a conexao cai por alguns segundos. Winsock/IP reset
:: so valem apos reiniciar o computador.
:: ===========================================================
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERRO: execute como ADMINISTRADOR ^(botao direito - Executar como administrador^).
    pause
    exit /b 1
)

echo.
echo [1/4] Limpando cache de DNS...
ipconfig /flushdns >nul 2>&1
echo [2/4] Redefinindo catalogo Winsock e pilha IP...
netsh winsock reset >nul 2>&1
if %errorLevel% equ 0 ( echo   [OK] Winsock ) else ( echo   [ERRO] Winsock )
netsh int ip reset >nul 2>&1
if %errorLevel% equ 0 ( echo   [OK] Pilha IP ) else ( echo   [AVISO] Pilha IP: sem alteracao )
echo [3/4] Limpando tabela ARP...
netsh interface ip delete arpcache >nul 2>&1
echo [4/4] Renovando endereco IP...
ipconfig /release >nul 2>&1
ipconfig /renew >nul 2>&1
if %errorLevel% equ 0 ( echo   [OK] IP renovado ) else ( echo   [ERRO] Nao foi possivel renovar o IP )

echo.
echo ===========================================================
echo  CONCLUIDO. Reinicie o computador para aplicar o reset de rede.
echo ===========================================================
pause
