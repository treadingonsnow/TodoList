# TodoList 云原生应用

一个基于 Spring Boot 3.x 和云原生技术栈开发的待办事项管理应用,支持完整的 CRUD 操作,并可部署到 Kubernetes 集群。

## 技术栈

- **后端框架**: Spring Boot 3.5.7
- **数据库**: MySQL 8.0 / H2 (开发环境)
- **构建工具**: Maven
- **容器化**: Docker
- **编排平台**: Kubernetes
- **Java 版本**: 21
- **监控**: Spring Boot Actuator

## 功能特性

- 创建待办事项
- 查询所有待办事项
- 根据ID查询待办事项
- 更新待办事项
- 删除待办事项
- 按完成状态筛选
- 按优先级筛选
- 标题搜索
- RESTful API 设计
- 健康检查端点
- 数据持久化

## 项目结构

```
TodoList/
├── src/
│   ├── main/
│   │   ├── java/org/example/todolist/
│   │   │   ├── controller/      # REST 控制器
│   │   │   ├── service/          # 业务逻辑层
│   │   │   ├── repository/       # 数据访问层
│   │   │   ├── model/            # 实体类
│   │   │   ├── exception/        # 异常处理
│   │   │   └── TodoListApplication.java
│   │   └── resources/
│   │       ├── application.yml           # 开发环境配置
│   │       └── application-prod.yml      # 生产环境配置
│   └── test/
├── k8s/                          # Kubernetes 部署文件
│   ├── namespace.yaml
│   ├── configmap.yaml
│   ├── secret.yaml
│   ├── mysql-deployment.yaml
│   ├── app-deployment.yaml
│   └── ingress.yaml
├── Dockerfile                    # Docker 镜像构建文件
├── docker-compose.yml            # Docker Compose 编排文件
├── pom.xml                       # Maven 依赖配置
└── README.md
```

## API 端点

### 待办事项操作

| 方法 | 端点 | 描述 |
|------|------|------|
| GET | `/api/todos` | 获取所有待办事项 |
| GET | `/api/todos/{id}` | 根据ID获取待办事项 |
| GET | `/api/todos/status/{completed}` | 按完成状态筛选 |
| GET | `/api/todos/priority/{priority}` | 按优先级筛选 (LOW, MEDIUM, HIGH, URGENT) |
| GET | `/api/todos/search?title={title}` | 按标题搜索 |
| GET | `/api/todos/count` | 获取待办事项总数 |
| POST | `/api/todos` | 创建新的待办事项 |
| PUT | `/api/todos/{id}` | 更新待办事项 |
| DELETE | `/api/todos/{id}` | 删除指定待办事项 |
| DELETE | `/api/todos` | 删除所有待办事项 |

### 健康检查

| 方法 | 端点 | 描述 |
|------|------|------|
| GET | `/actuator/health` | 应用健康状态 |
| GET | `/actuator/health/liveness` | 存活探针 |
| GET | `/actuator/health/readiness` | 就绪探针 |
| GET | `/actuator/info` | 应用信息 |
| GET | `/actuator/metrics` | 应用指标 |

## 本地开发

### 前置条件

- JDK 21
- Maven 3.9+
- Docker (可选)
- Kubernetes 集群 (可选)

### 运行应用

#### 方式一: 使用 Maven

```bash
# 编译项目
mvn clean compile

# 运行应用 (使用 H2 内存数据库)
mvn spring-boot:run

# 访问应用
# API: http://localhost:8080/api/todos
# H2 控制台: http://localhost:8080/h2-console
```

#### 方式二: 打包后运行

```bash
# 打包
mvn clean package -DskipTests

# 运行 JAR
java -jar target/TodoList-0.0.1-SNAPSHOT.jar
```

## Docker 部署

### 构建 Docker 镜像

```bash
# 构建镜像
docker build -t todolist-app:latest .

# 查看镜像
docker images | grep todolist-app
```

### 使用 Docker Compose 运行

