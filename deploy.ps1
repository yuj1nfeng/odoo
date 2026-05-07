Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "  Odoo 17 一键部署脚本" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# 检查 Docker 是否安装
try {
    $null = docker --version
    Write-Host "✅ Docker 环境检查通过" -ForegroundColor Green
} catch {
    Write-Host "❌ 错误: Docker 未安装，请先安装 Docker" -ForegroundColor Red
    exit 1
}

# 检查 Docker Compose 是否安装
try {
    $null = docker compose version
} catch {
    Write-Host "❌ 错误: Docker Compose 未安装，请先安装 Docker Compose" -ForegroundColor Red
    exit 1
}

# 创建必要的目录
Write-Host "📁 创建数据目录..." -ForegroundColor Yellow
New-Item -ItemType Directory -Force -Path ".volumes\postgres\data" | Out-Null
New-Item -ItemType Directory -Force -Path ".volumes\odoo\data" | Out-Null
New-Item -ItemType Directory -Force -Path ".volumes\odoo\addons" | Out-Null

# 停止已存在的容器
Write-Host "🛑 清理旧容器..." -ForegroundColor Yellow
docker compose down 2>$null | Out-Null

# 启动 PostgreSQL
Write-Host "🐘 启动 PostgreSQL..." -ForegroundColor Yellow
docker compose up -d postgres

# 等待 PostgreSQL 就绪
Write-Host "⏳ 等待 PostgreSQL 启动..." -ForegroundColor Yellow
do {
    Start-Sleep -Seconds 2
    $result = docker exec pg16 pg_isready -U odoo -h localhost 2>$null
} while (-not ($result -match "accepting connections"))
Write-Host "✅ PostgreSQL 已就绪" -ForegroundColor Green

# 初始化 Odoo 数据库
Write-Host "🔧 初始化 Odoo 数据库..." -ForegroundColor Yellow
docker compose run --rm odoo -d odoo -i base --stop-after-init -w admin

# 启动完整服务
Write-Host "🚀 启动 Odoo 服务..." -ForegroundColor Yellow
docker compose up -d

Write-Host ""
Write-Host "=========================================" -ForegroundColor Green
Write-Host "  ✅ 部署完成！" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host "📊 服务状态:" -ForegroundColor Cyan
docker compose ps
Write-Host ""
Write-Host "🌐 访问地址: http://localhost:8069" -ForegroundColor Cyan
Write-Host "👤 默认管理员: admin" -ForegroundColor Cyan
Write-Host "🔑 默认密码: admin" -ForegroundColor Cyan
Write-Host ""
Write-Host "📝 查看日志: docker compose logs -f odoo" -ForegroundColor Cyan
Write-Host "🛑 停止服务: docker compose down" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Green
