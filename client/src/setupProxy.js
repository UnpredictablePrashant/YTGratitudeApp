const { createProxyMiddleware } = require('http-proxy-middleware');

const GATEWAY_URL = process.env.GATEWAY_URL || 'http://localhost:5000';
const MOODS_API_URL = process.env.MOODS_API_URL || 'http://localhost:5002';
const STATS_API_URL = process.env.STATS_API_URL || 'http://localhost:5003';
const FILES_SERVICE_URL = process.env.FILES_SERVICE_URL || 'http://localhost:5004';
const SERVER_MAIN_URL = process.env.SERVER_MAIN_URL || 'http://localhost:5001';

module.exports = function(app) {
  app.use(
    '/api/journal',
    createProxyMiddleware({
      target: GATEWAY_URL,
      changeOrigin: true,
      pathRewrite: { '^/api/journal': '' },
    })
  );
  app.use(
    '/api/ai',
    createProxyMiddleware({
      target: GATEWAY_URL,
      changeOrigin: true,
      pathRewrite: { '^/api/ai': '' },
    })
  );
  app.use(
    '/api/moods',
    createProxyMiddleware({
      target: MOODS_API_URL,
      changeOrigin: true,
      pathRewrite: { '^/api/moods': '' },
    })
  );
  app.use(
    '/api/stats',
    createProxyMiddleware({
      target: STATS_API_URL,
      changeOrigin: true,
      pathRewrite: { '^/api/stats': '' },
    })
  );
  app.use(
    '/api/files',
    createProxyMiddleware({
      target: FILES_SERVICE_URL,
      changeOrigin: true,
      pathRewrite: { '^/api/files': '' },
    })
  );
  app.use(
    '/api/server',
    createProxyMiddleware({
      target: SERVER_MAIN_URL,
      changeOrigin: true,
      pathRewrite: { '^/api/server': '' },
    })
  );
};