```bash
# 启动所有服务 (应用 + MySQL)
docker-compose up -d

# 查看日志
docker-compose logs -f todolist-app

# 停止服务
docker-compose down

# 停止并删除数据卷
docker-compose down -v
```

访问应用: http://localhost:8080/api/todos

## Kubernetes 部署

### 前置条件

- Kubernetes 集群 (Minikube, Kind, K3s, 或云平台 K8s)
- kubectl 命令行工具
- Docker (用于构建镜像)

### 部署步骤

#### 1. 启动本地 Kubernetes 集群 (使用 Minikube)

```bash
# 启动 Minikube
minikube start --driver=docker

# 配置 Docker 环境使用 Minikube 的 Docker daemon
eval $(minikube docker-env)

# 构建镜像到 Minikube
docker build -t todolist-app:latest .
```

#### 2. 部署到 Kubernetes

```bash
# 创建命名空间
kubectl apply -f k8s/namespace.yaml

# 部署 ConfigMap 和 Secret
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secret.yaml

# 部署 MySQL 数据库
kubectl apply -f k8s/mysql-deployment.yaml

# 等待 MySQL 就绪
kubectl wait --for=condition=ready pod -l app=mysql -n todolist --timeout=300s

# 部署应用
kubectl apply -f k8s/app-deployment.yaml

# (可选) 部署 Ingress
kubectl apply -f k8s/ingress.yaml
```

#### 3. 验证部署

```bash
# 查看所有资源
kubectl get all -n todolist

# 查看 Pod 状态
kubectl get pods -n todolist

# 查看服务
kubectl get svc -n todolist

# 查看日志
kubectl logs -f deployment/todolist-app -n todolist
```

#### 4. 访问应用

```bash
# 方式一: 使用 Port Forward
kubectl port-forward svc/todolist-service 8080:80 -n todolist
# 访问: http://localhost:8080/api/todos

# 方式二: 使用 Minikube Service
minikube service todolist-service -n todolist

# 方式三: 使用 LoadBalancer (云平台)
kubectl get svc todolist-service -n todolist
# 获取 EXTERNAL-IP 后访问
```

### 扩缩容

```bash
# 手动扩容
kubectl scale deployment todolist-app --replicas=5 -n todolist

# 查看 HPA (水平自动扩缩容)
kubectl get hpa -n todolist

# 查看 HPA 详情
kubectl describe hpa todolist-hpa -n todolist
```

### 监控和调试

```bash
# 查看 Pod 详情
kubectl describe pod <pod-name> -n todolist

# 进入容器
kubectl exec -it <pod-name> -n todolist -- /bin/sh

# 查看日志
kubectl logs <pod-name> -n todolist

# 实时查看日志
kubectl logs -f <pod-name> -n todolist

# 查看事件
kubectl get events -n todolist --sort-by='.lastTimestamp'
```

### 清理资源

```bash
# 删除所有资源
kubectl delete namespace todolist

# 或分别删除
kubectl delete -f k8s/app-deployment.yaml
kubectl delete -f k8s/mysql-deployment.yaml
kubectl delete -f k8s/secret.yaml
kubectl delete -f k8s/configmap.yaml
kubectl delete -f k8s/namespace.yaml
```

## 云平台部署

### 阿里云 ACK (Alibaba Cloud Container Service for Kubernetes)

```bash
# 1. 构建并推送镜像到阿里云容器镜像服务
docker login --username=<your-username> registry.cn-hangzhou.aliyuncs.com
docker tag todolist-app:latest registry.cn-hangzhou.aliyuncs.com/<namespace>/todolist-app:latest
docker push registry.cn-hangzhou.aliyuncs.com/<namespace>/todolist-app:latest

# 2. 更新 k8s/app-deployment.yaml 中的镜像地址
# image: registry.cn-hangzhou.aliyuncs.com/<namespace>/todolist-app:latest

# 3. 部署到 ACK
kubectl apply -f k8s/
```

