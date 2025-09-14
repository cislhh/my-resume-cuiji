#!/bin/bash

# 国内服务器部署脚本
# 使用方法: bash scripts/setup-domestic-server.sh

set -e

echo "🚀 开始配置国内服务器..."

# 检查是否为 root 用户
if [ "$EUID" -ne 0 ]; then
    echo "❌ 请使用 root 用户运行此脚本"
    exit 1
fi

# 更新系统包
echo "📦 更新系统包..."
apt update && apt upgrade -y

# 安装必要软件
echo "🔧 安装必要软件..."
apt install -y nginx certbot python3-certbot-nginx curl wget git

# 创建网站目录
DOMAIN="your-domain.com"  # 请替换为你的域名
WEB_ROOT="/var/www/$DOMAIN"

echo "📁 创建网站目录: $WEB_ROOT"
mkdir -p $WEB_ROOT
chown -R www-data:www-data $WEB_ROOT

# 创建 Nginx 配置
echo "⚙️ 配置 Nginx..."
cat > /etc/nginx/sites-available/$DOMAIN << EOF
server {
    listen 80;
    listen [::]:80;
    server_name $DOMAIN www.$DOMAIN;
    
    root $WEB_ROOT;
    index index.html index.htm;
    
    # Gzip 压缩
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css text/xml text/javascript application/javascript application/xml+rss application/json;
    
    # 安全头
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header Referrer-Policy "no-referrer-when-downgrade" always;
    add_header Content-Security-Policy "default-src 'self' http: https: data: blob: 'unsafe-inline'" always;
    
    location / {
        try_files \$uri \$uri/ =404;
    }
    
    # 静态资源缓存
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
        access_log off;
    }
    
    # HTML 文件缓存
    location ~* \.html$ {
        expires 1h;
        add_header Cache-Control "public";
    }
    
    # 禁止访问隐藏文件
    location ~ /\. {
        deny all;
        access_log off;
        log_not_found off;
    }
}
EOF

# 启用站点
ln -sf /etc/nginx/sites-available/$DOMAIN /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default

# 测试 Nginx 配置
echo "🧪 测试 Nginx 配置..."
nginx -t

# 重启 Nginx
echo "🔄 重启 Nginx..."
systemctl restart nginx
systemctl enable nginx

# 配置防火墙
echo "🔥 配置防火墙..."
ufw allow 'Nginx Full'
ufw allow ssh
ufw --force enable

# 创建部署用户
echo "👤 创建部署用户..."
useradd -m -s /bin/bash deploy
usermod -aG www-data deploy

# 创建 SSH 密钥目录
mkdir -p /home/deploy/.ssh
chown deploy:deploy /home/deploy/.ssh
chmod 700 /home/deploy/.ssh

# 设置部署目录权限
chown -R deploy:www-data $WEB_ROOT
chmod -R 755 $WEB_ROOT

echo "✅ 服务器配置完成！"
echo ""
echo "📋 接下来的步骤："
echo "1. 将你的 SSH 公钥添加到 /home/deploy/.ssh/authorized_keys"
echo "2. 在域名管理后台配置 DNS 解析到此服务器 IP"
echo "3. 运行 SSL 证书申请命令："
echo "   certbot --nginx -d $DOMAIN -d www.$DOMAIN"
echo "4. 在 GitHub Secrets 中配置："
echo "   SSH_PRIVATE_KEY: 你的私钥"
echo "   REMOTE_HOST: $(curl -s ifconfig.me)"
echo "   REMOTE_USER: deploy"
echo "   REMOTE_TARGET_PATH: $WEB_ROOT"
echo ""
echo "🌐 服务器 IP: $(curl -s ifconfig.me)"
echo "📁 网站目录: $WEB_ROOT"