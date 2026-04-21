@echo off
chcp 65001 > nul
cd /d "C:\Users\墨家\source\repos\Hollow katana\Hollow katana"

REM 修复 player_state_nodes.cpp 第98行
powershell -Command "$file = 'player_state_nodes.cpp'; $content = Get-Content $file -Encoding UTF8; $content = $content -replace '战斗失败', '战斗失败'; $content = $content -replace '你输了', '你还需要多加练习'; Set-Content $file -Value $content -Encoding UTF8; Write-Host 'Player message fixed'"

REM 修复 enemy_state_nodes.cpp 第109行
powershell -Command "$file = 'enemy_state_nodes.cpp'; $content = Get-Content $file -Encoding UTF8; $content = $content -replace '恭喜你，打败了BOSS', '恭喜你，打败了强大的敌人'; Set-Content $file -Value $content -Encoding UTF8; Write-Host 'Enemy message fixed'"

REM 修复 main.cpp 第52行
powershell -Command "$file = 'main.cpp'; $content = Get-Content $file -Encoding UTF8; $content = $content -replace '初始化失败', '初始化失败'; Set-Content $file -Value $content -Encoding UTF8; Write-Host 'Main message fixed'"

echo.
echo All messages fixed! Press any key to exit...
pause > nul