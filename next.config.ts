import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  /* config options here */
  transpilePackages: ["antd", "@ant-design/icons"],
  experimental: {
    optimizePackageImports: ["antd", "@ant-design/icons"],
  },
  // 静态导出配置，用于部署到静态服务器
  output: "export",
  trailingSlash: true,
  images: {
    unoptimized: true,
  },
  // 基础路径配置（如果需要部署到子目录）
  // basePath: '/resume',
  // assetPrefix: '/resume',
};

export default nextConfig;
