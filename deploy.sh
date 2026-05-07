#!/bin/bash

set -e

echo "========================================="
echo "  Odoo 17 一键部署脚本"
echo "========================================="

# 检查 Docker 是否安装
if ! command -v docker &> /dev/null; then
    echo "❌ 错误: Docker 未安装，请先安装 Docker"
    exit 1
fi

# 检查 Docker Compose 是否安装
if ! docker compose version &> /dev/null; then
    echo "❌ 错误: Docker Compose 未安装，请先安装 Docker Compose"
    exit 1
fi

echo "✅ Docker 环境检查通过"

# 创建必要的目录
echo "📁 创建数据目录..."
mkdir -p .volumes/postgres/data
mkdir -p .volumes/odoo/data
mkdir -p .volumes/odoo/addons

# 设置权限 (Linux/macOS)
echo "🔧 设置目录权限..."
chmod -R 777 .volumes

# 停止已存在的容器
echo "🛑 清理旧容器..."
docker compose down 2>/dev/null || true

# 启动 PostgreSQL
echo "🐘 启动 PostgreSQL..."
docker compose up -d postgres

# 等待 PostgreSQL 就绪
echo "⏳ 等待 PostgreSQL 启动..."
until docker exec pg16 pg_isready -U odoo -h localhost; do
    sleep 2
done
echo "✅ PostgreSQL 已就绪"

# 初始化 Odoo 数据库
echo "🔧 初始化 Odoo 数据库..."
docker compose run --rm odoo -d odoo -i base --stop-after-init -w admin

# 启动完整服务
echo "🚀 启动 Odoo 服务..."
docker compose up -d

echo ""
echo "========================================="
echo "  ✅ 部署完成！"
echo "========================================="
echo "📊 服务状态:"
docker compose ps
echo ""
echo "🌐 访问地址: http://localhost:8069"
echo "👤 默认管理员: admin"
echo "🔑 默认密码: admin"
echo ""
echo "📝 查看日志: docker compose logs -f odoo"
echo "🛑 停止服务: docker compose down"
echo "========================================="
