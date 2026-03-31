#!/bin/bash
# 宝塔环境部署脚本
# 使用方法: ./deploy.sh [up|down|restart|logs|build]

set -e

COMPOSE_FILE="docker-compose.prod.yml"
ENV_FILE=".env.prod"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查环境
check_env() {
    if [ ! -f "$ENV_FILE" ]; then
        log_error "找不到 $ENV_FILE 文件"
        log_info "请复制 .env.prod.example 为 .env.prod 并配置环境变量"
        exit 1
    fi
    log_info "环境文件检查通过"
}

# 启动服务
up() {
    check_env
    log_info "启动 Docker 服务..."
    docker-compose -f $COMPOSE_FILE --env-file $ENV_FILE up -d --build
    
    log_info "等待服务启动..."
    sleep 10
    
    log_info "服务状态:"
    docker-compose -f $COMPOSE_FILE ps
    
    log_info "部署完成!"
    echo ""
    echo "访问地址:"
    echo "  前端: http://127.0.0.1:3000 (通过宝塔 Nginx 反代访问)"
    echo "  管理后台: http://127.0.0.1:3001 (通过宝塔 Nginx 反代访问)"
    echo "  后端 API: http://127.0.0.1:8092"
    echo ""
    echo "请确保宝塔 Nginx 已配置反向代理"
}

# 停止服务
down() {
    log_info "停止 Docker 服务..."
    docker-compose -f $COMPOSE_FILE down
    log_info "服务已停止"
}

# 重启服务
restart() {
    down
    up
}

# 查看日志
logs() {
    docker-compose -f $COMPOSE_FILE logs -f --tail=100
}

# 构建镜像
build() {
    log_info "构建 Docker 镜像..."
    docker-compose -f $COMPOSE_FILE build --no-cache
    log_info "镜像构建完成"
}

# 更新部署
update() {
    log_info "拉取最新代码..."
    git pull
    
    log_info "重新构建并启动..."
    docker-compose -f $COMPOSE_FILE --env-file $ENV_FILE up -d --build
    
    log_info "清理旧镜像..."
    docker image prune -f
    
    log_info "更新完成!"
}

# 查看状态
status() {
    docker-compose -f $COMPOSE_FILE ps
}

# 帮助信息
help() {
    echo "使用方法: $0 [命令]"
    echo ""
    echo "可用命令:"
    echo "  up       启动所有服务"
    echo "  down     停止所有服务"
    echo "  restart  重启所有服务"
    echo "  logs     查看日志 (实时)"
    echo "  build    重新构建镜像"
    echo "  update   拉取代码并更新部署"
    echo "  status   查看服务状态"
    echo "  help     显示此帮助信息"
}

# 主入口
case "${1:-help}" in
    up)
        up
        ;;
    down)
        down
        ;;
    restart)
        restart
        ;;
    logs)
        logs
        ;;
    build)
        build
        ;;
    update)
        update
        ;;
    status)
        status
        ;;
    help|*)
        help
        ;;
esac
