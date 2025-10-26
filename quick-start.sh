#!/bin/bash

# TodoList 快速启动脚本

set -e

echo "======================================"
echo "TodoList 云原生应用 - 快速启动"
echo "======================================"
echo ""

# 检查必要的工具
check_command() {
    if ! command -v $1 &> /dev/null; then
        echo "错误: $1 未安装"
        exit 1
    fi
}

echo "检查必要的工具..."
check_command kubectl
check_command docker
echo "✓ 所有必要工具已安装"
echo ""

# 选择部署方式
echo "请选择部署方式:"
echo "1) Docker Compose (本地开发)"
echo "2) Kubernetes (Minikube)"
echo "3) Kubernetes (云平台)"
read -p "请输入选项 (1-3): " choice

case $choice in
    1)
        echo ""
        echo "使用 Docker Compose 部署..."
        echo "======================================"

        # 检查 docker-compose
        if ! command -v docker-compose &> /dev/null; then
            echo "错误: docker-compose 未安装"
            exit 1
        fi

        # 构建并启动
        echo "构建镜像..."
        docker build -t todolist-app:latest .

        echo ""
        echo "启动服务..."
        docker-compose up -d

        echo ""
        echo "等待服务启动..."
        sleep 30

        echo ""
        echo "检查服务状态..."
        docker-compose ps

        echo ""
        echo "✓ 部署完成!"
        echo "访问地址: http://localhost:8080/api/todos"
        echo "健康检查: http://localhost:8080/actuator/health"
        echo ""
        echo "查看日志: docker-compose logs -f todolist-app"
        echo "停止服务: docker-compose down"
        ;;

    2)
        echo ""
        echo "使用 Minikube 部署..."
        echo "======================================"

        # 检查 minikube
        if ! command -v minikube &> /dev/null; then
            echo "错误: minikube 未安装"
            echo "安装方法: https://minikube.sigs.k8s.io/docs/start/"
            exit 1
        fi

        # 启动 Minikube
        echo "检查 Minikube 状态..."
        if ! minikube status &> /dev/null; then
            echo "启动 Minikube..."
            minikube start --driver=docker
        else
            echo "✓ Minikube 已运行"
        fi

        echo ""
        echo "配置 Docker 环境..."
        eval $(minikube docker-env)

        echo ""
        echo "构建 Docker 镜像..."
        docker build -t todolist-app:latest .

        echo ""
        echo "部署到 Kubernetes..."
        kubectl apply -f k8s/namespace.yaml
        kubectl apply -f k8s/configmap.yaml
        kubectl apply -f k8s/secret.yaml
        kubectl apply -f k8s/mysql-deployment.yaml

        echo ""
        echo "等待 MySQL 就绪..."
        kubectl wait --for=condition=ready pod -l app=mysql -n todolist --timeout=300s

        echo ""
        kubectl apply -f k8s/app-deployment.yaml

        echo ""
        echo "等待应用就绪..."
        kubectl wait --for=condition=ready pod -l app=todolist-app -n todolist --timeout=300s

        echo ""
        echo "✓ 部署完成!"
        echo ""
        echo "查看资源: kubectl get all -n todolist"
        echo "查看日志: kubectl logs -f deployment/todolist-app -n todolist"
        echo ""
        echo "访问应用 (执行以下命令):"
        echo "kubectl port-forward svc/todolist-service 8080:80 -n todolist"
        echo "然后访问: http://localhost:8080/api/todos"
        echo ""
        echo "或使用: minikube service todolist-service -n todolist"
        ;;

    3)
        echo ""
        echo "部署到云平台 Kubernetes..."
        echo "======================================"

        read -p "请输入镜像仓库地址 (例如: registry.cn-hangzhou.aliyuncs.com/your-namespace): " registry

        echo ""
        echo "构建并推送镜像..."
        docker build -t todolist-app:latest .
        docker tag todolist-app:latest $registry/todolist-app:latest
        docker push $registry/todolist-app:latest

        echo ""
        echo "更新部署配置..."
        sed -i.bak "s|image: todolist-app:latest|image: $registry/todolist-app:latest|g" k8s/app-deployment.yaml
        sed -i.bak "s|imagePullPolicy: IfNotPresent|imagePullPolicy: Always|g" k8s/app-deployment.yaml

        echo ""
        echo "部署到 Kubernetes..."
        kubectl apply -f k8s/

        echo ""
        echo "等待部署完成..."
        kubectl wait --for=condition=ready pod -l app=mysql -n todolist --timeout=300s
        kubectl wait --for=condition=ready pod -l app=todolist-app -n todolist --timeout=300s

        echo ""
        echo "恢复配置文件..."
        mv k8s/app-deployment.yaml.bak k8s/app-deployment.yaml

        echo ""
        echo "✓ 部署完成!"
        echo ""
        echo "查看服务: kubectl get svc -n todolist"
        echo "获取外部访问地址: kubectl get svc todolist-service -n todolist"
        ;;

    *)
        echo "无效选项"
        exit 1
        ;;
esac

echo ""
echo "======================================"
echo "部署完成!"
echo "======================================"
