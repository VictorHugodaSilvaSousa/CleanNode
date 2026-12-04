@echo off
cd /d "C:\"
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERRO: execute como ADMINISTRADOR ^(botao direito - Executar como administrador^).
    pause
    exit /b 1
)


:: Forca a parada do servico de atualizacoes para destravar os arquivos de cache de download
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1

:: Apaga fisicamente os diretorios temporarios do Windows e do Usuario
del /s /q /f "%TEMP%\*.*" >nul 2>&1
for /d %%p in ("%TEMP%\*") do rmdir /s /q "%%p" >nul 2>&1

del /s /q /f "C:\Windows\Temp\*.*" >nul 2>&1
for /d %%p in ("C:\Windows\Temp\*") do rmdir /s /q "%%p" >nul 2>&1

:: Apaga a pasta de downloads de atualizacoes do Windows Update (GigaBytes de lixo acumulado)
del /f /s /q C:\Windows\SoftwareDistribution\Download\*.* >nul 2>&1
for /d %%p in ("C:\Windows\SoftwareDistribution\Download\*") do rmdir /s /q "%%p" >nul 2>&1

:: Limpa o Prefetch (Historico de inicializacao de programas)
del /s /q /f "C:\Windows\Prefetch\*.*" >nul 2>&1

:: Reinicia os servicos essenciais de forma silenciosa
net start wuauserv >nul 2>&1
net start bits >nul 2>&1

echo ==========================================
echo    LIMPEZA FISICA CONCLUIDA NO DISCO C!
echo ==========================================
pause