### 腾讯云 TKE (Tencent Kubernetes Engine)

```bash
# 1. 构建并推送镜像到腾讯云容器镜像服务
docker login ccr.ccs.tencentyun.com
docker tag todolist-app:latest ccr.ccs.tencentyun.com/<namespace>/todolist-app:latest
docker push ccr.ccs.tencentyun.com/<namespace>/todolist-app:latest

# 2. 更新镜像地址并部署
kubectl apply -f k8s/
```

### AWS EKS (Elastic Kubernetes Service)

```bash
# 1. 推送镜像到 ECR
aws ecr get-login-password --region <region> | docker login --username AWS --password-stdin <account-id>.dkr.ecr.<region>.amazonaws.com
docker tag todolist-app:latest <account-id>.dkr.ecr.<region>.amazonaws.com/todolist-app:latest
docker push <account-id>.dkr.ecr.<region>.amazonaws.com/todolist-app:latest

# 2. 部署到 EKS
kubectl apply -f k8s/
```

## API 使用示例

### 创建待办事项

```bash
curl -X POST http://localhost:8080/api/todos \
  -H "Content-Type: application/json" \
  -d '{
    "title": "完成项目文档",
    "description": "编写 README 和 API 文档",
    "completed": false,
    "priority": "HIGH",
    "dueDate": "2025-10-30T18:00:00"
  }'
```

### 获取所有待办事项

```bash
curl http://localhost:8080/api/todos
```

### 更新待办事项

```bash
curl -X PUT http://localhost:8080/api/todos/1 \
  -H "Content-Type: application/json" \
  -d '{
    "title": "完成项目文档",
    "description": "已完成",
    "completed": true,
    "priority": "HIGH"
  }'
```

### 删除待办事项

```bash
curl -X DELETE http://localhost:8080/api/todos/1
```

## 配置说明

### 环境变量

| 变量名 | 描述 | 默认值 |
|--------|------|--------|
| `SPRING_PROFILES_ACTIVE` | 激活的配置文件 | `dev` |
| `DATABASE_URL` | 数据库连接地址 | `jdbc:h2:mem:todolist` |
| `DATABASE_USERNAME` | 数据库用户名 | `sa` |
| `DATABASE_PASSWORD` | 数据库密码 | 空 |

### 数据库配置

**开发环境 (H2)**:
- URL: `jdbc:h2:mem:todolist`
- 控制台: http://localhost:8080/h2-console

**生产环境 (MySQL)**:
- URL: `jdbc:mysql://mysql-service:3306/todolist`
- 用户名/密码: 在 `k8s/secret.yaml` 中配置

## 故障排查

### 常见问题

1. **应用无法连接数据库**
   - 检查 MySQL Pod 是否运行: `kubectl get pods -n todolist`
   - 查看应用日志: `kubectl logs -f deployment/todolist-app -n todolist`

2. **镜像拉取失败**
   - 确保使用 `imagePullPolicy: IfNotPresent`
   - 在 Minikube 中构建镜像: `eval $(minikube docker-env) && docker build -t todolist-app:latest .`

3. **端口访问失败**
   - 检查 Service: `kubectl get svc -n todolist`
   - 使用 port-forward: `kubectl port-forward svc/todolist-service 8080:80 -n todolist`

## 性能优化

- 使用多阶段 Docker 构建减小镜像体积
- 配置 JVM 参数优化内存使用
- HPA 自动扩缩容应对流量波动
- 使用 Liveness 和 Readiness 探针确保服务可用性
- 数据库连接池配置优化

## 安全建议

- 在生产环境中使用强密码并存储在 Kubernetes Secret 中
- 启用 HTTPS/TLS 加密通信
- 限制数据库访问权限
- 定期更新依赖包和基础镜像
- 使用非 root 用户运行容器

## 许可证

本项目仅供学习和参考使用。

## 联系方式

如有问题或建议,请提交 Issue 或 Pull Request。
