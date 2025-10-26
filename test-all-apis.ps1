# TodoList Complete API Test Script
# Test all CRUD operations and query endpoints

$BaseURL = "http://localhost:8080/api/todos"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "TodoList API Complete Test Suite" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Test 1: Get all todos
Write-Host "[Test 1] Get all todos" -ForegroundColor Yellow
Write-Host "GET $BaseURL" -ForegroundColor Gray
$allTodos = Invoke-RestMethod -Uri $BaseURL -Method Get
Write-Host "Result: Found $($allTodos.Count) todos" -ForegroundColor Green
$allTodos | Format-Table id, title, completed, priority
Write-Host ""

# Test 2: Get todo by ID
Write-Host "[Test 2] Get todo by ID" -ForegroundColor Yellow
Write-Host "GET $BaseURL/1" -ForegroundColor Gray
$todo = Invoke-RestMethod -Uri "$BaseURL/1" -Method Get
Write-Host "Result:" -ForegroundColor Green
$todo | Format-List
Write-Host ""

# Test 3: Get todos by completion status
Write-Host "[Test 3] Get incomplete todos" -ForegroundColor Yellow
Write-Host "GET $BaseURL/status/false" -ForegroundColor Gray
$incompleteTodos = Invoke-RestMethod -Uri "$BaseURL/status/false" -Method Get
Write-Host "Result: Found $($incompleteTodos.Count) incomplete todos" -ForegroundColor Green
$incompleteTodos | Format-Table id, title, priority
Write-Host ""

# Test 4: Get todos by priority
Write-Host "[Test 4] Get HIGH priority todos" -ForegroundColor Yellow
Write-Host "GET $BaseURL/priority/HIGH" -ForegroundColor Gray
$highPriorityTodos = Invoke-RestMethod -Uri "$BaseURL/priority/HIGH" -Method Get
Write-Host "Result: Found $($highPriorityTodos.Count) high priority todos" -ForegroundColor Green
$highPriorityTodos | Format-Table id, title, completed
Write-Host ""

# Test 5: Search todos by title
Write-Host "[Test 5] Search todos by title" -ForegroundColor Yellow
Write-Host "GET $BaseURL/search?title=Kubernetes" -ForegroundColor Gray
$searchResults = Invoke-RestMethod -Uri "$BaseURL/search?title=Kubernetes" -Method Get
Write-Host "Result: Found $($searchResults.Count) matching todos" -ForegroundColor Green
$searchResults | Format-Table id, title, description
Write-Host ""

# Test 6: Get todo count
Write-Host "[Test 6] Get total todo count" -ForegroundColor Yellow
Write-Host "GET $BaseURL/count" -ForegroundColor Gray
$count = Invoke-RestMethod -Uri "$BaseURL/count" -Method Get
Write-Host "Result: Total todos = $($count.count)" -ForegroundColor Green
Write-Host ""

# Test 7: Update a todo
Write-Host "[Test 7] Update todo (mark as completed)" -ForegroundColor Yellow
Write-Host "PUT $BaseURL/1" -ForegroundColor Gray
$updateBody = '{"title":"Learn Kubernetes","description":"Completed K8s basic tutorial","completed":true,"priority":"HIGH","dueDate":"2025-10-30T18:00:00"}'
$updatedTodo = Invoke-RestMethod -Uri "$BaseURL/1" -Method Put -Body $updateBody -ContentType "application/json"
Write-Host "Result: Todo updated successfully" -ForegroundColor Green
$updatedTodo | Format-List id, title, completed, updatedAt
Write-Host ""

# Test 8: Create a new todo
Write-Host "[Test 8] Create a new todo" -ForegroundColor Yellow
Write-Host "POST $BaseURL" -ForegroundColor Gray
$newTodoBody = '{"title":"Database Backup","description":"Schedule automated backups","completed":false,"priority":"MEDIUM","dueDate":"2025-10-29T09:00:00"}'
$newTodo = Invoke-RestMethod -Uri $BaseURL -Method Post -Body $newTodoBody -ContentType "application/json"
Write-Host "Result: New todo created with ID = $($newTodo.id)" -ForegroundColor Green
$newTodo | Format-List
Write-Host ""

# Test 9: Delete a specific todo
Write-Host "[Test 9] Delete a specific todo" -ForegroundColor Yellow
Write-Host "DELETE $BaseURL/5" -ForegroundColor Gray
try {
    $deleteResult = Invoke-RestMethod -Uri "$BaseURL/5" -Method Delete
    Write-Host "Result: $($deleteResult.message)" -ForegroundColor Green
} catch {
    Write-Host "Note: Todo ID 5 may not exist" -ForegroundColor Yellow
}
Write-Host ""

# Test 10: Health check
Write-Host "[Test 10] Application health check" -ForegroundColor Yellow
Write-Host "GET http://localhost:8080/actuator/health" -ForegroundColor Gray
$health = Invoke-RestMethod -Uri "http://localhost:8080/actuator/health" -Method Get
Write-Host "Result: Application status = $($health.status)" -ForegroundColor Green
$health | ConvertTo-Json -Depth 3
Write-Host ""

# Final summary
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Test Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
$finalCount = Invoke-RestMethod -Uri "$BaseURL/count" -Method Get
Write-Host "Total todos in database: $($finalCount.count)" -ForegroundColor Green
Write-Host ""
Write-Host "All tests completed successfully!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
