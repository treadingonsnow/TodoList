# TodoList 应用架构文档

## 系统架构概览

```
┌─────────────────────────────────────────────────────────────┐
│                         用户/客户端                           │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                    Kubernetes Ingress                        │
│                  (todolist-ingress)                          │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                   Kubernetes Service                         │
│              (todolist-service - LoadBalancer)               │
└──────────────────────────┬──────────────────────────────────┘
                           │
          ┌────────────────┼────────────────┐
          ▼                ▼                ▼
    ┌─────────┐      ┌─────────┐     ┌─────────┐
    │  Pod 1  │      │  Pod 2  │     │  Pod 3  │
    │ TodoApp │      │ TodoApp │     │ TodoApp │
    └────┬────┘      └────┬────┘     └────┬────┘
         │                │                │
         └────────────────┼────────────────┘
                          │
                          ▼
            ┌──────────────────────────┐
            │  MySQL Service           │
            │  (mysql-service)         │
            └──────────┬───────────────┘
                       │
                       ▼
            ┌──────────────────────────┐
            │  MySQL Pod               │
            │  (Persistent Volume)     │
            └──────────────────────────┘
```

## 应用层次结构

```
┌─────────────────────────────────────────────────────────────┐
│                     Controller Layer                         │
│  - TodoController: RESTful API 端点                          │
│  - GlobalExceptionHandler: 全局异常处理                      │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                      Service Layer                           │
│  - TodoService: 业务逻辑处理                                 │
│  - 数据验证                                                   │
│  - 事务管理                                                   │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                   Repository Layer                           │
│  - TodoRepository: JPA 数据访问接口                          │
│  - 自定义查询方法                                             │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                     Database Layer                           │
│  - MySQL (Production)                                        │
│  - H2 (Development)                                          │
└─────────────────────────────────────────────────────────────┘
```

## 数据模型

### Todo 实体

```
Todo
├── id: Long (主键, 自增)
├── title: String (必填, 待办事项标题)
├── description: String (可选, 详细描述)
├── completed: Boolean (完成状态, 默认 false)
├── priority: Enum (优先级: LOW, MEDIUM, HIGH, URGENT)
├── dueDate: LocalDateTime (截止日期)
├── createdAt: LocalDateTime (创建时间, 自动)
└── updatedAt: LocalDateTime (更新时间, 自动)
```

## 云原生特性

### 1. 容器化 (Docker)

- **多阶段构建**: 减小镜像体积
- **非 root 用户**: 提升安全性
- **健康检查**: 自动监控容器状态
- **JVM 优化**: 容器环境内存配置

### 2. 微服务架构

- **独立部署**: 应用和数据库分离
- **服务发现**: Kubernetes Service
- **配置管理**: ConfigMap 和 Secret
- **环境分离**: dev/prod 配置文件

### 3. 可观测性

- **健康检查**: Actuator endpoints
  - `/actuator/health`: 整体健康状态
  - `/actuator/health/liveness`: 存活探针
  - `/actuator/health/readiness`: 就绪探针
- **指标监控**: `/actuator/metrics`
- **日志记录**: 结构化日志输出

### 4. 高可用性

- **副本集**: 3个应用实例
- **负载均衡**: Kubernetes Service
- **滚动更新**: 零停机部署
- **自动恢复**: Pod 自动重启

### 5. 自动扩缩容 (HPA)

- **CPU 基准**: 70% 利用率
- **内存基准**: 80% 利用率
- **副本范围**: 2-10 个实例

### 6. 资源管理

**应用 Pod 资源限制**:
- Requests: 512Mi 内存, 500m CPU
- Limits: 1Gi 内存, 1000m CPU

**MySQL Pod 资源限制**:
- Requests: 256Mi 内存, 250m CPU
- Limits: 512Mi 内存, 500m CPU

### 7. 数据持久化

- **PersistentVolumeClaim**: MySQL 数据持久化
- **存储大小**: 1Gi
- **访问模式**: ReadWriteOnce

## 部署流程

```
1. 开发阶段
   ├── 本地开发 (H2 数据库)
   ├── Maven 构建
   └── 单元测试

2. 容器化阶段
   ├── 编写 Dockerfile
   ├── 构建 Docker 镜像
   └── Docker Compose 测试

3. Kubernetes 部署
   ├── 创建 Namespace
   ├── 部署 ConfigMap/Secret
   ├── 部署 MySQL
   ├── 部署应用
   └── 配置 Ingress

4. 验证和监控
   ├── 健康检查
   ├── 日志查看
   ├── 性能监控
   └── 自动扩缩容测试
```

## 安全设计

1. **容器安全**
   - 非 root 用户运行
   - 最小化基础镜像 (Alpine)
   - 定期更新依赖

2. **数据安全**
   - 敏感信息存储在 Secret
   - 数据库密码加密
   - HTTPS 通信 (生产环境)

3. **访问控制**
   - Kubernetes RBAC
   - 网络策略
   - 服务间认证

## 监控和告警

### 关键指标

- **应用指标**
  - 请求响应时间
  - 错误率
  - 吞吐量
  - JVM 堆内存使用

- **资源指标**
  - CPU 使用率
  - 内存使用率
  - 网络 I/O
  - 磁盘 I/O

- **业务指标**
  - 活跃待办事项数量
  - 完成率
  - API 调用频率

### 日志管理

- **日志级别**: INFO (生产), DEBUG (开发)
- **日志格式**: 结构化 JSON
- **日志收集**: ELK Stack / CloudWatch
- **日志保留**: 30天

## 性能优化策略

1. **数据库优化**
   - 索引优化
   - 连接池配置
   - 查询优化

2. **应用优化**
   - JVM 参数调优
   - 缓存策略
   - 异步处理

3. **网络优化**
   - 负载均衡
   - 连接复用
   - 压缩传输

## 故障恢复

### 自动恢复机制

1. **Pod 故障**: Kubernetes 自动重启
2. **节点故障**: Pod 迁移到健康节点
3. **应用错误**: Liveness Probe 触发重启
4. **流量激增**: HPA 自动扩容

### 备份策略

1. **数据库备份**: 每日自动备份
2. **配置备份**: Git 版本控制
3. **镜像备份**: 容器镜像仓库

## 技术选型理由

| 技术 | 选型理由 |
|------|---------|
| Spring Boot 3.x | 最新特性, 原生支持云原生 |
| Java 21 | LTS 版本, 性能优化, 虚拟线程 |
| MySQL | 成熟稳定, 事务支持 |
| Docker | 标准化容器技术 |
| Kubernetes | 云原生编排平台标准 |
| Maven | Java 生态主流构建工具 |
| Actuator | Spring 官方监控方案 |

## 扩展建议

1. **功能扩展**
   - 用户认证和授权 (Spring Security + JWT)
   - 待办事项分类和标签
   - 协作功能 (多用户)
   - 提醒通知

2. **技术扩展**
   - Redis 缓存
   - RabbitMQ 消息队列
   - Elasticsearch 全文搜索
   - Prometheus + Grafana 监控
   - Service Mesh (Istio)

3. **DevOps 集成**
   - CI/CD (Jenkins, GitLab CI, GitHub Actions)
   - 自动化测试
   - 灰度发布
   - 蓝绿部署

## 参考文档

- [Spring Boot 文档](https://spring.io/projects/spring-boot)
- [Kubernetes 文档](https://kubernetes.io/docs/)
- [Docker 文档](https://docs.docker.com/)
- [12-Factor App](https://12factor.net/)
