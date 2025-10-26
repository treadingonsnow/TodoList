#!/bin/bash

# TodoList API 测试脚本

BASE_URL="http://localhost:8080/api/todos"

echo "======================================"
echo "TodoList API 测试"
echo "======================================"
echo ""

# 1. 创建待办事项
echo "1. 创建待办事项..."
curl -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{
    "title": "学习 Kubernetes",
    "description": "完成 K8s 基础教程",
    "completed": false,
    "priority": "HIGH",
    "dueDate": "2025-10-30T18:00:00"
  }' | jq .

echo -e "\n"

curl -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{
    "title": "编写项目文档",
    "description": "完成 README 文档编写",
    "completed": false,
    "priority": "MEDIUM",
    "dueDate": "2025-10-28T12:00:00"
  }' | jq .

echo -e "\n"

curl -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{
    "title": "代码审查",
    "description": "审查团队代码",
    "completed": true,
    "priority": "LOW",
    "dueDate": "2025-10-25T15:00:00"
  }' | jq .

echo -e "\n"

# 2. 获取所有待办事项
echo "2. 获取所有待办事项..."
curl -X GET $BASE_URL | jq .
echo -e "\n"

# 3. 获取待办事项总数
echo "3. 获取待办事项总数..."
curl -X GET $BASE_URL/count | jq .
echo -e "\n"

# 4. 按完成状态查询
echo "4. 查询未完成的待办事项..."
curl -X GET $BASE_URL/status/false | jq .
echo -e "\n"

echo "5. 查询已完成的待办事项..."
curl -X GET $BASE_URL/status/true | jq .
echo -e "\n"

# 6. 按优先级查询
echo "6. 查询高优先级待办事项..."
curl -X GET $BASE_URL/priority/HIGH | jq .
echo -e "\n"

# 7. 搜索待办事项
echo "7. 搜索包含 'Kubernetes' 的待办事项..."
curl -X GET "$BASE_URL/search?title=Kubernetes" | jq .
echo -e "\n"

# 8. 更新待办事项
echo "8. 更新待办事项 ID=1..."
curl -X PUT $BASE_URL/1 \
  -H "Content-Type: application/json" \
  -d '{
    "title": "学习 Kubernetes",
    "description": "已完成 K8s 基础教程",
    "completed": true,
    "priority": "HIGH",
    "dueDate": "2025-10-30T18:00:00"
  }' | jq .
echo -e "\n"

# 9. 获取单个待办事项
echo "9. 获取待办事项 ID=1..."
curl -X GET $BASE_URL/1 | jq .
echo -e "\n"

# 10. 健康检查
echo "10. 健康检查..."
curl -X GET http://localhost:8080/actuator/health | jq .
echo -e "\n"

echo "======================================"
echo "测试完成!"
echo "======================================"
