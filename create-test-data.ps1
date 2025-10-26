# Create test data for TodoList API

$BaseURL = "http://localhost:8080/api/todos"

Write-Host "Creating test todos..." -ForegroundColor Cyan

# Todo 1
$body1 = '{"title":"Learn Kubernetes","description":"Complete K8s basic tutorial","completed":false,"priority":"HIGH","dueDate":"2025-10-30T18:00:00"}'
Invoke-RestMethod -Uri $BaseURL -Method Post -Body $body1 -ContentType "application/json" | ConvertTo-Json
Write-Host ""

# Todo 2
$body2 = '{"title":"Write Documentation","description":"Complete README documentation","completed":false,"priority":"MEDIUM","dueDate":"2025-10-28T12:00:00"}'
Invoke-RestMethod -Uri $BaseURL -Method Post -Body $body2 -ContentType "application/json" | ConvertTo-Json
Write-Host ""

# Todo 3
$body3 = '{"title":"Code Review","description":"Review team code","completed":true,"priority":"LOW","dueDate":"2025-10-25T15:00:00"}'
Invoke-RestMethod -Uri $BaseURL -Method Post -Body $body3 -ContentType "application/json" | ConvertTo-Json
Write-Host ""

# Todo 4
$body4 = '{"title":"Deploy to Production","description":"Deploy application to cloud platform","completed":false,"priority":"URGENT","dueDate":"2025-10-27T10:00:00"}'
Invoke-RestMethod -Uri $BaseURL -Method Post -Body $body4 -ContentType "application/json" | ConvertTo-Json
Write-Host ""

Write-Host "Test data created successfully!" -ForegroundColor Green
Write-Host ""
Write-Host "Getting all todos..." -ForegroundColor Cyan
Invoke-RestMethod -Uri $BaseURL -Method Get | ConvertTo-Json
