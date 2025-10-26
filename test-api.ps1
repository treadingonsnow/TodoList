# TodoList API 测试脚本 (PowerShell版本)

$BaseURL = "http://localhost:8080/api/todos"

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "TodoList API 测试" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# 1. 创建待办事项
Write-Host "1. 创建待办事项..." -ForegroundColor Yellow

$todo1 = @{
    title = "学习 Kubernetes"
    description = "完成 K8s 基础教程"
    completed = $false
    priority = "HIGH"
    dueDate = "2025-10-30T18:00:00"
} | ConvertTo-Json

$todo2 = @{
    title = "编写项目文档"
    description = "完成 README 文档编写"
    completed = $false
    priority = "MEDIUM"
    dueDate = "2025-10-28T12:00:00"
} | ConvertTo-Json

$todo3 = @{
    title = "代码审查"
    description = "审查团队代码"
    completed = $true
    priority = "LOW"
    dueDate = "2025-10-25T15:00:00"
} | ConvertTo-Json

try {
    $response1 = Invoke-RestMethod -Uri $BaseURL -Method Post -Body $todo1 -ContentType "application/json"
    Write-Host "创建成功: $($response1.title)" -ForegroundColor Green
    $response1 | ConvertTo-Json -Depth 3
    Write-Host ""

    $response2 = Invoke-RestMethod -Uri $BaseURL -Method Post -Body $todo2 -ContentType "application/json"
    Write-Host "创建成功: $($response2.title)" -ForegroundColor Green
    $response2 | ConvertTo-Json -Depth 3
    Write-Host ""

    $response3 = Invoke-RestMethod -Uri $BaseURL -Method Post -Body $todo3 -ContentType "application/json"
    Write-Host "创建成功: $($response3.title)" -ForegroundColor Green
    $response3 | ConvertTo-Json -Depth 3
    Write-Host ""

    # 2. 获取所有待办事项
    Write-Host "2. 获取所有待办事项..." -ForegroundColor Yellow
    $allTodos = Invoke-RestMethod -Uri $BaseURL -Method Get
    $allTodos | ConvertTo-Json -Depth 3
    Write-Host ""

    # 3. 获取待办事项总数
    Write-Host "3. 获取待办事项总数..." -ForegroundColor Yellow
    $count = Invoke-RestMethod -Uri "$BaseURL/count" -Method Get
    $count | ConvertTo-Json
    Write-Host ""

    # 4. 按完成状态查询
    Write-Host "4. 查询未完成的待办事项..." -ForegroundColor Yellow
    $incomplete = Invoke-RestMethod -Uri "$BaseURL/status/false" -Method Get
    $incomplete | ConvertTo-Json -Depth 3
    Write-Host ""

    Write-Host "5. 查询已完成的待办事项..." -ForegroundColor Yellow
    $completed = Invoke-RestMethod -Uri "$BaseURL/status/true" -Method Get
    $completed | ConvertTo-Json -Depth 3
    Write-Host ""

    # 6. 按优先级查询
    Write-Host "6. 查询高优先级待办事项..." -ForegroundColor Yellow
    $highPriority = Invoke-RestMethod -Uri "$BaseURL/priority/HIGH" -Method Get
    $highPriority | ConvertTo-Json -Depth 3
    Write-Host ""

    # 7. 搜索待办事项
    Write-Host "7. 搜索包含 'Kubernetes' 的待办事项..." -ForegroundColor Yellow
    $searchResult = Invoke-RestMethod -Uri "$BaseURL/search?title=Kubernetes" -Method Get
    $searchResult | ConvertTo-Json -Depth 3
    Write-Host ""

    # 8. 健康检查
    Write-Host "8. 健康检查..." -ForegroundColor Yellow
    $health = Invoke-RestMethod -Uri "http://localhost:8080/actuator/health" -Method Get
    $health | ConvertTo-Json -Depth 3
    Write-Host ""

    Write-Host "======================================" -ForegroundColor Green
    Write-Host "测试完成!" -ForegroundColor Green
    Write-Host "======================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "现在可以访问 http://localhost:8080/api/todos 查看所有待办事项" -ForegroundColor Cyan

} catch {
    Write-Host "错误: $_" -ForegroundColor Red
    Write-Host "详细信息: $($_.Exception.Message)" -ForegroundColor Red
}
