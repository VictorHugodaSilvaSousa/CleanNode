@echo off
cd /d "C:\"

echo ==========================================
echo RELATORIO DE ESPACO EM DISCO
echo ==========================================
echo.

echo --- ESPACO USADO E LIVRE POR UNIDADE ---
powershell -NoProfile -Command "Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Used -ne $null } | Select-Object Name,@{n='Usado_GB';e={[math]::Round($_.Used/1GB,1)}},@{n='Livre_GB';e={[math]::Round($_.Free/1GB,1)}} | Format-Table -AutoSize"

echo --- 15 MAIORES PASTAS DO SEU PERFIL (pode demorar) ---
powershell -NoProfile -Command "Get-ChildItem $env:USERPROFILE -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object { $s=(Get-ChildItem $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; [pscustomobject]@{Pasta=$_.Name;GB=[math]::Round($s/1GB,2)} } | Sort-Object GB -Descending | Select-Object -First 15 | Format-Table -AutoSize"

echo ==========================================
echo CONCLUIDO!
echo ==========================================
pause
