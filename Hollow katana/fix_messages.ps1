# UTF-8 编码
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# 修复 player_state_nodes.cpp
$file = "C:\Users\墨家\source\repos\Hollow katana\Hollow katana\player_state_nodes.cpp"
Write-Host "Fixing player death message..."
$content = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)
$content = $content.Replace("战斗失败", "战斗失败")
$content = $content.Replace("你输了", "你还需要多加练习")
[System.IO.File]::WriteAllText($file, $content, [System.Text.Encoding]::UTF8)

# 修复 enemy_state_nodes.cpp
$file = "C:\Users\墨家\source\repos\Hollow katana\Hollow katana\enemy_state_nodes.cpp"
Write-Host "Fixing enemy death message..."
$content = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)
$content = $content.Replace("恭喜你，打败了BOSS", "恭喜你，打败了强大的敌人")
[System.IO.File]::WriteAllText($file, $content, [System.Text.Encoding]::UTF8)

# 修复 main.cpp
$file = "C:\Users\墨家\source\repos\Hollow katana\Hollow katana\main.cpp"
Write-Host "Fixing init fail message..."
$content = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)
$content = $content.Replace("初始化失败", "初始化失败")
[System.IO.File]::WriteAllText($file, $content, [System.Text.Encoding]::UTF8)

Write-Host "All messages fixed!"
