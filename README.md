# TodoList Cloud-Native Application

A todo list management application built on Spring Boot 3.x and cloud-native technology stack, supporting full CRUD operations and deployable to Kubernetes clusters.

## Technology Stack

- **Backend Framework**: Spring Boot 3.5.7
- **Database**: MySQL 8.0 / H2 (development environment)
- **Build Tool**: Maven
- **Containerization**: Docker
- **Orchestration Platform**: Kubernetes
- **Java Version**: 21
- **Monitoring**: Spring Boot Actuator

## Features

- Create todo items
- Query all todo items
- Query todo items by ID
- Update todo items
- Delete todo items
- Filter by completion status
- Filter by priority
- Title search
- RESTful API design
- Health check endpoints
- Data persistence

## Project Structure

```
TodoList/
├── src/
│   ├── main/
│   │   ├── java/org/example/todolist/
│   │   │   ├── controller/      # REST controllers
│   │   │   ├── service/          # Business logic layer
│   │   │   ├── repository/       # Data access layer
│   │   │   ├── model/            # Entity classes
│   │   │   ├── exception/        # Exception handling
│   │   │   └── TodoListApplication.java
│   │   └── resources/
│   │       ├── application.yml           # Development environment config
│   │       └── application-prod.yml      # Production environment config
│   └── test/
├── k8s/                          # Kubernetes deployment files
│   ├── namespace.yaml
│   ├── configmap.yaml
│   ├── secret.yaml
│   ├── mysql-deployment.yaml
│   ├── app-deployment.yaml
│   └── ingress.yaml
├── Dockerfile                    # Docker image build file
├── docker-compose.yml            # Docker Compose orchestration file
├── pom.xml                       # Maven dependency config
└── README.md
```

## API Endpoints

### Todo Operations

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/todos` | Get all todo items |
| GET | `/api/todos/{id}` | Get todo item by ID |
| GET | `/api/todos/status/{completed}` | Filter by completion status |
| GET | `/api/todos/priority/{priority}` | Filter by priority (LOW, MEDIUM, HIGH, URGENT) |
| GET | `/api/todos/search?title={title}` | Search by title |
| GET | `/api/todos/count` | Get total count of todo items |
| POST | `/api/todos` | Create a new todo item |
| PUT | `/api/todos/{id}` | Update a todo item |
| DELETE | `/api/todos/{id}` | Delete a specific todo item |
| DELETE | `/api/todos` | Delete all todo items |

### Health Check

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/actuator/health` | Application health status |
| GET | `/actuator/health/liveness` | Liveness probe |
| GET | `/actuator/health/readiness` | Readiness probe |
| GET | `/actuator/info` | Application information |
| GET | `/actuator/metrics` | Application metrics |

## Local Development

### Prerequisites

- JDK 21
- Maven 3.9+
- Docker (optional)
- Kubernetes cluster (optional)

### Running the Application

#### Option 1: Using Maven

```bash
# Compile the project
mvn clean compile

# Run the application (using H2 in-memory database)
mvn spring-boot:run

# Access the application
# API: http://localhost:8080/api/todos
# H2 Console: http://localhost:8080/h2-console
```

#### Option 2: Run from Package

```bash
# Build package
mvn clean package -DskipTests

# Run JAR
java -jar target/TodoList-0.0.1-SNAPSHOT.jar
```

## Docker Deployment

### Build Docker Image

```bash
# Build image
docker build -t todolist-app:latest .

# View image
docker images | grep todolist-app
```

### Run with Docker Compose

```bash
# Start all services (application + MySQL)
docker-compose up -d

# View logs
docker-compose logs -f todolist-app

# Stop services
docker-compose down

# Stop and remove data volumes
docker-compose down -v
```

Access the application: http://localhost:8080/api/todos

## Kubernetes Deployment

### Prerequisites

- Kubernetes cluster (Minikube, Kind, K3s, or cloud platform K8s)
- kubectl command-line tool
- Docker (for building images)

### Deployment Steps

#### 1. Start Local Kubernetes Cluster (using Minikube)

```bash
# Start Minikube
minikube start --driver=docker

# Configure Docker environment to use Minikube's Docker daemon
eval $(minikube docker-env)

# Build image to Minikube
docker build -t todolist-app:latest .
```

#### 2. Deploy to Kubernetes

```bash
# Create namespace
kubectl apply -f k8s/namespace.yaml

# Deploy ConfigMap and Secret
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secret.yaml

# Deploy MySQL database
kubectl apply -f k8s/mysql-deployment.yaml

# Wait for MySQL to be ready
kubectl wait --for=condition=ready pod -l app=mysql -n todolist --timeout=300s

# Deploy application
kubectl apply -f k8s/app-deployment.yaml

# (Optional) Deploy Ingress
kubectl apply -f k8s/ingress.yaml
```

#### 3. Verify Deployment

```bash
# View all resources
kubectl get all -n todolist

# View Pod status
kubectl get pods -n todolist

# View services
kubectl get svc -n todolist

# View logs
kubectl logs -f deployment/todolist-app -n todolist
```

#### 4. Access the Application

```bash
# Option 1: Using Port Forward
kubectl port-forward svc/todolist-service 8080:80 -n todolist
# Access: http://localhost:8080/api/todos

# Option 2: Using Minikube Service
minikube service todolist-service -n todolist

# Option 3: Using LoadBalancer (cloud platform)
kubectl get svc todolist-service -n todolist
# Access using EXTERNAL-IP
```

