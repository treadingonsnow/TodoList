# Quick access script for Kubernetes deployed TodoList app

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "TodoList Kubernetes Access" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if kubectl is available
if (-not (Get-Command kubectl -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: kubectl not found!" -ForegroundColor Red
    exit 1
}

# Check if todolist namespace exists
$namespace = kubectl get namespace todolist -o name 2>$null
if (-not $namespace) {
    Write-Host "ERROR: todolist namespace not found!" -ForegroundColor Red
    Write-Host "Please deploy the application first using deploy-to-k8s.ps1" -ForegroundColor Yellow
    exit 1
}

# Check pod status
Write-Host "Checking application status..." -ForegroundColor Yellow
$pods = kubectl get pods -n todolist -l app=todolist-app -o jsonpath='{.items[*].status.containerStatuses[0].ready}' 2>$null

if ($pods -notmatch "true") {
    Write-Host "WARNING: Application pods are not ready yet!" -ForegroundColor Yellow
    Write-Host "Current pod status:" -ForegroundColor Gray
    kubectl get pods -n todolist
    Write-Host ""

    $wait = Read-Host "Wait for pods to be ready? (Y/n)"
    if ($wait -ne "n" -and $wait -ne "N") {
        Write-Host "Waiting for pods..." -ForegroundColor Cyan
        kubectl wait --for=condition=ready pod -l app=todolist-app -n todolist --timeout=120s
    }
}

Write-Host "Application is ready!" -ForegroundColor Green
Write-Host ""

# Show resources
Write-Host "Deployed resources:" -ForegroundColor Cyan
kubectl get all -n todolist
Write-Host ""

# Start port forwarding
Write-Host "========================================" -ForegroundColor Green
Write-Host "Starting port forwarding..." -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Application will be available at:" -ForegroundColor Cyan
Write-Host "  http://localhost:8080/api/todos" -ForegroundColor White
Write-Host ""
Write-Host "Press Ctrl+C to stop port forwarding" -ForegroundColor Yellow
Write-Host ""

# Open browser after 2 seconds
Start-Sleep -Seconds 2
Start-Process "http://localhost:8080/api/todos"

# Start port forwarding
kubectl port-forward svc/todolist-service 8080:80 -n todolist
