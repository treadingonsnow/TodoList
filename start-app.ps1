# TodoList Application Launcher
# Automatically detects and starts the best available option

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "TodoList Application Launcher" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if kubectl is available
$kubectlAvailable = Get-Command kubectl -ErrorAction SilentlyContinue

# Check if Kubernetes deployment exists
$k8sDeployed = $false
if ($kubectlAvailable) {
    $namespace = kubectl get namespace todolist -o name 2>$null
    if ($namespace) {
        $pods = kubectl get pods -n todolist -l app=todolist-app 2>$null
        if ($pods) {
            $k8sDeployed = $true
        }
    }
}

# Check Docker Compose status
$dockerComposeRunning = $false
$containers = docker-compose ps -q 2>$null
if ($containers) {
    $dockerComposeRunning = $true
}

Write-Host "Detected configurations:" -ForegroundColor Yellow
Write-Host "  Kubernetes deployed: $k8sDeployed" -ForegroundColor Gray
Write-Host "  Docker Compose running: $dockerComposeRunning" -ForegroundColor Gray
Write-Host ""

# If Kubernetes is deployed, use it
if ($k8sDeployed) {
    Write-Host "Using Kubernetes deployment..." -ForegroundColor Green
    Write-Host ""

    # Check pod status
    Write-Host "Checking application status..." -ForegroundColor Yellow
    $ready = kubectl get pods -n todolist -l app=todolist-app -o jsonpath='{.items[*].status.containerStatuses[0].ready}' 2>$null

    if ($ready -match "true") {
        Write-Host "Application is ready!" -ForegroundColor Green
    } else {
        Write-Host "Waiting for pods to be ready..." -ForegroundColor Yellow
        kubectl wait --for=condition=ready pod -l app=todolist-app -n todolist --timeout=60s 2>&1 | Out-Null
    }

    Write-Host ""
    Write-Host "Current resources:" -ForegroundColor Cyan
    kubectl get pods -n todolist
    Write-Host ""

    Write-Host "========================================" -ForegroundColor Green
    Write-Host "Starting Port Forwarding" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Application URL: http://localhost:8080/api/todos" -ForegroundColor Cyan
    Write-Host "Health Check: http://localhost:8080/actuator/health" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Press Ctrl+C to stop" -ForegroundColor Yellow
    Write-Host ""

    # Open browser
    Start-Sleep -Seconds 2
    Start-Process "http://localhost:8080/api/todos"

    # Start port forwarding
    kubectl port-forward svc/todolist-service 8080:80 -n todolist

} elseif ($dockerComposeRunning) {
    Write-Host "Docker Compose is already running!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Application URL: http://localhost:8080/api/todos" -ForegroundColor Cyan
    Write-Host ""

    docker-compose ps
    Write-Host ""

    Start-Process "http://localhost:8080/api/todos"

    Write-Host "To view logs, run:" -ForegroundColor Yellow
    Write-Host "  docker-compose logs -f" -ForegroundColor Gray

} else {
    Write-Host "No deployment detected. Starting Docker Compose..." -ForegroundColor Yellow
    Write-Host ""

    # Stop any conflicting services
    Write-Host "Checking for port conflicts..." -ForegroundColor Gray

    # Check if port 3306 is in use
    $port3306 = Get-NetTCPConnection -LocalPort 3306 -ErrorAction SilentlyContinue
    if ($port3306) {
        Write-Host "WARNING: Port 3306 is in use" -ForegroundColor Yellow
        Write-Host "This might be from Kubernetes MySQL pod." -ForegroundColor Yellow
        Write-Host ""

        $response = Read-Host "Stop Kubernetes deployment to free up port 3306? (Y/n)"
        if ($response -eq "" -or $response -eq "Y" -or $response -eq "y") {
            Write-Host "Stopping Kubernetes deployment..." -ForegroundColor Yellow
            kubectl delete namespace todolist 2>&1 | Out-Null
            Write-Host "Waiting for cleanup..." -ForegroundColor Gray
            Start-Sleep -Seconds 10
        } else {
            Write-Host "Please manually stop the service using port 3306 or use Kubernetes option" -ForegroundColor Red
            exit 1
        }
    }

    Write-Host "Starting Docker Compose..." -ForegroundColor Green
    docker-compose up -d

    Write-Host ""
    Write-Host "Waiting for services to start..." -ForegroundColor Yellow
    Start-Sleep -Seconds 15

    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "Docker Compose Started!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""

    docker-compose ps

    Write-Host ""
    Write-Host "Application URL: http://localhost:8080/api/todos" -ForegroundColor Cyan
    Write-Host ""

    Start-Sleep -Seconds 2
    Start-Process "http://localhost:8080/api/todos"

    Write-Host "To view logs, run:" -ForegroundColor Yellow
    Write-Host "  docker-compose logs -f" -ForegroundColor Gray
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Application is ready!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
