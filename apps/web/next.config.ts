import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  allowedDevOrigins: ["127.0.0.1"],
  reactStrictMode: true,
  typescript: {
    tsconfigPath: "../../tsconfig.json",
  },
  poweredByHeader: false,
};

export default nextConfig;
