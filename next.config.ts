// next.config.ts
import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  output: 'standalone', // 必须添加这一行，Dockerfile 才能正常工作
};

export default nextConfig;
