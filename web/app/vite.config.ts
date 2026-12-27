import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'

// TT Desktop 的内部渲染层。产物被 Go 嵌入后只由 Desktop 的私有后端在 /debug/
// 提供（普通浏览器无访问令牌）。这里只保留生产构建，不再启动浏览器开发服务器。
export default defineConfig({
  base: '/debug/',
  plugins: [react(), tailwindcss()],
  build: {
    // 直接产出到 dist 根；base 决定资源 URL 与路由前缀。
    outDir: '../dist',
    emptyOutDir: true,
    chunkSizeWarningLimit: 9000,
  },
})
