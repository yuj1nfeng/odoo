# Odoo 17 Docker 部署

一键部署 Odoo 17 开发环境。

## 快速开始

### Windows (PowerShell)
```powershell
.\deploy.ps1
```

### Linux/macOS (Bash)
```bash
chmod +x deploy.sh
./deploy.sh
```

## 手动部署

### 启动服务
```bash
docker compose up -d
```

### 首次初始化数据库
```bash
docker compose run --rm odoo -d odoo -i base --stop-after-init -w admin
```

## 访问信息

| 项目 | 值 |
|------|-----|
| 地址 | http://localhost:8069 |
| 数据库 | odoo |
| 管理员账号 | admin |
| 管理员密码 | admin |

## 常用命令

```bash
# 查看日志
docker compose logs -f odoo

# 停止服务
docker compose down

# 重启服务
docker compose restart

# 进入 Odoo 容器
docker exec -it odoo bash

# 进入 PostgreSQL
docker exec -it pg16 psql -U odoo
```

## 目录结构

```
.volumes/
├── postgres/data/  # PostgreSQL 数据
└── odoo/
    ├── data/       # Odoo 数据
    └── addons/     # 自定义插件目录
```

## 开发自定义模块

将你的自定义模块放入 `.volumes/odoo/addons/` 目录，然后重启 Odoo：

```bash
docker compose restart odoo
```
