@echo off
:: ===========================================================
:: LIMPEZA AUTOMATICA WINDOWS UPDATE E ARQUIVOS TEMPORARIOS
:: Versao corrigida com melhor tratamento de servicos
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
echo EXECUTANDO TAREFAS DE LIMPEZA INTERNA DO WINDOWS
echo ===========================================================

echo [1/5] Limpando Cache de DNS...
ipconfig /flushdns >nul
echo [OK] Cache de DNS flushado

echo [2/5] Apagando arquivos temporarios do usuario...
del /s /q /f "%TEMP%\*.*" >nul 2>&1
for /d %%p in ("%TEMP%\*") do rmdir /s /q "%%p" >nul 2>&1
echo [OK] Arquivos temporarios do usuario removidos

echo [3/5] Apagando arquivos temporarios do sistema...
del /s /q /f "C:\Windows\Temp\*.*" >nul 2>&1
for /d %%p in ("C:\Windows\Temp\*") do rmdir /s /q "%%p" >nul 2>&1
echo [OK] Arquivos temporarios do sistema removidos

echo [4/5] Limpando atualizacoes antigas e obsoletas...
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
del /f /s /q C:\Windows\SoftwareDistribution\Download\*.* >nul 2>&1
for /d %%p in ("C:\Windows\SoftwareDistribution\Download\*") do rmdir /s /q "%%p" >nul 2>&1
net start wuauserv >nul 2>&1
net start bits >nul 2>&1
echo [OK] Atualizacoes antigas removidas

echo [5/5] Reduzindo armazenamento de componentes antigos (DISM)...
dism /online /Cleanup-Image /StartComponentCleanup /Quiet >nul 2>&1
if %errorLevel% equ 0 (
    echo [OK] Limpeza DISM concluida
) else (
    echo [AVISO] DISM nao encontrou itens para limpar ou encontrou erro (verifique manualmente)
)

echo [STATUS] Executando Limpeza de Disco Nativa (cleanmgr)...
cleanmgr /sagerun:1

echo.
echo ===========================================================
echo PROCESSO CONCLUIDO COM SUCESSO!
echo ===========================================================
echo.
pause