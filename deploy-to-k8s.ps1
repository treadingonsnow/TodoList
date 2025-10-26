# Deploy TodoList to Kubernetes (Docker Desktop or any K8s cluster)
# Works on Windows with Docker Desktop Kubernetes

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "TodoList Kubernetes Deployment Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if kubectl is available
Write-Host "Checking prerequisites..." -ForegroundColor Yellow
if (-not (Get-Command kubectl -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: kubectl not found!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please enable Kubernetes in Docker Desktop:" -ForegroundColor Yellow
    Write-Host "1. Open Docker Desktop" -ForegroundColor White
    Write-Host "2. Go to Settings > Kubernetes" -ForegroundColor White
    Write-Host "3. Check 'Enable Kubernetes'" -ForegroundColor White
    Write-Host "4. Click 'Apply & Restart'" -ForegroundColor White
    Write-Host ""
    Write-Host "Or see WINDOWS-SETUP.md for more options" -ForegroundColor Yellow
    exit 1
}

Write-Host "kubectl found!" -ForegroundColor Green
Write-Host ""

# Check cluster connection
Write-Host "Checking cluster connection..." -ForegroundColor Yellow
try {
    $clusterInfo = kubectl cluster-info 2>&1
    Write-Host "Connected to Kubernetes cluster!" -ForegroundColor Green
    Write-Host ""
} catch {
    Write-Host "ERROR: Cannot connect to Kubernetes cluster" -ForegroundColor Red
    Write-Host "Please ensure Kubernetes is running in Docker Desktop" -ForegroundColor Yellow
    exit 1
}

# Build Docker image
Write-Host "Building Docker image..." -ForegroundColor Yellow
docker build -t todolist-app:latest . 2>&1 | Out-Null
if ($LASTEXITCODE -eq 0) {
    Write-Host "Docker image built successfully!" -ForegroundColor Green
} else {
    Write-Host "ERROR: Failed to build Docker image" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Deploy to Kubernetes
Write-Host "Deploying to Kubernetes..." -ForegroundColor Yellow
Write-Host ""

Write-Host "[1/6] Creating namespace..." -ForegroundColor Cyan
kubectl apply -f k8s/namespace.yaml
Write-Host ""

Write-Host "[2/6] Creating ConfigMap..." -ForegroundColor Cyan
kubectl apply -f k8s/configmap.yaml
Write-Host ""

Write-Host "[3/6] Creating Secret..." -ForegroundColor Cyan
kubectl apply -f k8s/secret.yaml
Write-Host ""

Write-Host "[4/6] Deploying MySQL..." -ForegroundColor Cyan
kubectl apply -f k8s/mysql-deployment.yaml
Write-Host ""

Write-Host "[5/6] Waiting for MySQL to be ready..." -ForegroundColor Cyan
Write-Host "This may take a few minutes..." -ForegroundColor Gray
$null = kubectl wait --for=condition=ready pod -l app=mysql -n todolist --timeout=300s 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "MySQL is ready!" -ForegroundColor Green
} else {
    Write-Host "WARNING: MySQL might not be ready yet" -ForegroundColor Yellow
}
Write-Host ""

Write-Host "[6/6] Deploying TodoList application..." -ForegroundColor Cyan
kubectl apply -f k8s/app-deployment.yaml
Write-Host ""

Write-Host "Waiting for application to be ready..." -ForegroundColor Cyan
Write-Host "This may take a few minutes..." -ForegroundColor Gray
Start-Sleep -Seconds 10

# Check deployment status
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Deployment Status" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Pods:" -ForegroundColor Yellow
kubectl get pods -n todolist
Write-Host ""

Write-Host "Services:" -ForegroundColor Yellow
kubectl get svc -n todolist
Write-Host ""

Write-Host "Deployments:" -ForegroundColor Yellow
kubectl get deployments -n todolist
Write-Host ""

# Wait for app pods to be ready
Write-Host "Waiting for application pods to be ready..." -ForegroundColor Cyan
$maxAttempts = 30
$attempt = 0
$ready = $false

while ($attempt -lt $maxAttempts -and -not $ready) {
    $attempt++
    $pods = kubectl get pods -n todolist -l app=todolist-app -o jsonpath='{.items[*].status.containerStatuses[0].ready}' 2>$null
    if ($pods -match "true") {
        $ready = $true
        Write-Host "Application is ready!" -ForegroundColor Green
    } else {
        Write-Host "Attempt $attempt/$maxAttempts - Waiting..." -ForegroundColor Gray
        Start-Sleep -Seconds 5
    }
}

if (-not $ready) {
    Write-Host "WARNING: Application might not be fully ready yet" -ForegroundColor Yellow
    Write-Host "Check status with: kubectl get pods -n todolist" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "Deployment Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

Write-Host "To access the application, run:" -ForegroundColor Cyan
Write-Host "  kubectl port-forward svc/todolist-service 8080:80 -n todolist" -ForegroundColor White
Write-Host ""
Write-Host "Then visit:" -ForegroundColor Cyan
Write-Host "  http://localhost:8080/api/todos" -ForegroundColor White
Write-Host ""

Write-Host "Useful commands:" -ForegroundColor Cyan
Write-Host "  kubectl get all -n todolist                              # View all resources" -ForegroundColor Gray
Write-Host "  kubectl logs -f deployment/todolist-app -n todolist      # View logs" -ForegroundColor Gray
Write-Host "  kubectl describe pod <pod-name> -n todolist              # Pod details" -ForegroundColor Gray
Write-Host "  kubectl delete namespace todolist                        # Clean up" -ForegroundColor Gray
Write-Host ""

# Ask if user wants to start port forwarding
$response = Read-Host "Start port forwarding now? (Y/n)"
if ($response -eq "" -or $response -eq "Y" -or $response -eq "y") {
    Write-Host ""
    Write-Host "Starting port forwarding..." -ForegroundColor Green
    Write-Host "Press Ctrl+C to stop" -ForegroundColor Yellow
    Write-Host ""
    kubectl port-forward svc/todolist-service 8080:80 -n todolist
}
