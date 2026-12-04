@echo off
:: ===========================================================
:: DIAGNOSTICO DE INICIALIZACAO
:: Lista programas que iniciam com o Windows (nao exige admin)
:: ===========================================================

set "OUTPUT_FILE=%USERPROFILE%\Desktop\programas_inicializacao.txt"

echo.
echo Verificando programas que iniciam com o Windows...

powershell -NoProfile -ExecutionPolicy Bypass -Command "$o=$env:OUTPUT_FILE; '=== PROGRAMAS QUE INICIAM COM O WINDOWS ===','Gerado em: '+(Get-Date),'' | Set-Content $o -Encoding UTF8; Get-CimInstance Win32_StartupCommand | Sort-Object Location,Name | Format-List Name,Command,Location,User | Out-String -Width 250 | Add-Content $o -Encoding UTF8; Get-ScheduledTask | Where-Object { $_.Triggers.CimClass.CimClassName -match 'Logon|Boot' -and $_.State -ne 'Disabled' } | Select-Object TaskPath,TaskName | Format-Table -AutoSize | Out-String -Width 250 | Add-Content $o -Encoding UTF8"

echo.
echo ===========================================================
echo CONCLUIDO! Relatorio salvo em:
echo %OUTPUT_FILE%
echo ===========================================================
pause
