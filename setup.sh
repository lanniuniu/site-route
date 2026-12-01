
#!/bin/bash

set -e

# =========================
# 基础配置
# =========================

APP_NAME="site-route"
IMAGE_NAME="site-route"
NETWORK_NAME="pw_network"

# =========================
# 1. 更新 Git 仓库
# =========================

echo "[1/6] 更新 Git 仓库..."

git pull --ff-only

# =========================
# 2. 检查 Docker 网络
# =========================

echo "[2/6] 检查 Docker 网络..."

if ! docker network inspect "$NETWORK_NAME" >/dev/null 2>&1; then
    docker network create "$NETWORK_NAME"
fi

# =========================
# 3. 构建 Docker 镜像
# =========================

echo "[3/6] 构建 Docker 镜像..."

docker build \
    -t "${IMAGE_NAME}:latest" \
    .

# =========================
# 4. 检查 Nginx 配置
# =========================

echo "[4/6] 检查 Nginx 配置..."

docker run --rm \
    --network "$NETWORK_NAME" \
    "${IMAGE_NAME}:latest" \
    nginx -t

# =========================
# 5. 重建 Gateway 容器
# =========================

echo "[5/6] 重建 Gateway 容器..."

# 删除旧容器（如果存在）
if docker ps -a --format '{{.Names}}' | grep -qx "$APP_NAME"; then
    docker rm -f "$APP_NAME"
fi

# 启动新容器
docker run -d \
    --name "$APP_NAME" \
    --restart unless-stopped \
    --network "$NETWORK_NAME" \
    -p 80:80 \
    "${IMAGE_NAME}:latest"

# =========================
# 6. 部署完成
# =========================

echo "[6/6] 检查运行状态..."

sleep 2

docker container prune -f
docker image prune -f
docker builder prune -a -f

docker ps --filter "name=$APP_NAME"

echo "================================"
echo "Nginx Gateway 部署完成！"
echo "================================"
