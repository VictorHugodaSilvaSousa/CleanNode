@echo off
:: ===========================================================
:: OTIMIZAR DISCOS: TRIM em SSD / desfragmentacao em HDD
:: (defrag /O escolhe o metodo certo para cada tipo de disco)
:: ===========================================================
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERRO: execute como ADMINISTRADOR ^(botao direito - Executar como administrador^).
    pause
    exit /b 1
)

echo.
for /f "usebackq" %%d in (`powershell -NoProfile -Command "Get-Volume | Where-Object { $_.DriveType -eq 'Fixed' -and $_.DriveLetter } | ForEach-Object { $_.DriveLetter }"`) do (
    echo === Otimizando %%d: ===
    defrag %%d: /O /U /V
    echo.
)

echo ===========================================================
echo  CONCLUIDO
echo ===========================================================
pause