### Scaling

```bash
# Manual scaling
kubectl scale deployment todolist-app --replicas=5 -n todolist

# View HPA (Horizontal Pod Autoscaler)
kubectl get hpa -n todolist

# View HPA details
kubectl describe hpa todolist-hpa -n todolist
```

### Monitoring and Debugging

```bash
# View Pod details
kubectl describe pod <pod-name> -n todolist

# Enter container
kubectl exec -it <pod-name> -n todolist -- /bin/sh

# View logs
kubectl logs <pod-name> -n todolist

# Follow logs in real-time
kubectl logs -f <pod-name> -n todolist

# View events
kubectl get events -n todolist --sort-by='.lastTimestamp'
```

### Clean Up Resources

```bash
# Delete all resources
kubectl delete namespace todolist

# Or delete individually
kubectl delete -f k8s/app-deployment.yaml
kubectl delete -f k8s/mysql-deployment.yaml
kubectl delete -f k8s/secret.yaml
kubectl delete -f k8s/configmap.yaml
kubectl delete -f k8s/namespace.yaml
```

## Cloud Platform Deployment

### Alibaba Cloud ACK (Alibaba Cloud Container Service for Kubernetes)

```bash
# 1. Build and push image to Alibaba Cloud Container Registry
docker login --username=<your-username> registry.cn-hangzhou.aliyuncs.com
docker tag todolist-app:latest registry.cn-hangzhou.aliyuncs.com/<namespace>/todolist-app:latest
docker push registry.cn-hangzhou.aliyuncs.com/<namespace>/todolist-app:latest

# 2. Update image address in k8s/app-deployment.yaml
# image: registry.cn-hangzhou.aliyuncs.com/<namespace>/todolist-app:latest

# 3. Deploy to ACK
kubectl apply -f k8s/
```

### Tencent Cloud TKE (Tencent Kubernetes Engine)

```bash
# 1. Build and push image to Tencent Cloud Container Registry
docker login ccr.ccs.tencentyun.com
docker tag todolist-app:latest ccr.ccs.tencentyun.com/<namespace>/todolist-app:latest
docker push ccr.ccs.tencentyun.com/<namespace>/todolist-app:latest

# 2. Update image address and deploy
kubectl apply -f k8s/
```

### AWS EKS (Elastic Kubernetes Service)

```bash
# 1. Push image to ECR
aws ecr get-login-password --region <region> | docker login --username AWS --password-stdin <account-id>.dkr.ecr.<region>.amazonaws.com
docker tag todolist-app:latest <account-id>.dkr.ecr.<region>.amazonaws.com/todolist-app:latest
docker push <account-id>.dkr.ecr.<region>.amazonaws.com/todolist-app:latest

# 2. Deploy to EKS
kubectl apply -f k8s/
```

## API Usage Examples

### Create a Todo Item

```bash
curl -X POST http://localhost:8080/api/todos \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Complete project documentation",
    "description": "Write README and API documentation",
    "completed": false,
    "priority": "HIGH",
    "dueDate": "2025-10-30T18:00:00"
  }'
```

### Get All Todo Items

```bash
curl http://localhost:8080/api/todos
```

### Update a Todo Item

```bash
curl -X PUT http://localhost:8080/api/todos/1 \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Complete project documentation",
    "description": "Completed",
    "completed": true,
    "priority": "HIGH"
  }'
```

### Delete a Todo Item

```bash
curl -X DELETE http://localhost:8080/api/todos/1
```

## Configuration

### Environment Variables

| Variable | Description | Default Value |
|----------|-------------|---------------|
| `SPRING_PROFILES_ACTIVE` | Active configuration profile | `dev` |
| `DATABASE_URL` | Database connection URL | `jdbc:h2:mem:todolist` |
| `DATABASE_USERNAME` | Database username | `sa` |
| `DATABASE_PASSWORD` | Database password | Empty |

### Database Configuration

**Development Environment (H2)**:
- URL: `jdbc:h2:mem:todolist`
- Console: http://localhost:8080/h2-console

**Production Environment (MySQL)**:
- URL: `jdbc:mysql://mysql-service:3306/todolist`
- Username/Password: Configured in `k8s/secret.yaml`

## Troubleshooting

### Common Issues

1. **Application cannot connect to database**
   - Check if MySQL Pod is running: `kubectl get pods -n todolist`
   - View application logs: `kubectl logs -f deployment/todolist-app -n todolist`

2. **Image pull failure**
   - Ensure using `imagePullPolicy: IfNotPresent`
   - Build image in Minikube: `eval $(minikube docker-env) && docker build -t todolist-app:latest .`

3. **Port access failure**
   - Check Service: `kubectl get svc -n todolist`
   - Use port-forward: `kubectl port-forward svc/todolist-service 8080:80 -n todolist`

## Performance Optimization

- Use multi-stage Docker builds to reduce image size
- Configure JVM parameters to optimize memory usage
- HPA auto-scaling to handle traffic fluctuations
- Use Liveness and Readiness probes to ensure service availability
- Optimize database connection pool configuration

## Security Recommendations

- Use strong passwords in production and store in Kubernetes Secrets
- Enable HTTPS/TLS encrypted communication
- Limit database access permissions
- Regularly update dependencies and base images
- Run containers as non-root user

## License

This project is for learning and reference purposes only.

## Contact

For questions or suggestions, please submit an Issue or Pull Request.
