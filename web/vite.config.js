import { defineConfig } from 'vite';
import vue from '@vitejs/plugin-vue';
import path from 'path';
import fs from 'fs';
const portalRoot = path.resolve(__dirname, '..');
function servePortalData() {
    return {
        name: 'serve-portal-data',
        configureServer(server) {
            server.middlewares.use((req, res, next) => {
                const url = req.url?.split('?')[0] ?? '';
                if (url === '/manifest.json' ||
                    /^\/\d{4}\/\d{2}\/\d{2}\/data\.json$/.test(url) ||
                    /^\/weekly\/\d{4}-W\d{2}\/data\.json$/.test(url)) {
                    const filePath = path.join(portalRoot, url.replace(/^\//, '').replace(/\//g, path.sep));
                    if (fs.existsSync(filePath)) {
                        res.setHeader('Content-Type', 'application/json; charset=utf-8');
                        fs.createReadStream(filePath).pipe(res);
                        return;
                    }
                }
                next();
            });
        },
    };
}
export default defineConfig({
    plugins: [vue(), servePortalData()],
    base: './',
    build: {
        outDir: path.resolve(__dirname, '../dist-web'),
        emptyOutDir: true,
    },
    resolve: {
        alias: {
            '@': path.resolve(__dirname, 'src'),
        },
    },
});
