#!/bin/bash

# 本地部署脚本
# 使用方法: bash scripts/deploy-local.sh [vercel|domestic|both]

set -e

DEPLOY_TYPE=${1:-both}

echo "🚀 开始本地部署..."

# 检查 Node.js 环境
if ! command -v node &> /dev/null; then
    echo "❌ 请先安装 Node.js"
    exit 1
fi

# 安装依赖
echo "📦 安装依赖..."
npm ci

# 构建项目
echo "🔨 构建项目..."
npm run build

if [ "$DEPLOY_TYPE" = "vercel" ] || [ "$DEPLOY_TYPE" = "both" ]; then
    echo "🌍 部署到 Vercel..."
    
    # 检查 Vercel CLI
    if ! command -v vercel &> /dev/null; then
        echo "📥 安装 Vercel CLI..."
        npm i -g vercel
    fi
    
    # 部署到 Vercel
    vercel --prod
fi

if [ "$DEPLOY_TYPE" = "domestic" ] || [ "$DEPLOY_TYPE" = "both" ]; then
    echo "🇨🇳 部署到国内服务器..."
    
    # 检查服务器配置
    if [ -z "$REMOTE_HOST" ] || [ -z "$REMOTE_USER" ] || [ -z "$REMOTE_TARGET_PATH" ]; then
        echo "❌ 请设置环境变量："
        echo "   export REMOTE_HOST=your-server-ip"
        echo "   export REMOTE_USER=deploy"
        echo "   export REMOTE_TARGET_PATH=/var/www/your-domain.com"
        exit 1
    fi
    
    # 使用 rsync 部署
    echo "📤 同步文件到服务器..."
    rsync -avz --delete out/ $REMOTE_USER@$REMOTE_HOST:$REMOTE_TARGET_PATH/
    
    echo "✅ 国内服务器部署完成！"
fi

echo "🎉 部署完成！"