# 简历网站部署指南

## 概述

本项目采用双线部署策略，实现国内外皆可快速访问：

- **国外访问**：通过 Vercel 部署，利用其全球 CDN 网络
- **国内访问**：通过国内服务器 + CDN 部署，提供更快的国内访问速度

## 部署架构

```
GitHub Repository
       ↓
   GitHub Actions
       ↓
    ┌─────┴─────┐
    ↓           ↓
  Vercel    国内服务器
  (国外)      (国内)
    ↓           ↓
  全球CDN    国内CDN
```

## 准备工作

### 1. 域名准备

你需要准备一个域名，推荐在以下平台购买：

- **国外域名商**：Namecheap、GoDaddy、Cloudflare
- **国内域名商**：阿里云、腾讯云、华为云

### 2. 服务器准备

#### 国外部署 - Vercel

- 免费账户即可使用
- 自动 HTTPS 证书
- 全球 CDN 加速

#### 国内部署 - 服务器选择

- **云服务器**：阿里云 ECS、腾讯云 CVM、华为云 ECS
- **静态托管**：阿里云 OSS、腾讯云 COS、七牛云
- **CDN 服务**：阿里云 CDN、腾讯云 CDN、华为云 CDN

## 配置步骤

### 第一步：GitHub Secrets 配置

在 GitHub 仓库的 Settings → Secrets and variables → Actions 中添加以下密钥：

#### Vercel 相关

```
VERCEL_TOKEN=你的Vercel访问令牌
VERCEL_ORG_ID=你的Vercel组织ID
VERCEL_PROJECT_ID=你的Vercel项目ID
```

#### 国内服务器相关

```
SSH_PRIVATE_KEY=服务器SSH私钥
REMOTE_HOST=服务器IP地址
REMOTE_USER=服务器用户名
REMOTE_TARGET_PATH=部署目标路径
```

### 第二步：Vercel 配置

1. 访问 [Vercel](https://vercel.com) 并登录
2. 点击 "New Project"
3. 导入你的 GitHub 仓库
4. 在项目设置中获取：
   - Organization ID
   - Project ID
5. 生成 Access Token：Account Settings → Tokens → Create

### 第三步：国内服务器配置

#### 服务器环境准备

```bash
# 安装 Nginx
sudo apt update
sudo apt install nginx

# 创建网站目录
sudo mkdir -p /var/www/your-domain.com
sudo chown -R $USER:$USER /var/www/your-domain.com
```

#### Nginx 配置

创建 `/etc/nginx/sites-available/your-domain.com`：

```nginx
server {
    listen 80;
    listen [::]:80;
    server_name your-domain.com www.your-domain.com;

    root /var/www/your-domain.com;
    index index.html index.htm;

    location / {
        try_files $uri $uri/ =404;
    }

    # 静态资源缓存
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
```

启用配置：

```bash
sudo ln -s /etc/nginx/sites-available/your-domain.com /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

### 第四步：域名解析配置

在域名管理后台配置 DNS 解析：

#### 国外解析（Vercel）

```
类型: CNAME
名称: @
值: cname.vercel-dns.com

类型: CNAME
名称: www
值: cname.vercel-dns.com
```

#### 国内解析（智能解析）

```
线路类型: 境外
类型: CNAME
名称: @
值: cname.vercel-dns.com

线路类型: 境内
类型: A
名称: @
值: 你的国内服务器IP

线路类型: 境内
类型: CNAME
名称: www
值: 你的CDN域名（如果有）
```

### 第五步：SSL 证书配置

#### Vercel 自动配置

Vercel 会自动为你的域名配置 SSL 证书。

#### 国内服务器 SSL 配置

使用 Let's Encrypt 免费证书：

```bash
# 安装 Certbot
sudo apt install certbot python3-certbot-nginx

# 申请证书
sudo certbot --nginx -d your-domain.com -d www.your-domain.com

# 自动续期
sudo crontab -e
# 添加以下行
0 12 * * * /usr/bin/certbot renew --quiet
```

## 部署流程

### 自动部署

1. 将代码推送到 `main` 分支
2. GitHub Actions 自动触发构建
3. 同时部署到 Vercel 和国内服务器
4. 几分钟后即可访问更新后的网站

### 手动部署

```bash
# 本地构建
npm run build

# 部署到 Vercel
npx vercel --prod

# 部署到国内服务器
rsync -avz --delete out/ user@your-server:/var/www/your-domain.com/
```

## 性能优化

### CDN 配置

- **国外**：Vercel 自动提供全球 CDN
- **国内**：配置阿里云/腾讯云 CDN，设置缓存规则

### 缓存策略

- 静态资源：1 年缓存
- HTML 文件：短期缓存
- API 响应：根据内容类型设置

## 监控和维护

### 网站监控

推荐使用以下服务监控网站可用性：

- UptimeRobot（免费）
- Pingdom
- 阿里云监控

### 性能测试

使用以下工具测试访问速度：

- [Ping.cn](https://ping.cn) - 国内网络测试
- [GTmetrix](https://gtmetrix.com) - 全球性能测试
- [PageSpeed Insights](https://pagespeed.web.dev) - Google 性能测试

## 故障排除

### 常见问题

1. **GitHub Actions 部署失败**

   - 检查 Secrets 配置是否正确
   - 确认服务器 SSH 连接正常

2. **域名解析不生效**

   - 等待 DNS 传播（最多 24 小时）
   - 检查域名解析配置

3. **SSL 证书问题**

   - 确认域名解析正确
   - 检查防火墙设置

4. **国内访问慢**
   - 检查 CDN 配置
   - 优化服务器配置

## 成本估算

### 免费方案

- GitHub：免费
- Vercel：免费（有限制）
- 域名：约 $10-15/年
- 国内服务器：约 ¥100-200/年

### 付费方案

- Vercel Pro：$20/月
- 国内 CDN：约 ¥50-100/月
- 监控服务：约 ¥20-50/月

## 总结

通过这套双线部署方案，你可以实现：

- 国外用户通过 Vercel 快速访问
- 国内用户通过国内服务器快速访问
- 自动化部署，代码推送即更新
- 高可用性和性能优化

这样既保证了全球用户的访问体验，又充分利用了不同地区的网络优势。
