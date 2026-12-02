const http = require('http');
const path = require('path');
const express = require('express');
const cors = require('cors');
const { ApolloServer } = require('@apollo/server');
const { expressMiddleware } = require('@apollo/server/express4');
const { ApolloServerPluginDrainHttpServer } = require('@apollo/server/plugin/drainHttpServer');

const { loadConfig } = require('./config');
const { openDatabase } = require('./db');
const { typeDefs } = require('./schema');
const { createResolvers } = require('./resolvers');
const { createAuthService } = require('./auth/service');
const { createMarketService } = require('./market');
const { formatGraphQLError } = require('./errors');

async function createApp(overrides = {}) {
  const config = loadConfig(overrides);
  const db = openDatabase(config.dbPath);
  const auth = createAuthService(db, config);
  const market = createMarketService(db, config);
  const app = express();
  const httpServer = http.createServer(app);
  const server = new ApolloServer({
    typeDefs,
    resolvers: createResolvers(market),
    introspection: !config.isProduction,
    formatError: formatGraphQLError,
    plugins: [ApolloServerPluginDrainHttpServer({ httpServer })],
  });
  await server.start();

  app.use(cors());
  app.get('/health', (_req, res) => res.status(200).json({ status: 'ok' }));
  app.use(express.json({ limit: '1mb' }));
  app.use('/graphql', expressMiddleware(server, {
    context: async ({ req }) => {
      const match = /^Bearer\s+(.+)$/i.exec(req.headers.authorization || '');
      const user = match ? auth.getUserFromAccessToken(match[1]) : null;
      return { auth, user, market };
    },
  }));
  app.use('/media/files', express.static(path.resolve(config.uploadDirectory)));
  app.post('/media/upload', async (req, res) => {
    try {
      const match = /^Bearer\s+(.+)$/i.exec(req.headers.authorization || '');
      const user = match ? auth.getUserFromAccessToken(match[1]) : null;
      if (!user) return res.status(401).json({ code: 'UNAUTHENTICATED', message: 'Please log in to continue.' });
      const boundary = /boundary=(?:"([^"]+)"|([^;]+))/i.exec(req.headers['content-type'] || '');
      if (!boundary) return res.status(400).json({ code: 'INVALID_MULTIPART', message: 'Use multipart/form-data.' });
      const chunks = [];
      for await (const chunk of req) chunks.push(chunk);
      const body = Buffer.concat(chunks).toString('binary');
      const delimiter = `--${boundary[1] || boundary[2]}`;
      let kind;
      let filename = 'upload.bin';
      let file;
      for (const part of body.split(delimiter)) {
        const headerEnd = part.indexOf('\r\n\r\n');
        if (headerEnd < 0) continue;
        const headers = part.slice(0, headerEnd);
        const value = part.slice(headerEnd + 4).replace(/\r\n--?$/, '');
        if (/name="kind"/i.test(headers)) kind = value.trim();
        if (/name="file"/i.test(headers)) {
          filename = /filename="([^"]+)"/i.exec(headers)?.[1] || filename;
          file = Buffer.from(value, 'binary');
        }
      }
      if (!file || !kind) return res.status(400).json({ code: 'INVALID_UPLOAD', message: 'A file and kind are required.' });
      const extension = path.extname(filename).toLowerCase();
      const allowed = kind === 'IMAGE' ? ['.jpg', '.jpeg', '.png', '.webp'] : ['.mp4', '.mov'];
      const max = kind === 'IMAGE' ? 5 * 1024 * 1024 : 100 * 1024 * 1024;
      if (!allowed.includes(extension)) return res.status(415).json({ code: 'UNSUPPORTED_FORMAT', message: 'Use jpg, jpeg, png, webp, mp4, or mov.' });
      if (file.length > max) return res.status(413).json({ code: 'FILE_TOO_LARGE', message: 'The selected file is too large.' });
      return res.json(await market.uploadMedia({ user, kind, buffer: file, filename }));
    } catch (error) {
      console.error('Media upload failed:', error);
      return res.status(500).json({ code: 'UPLOAD_FAILED', message: 'The file could not be uploaded.' });
    }
  });
  app.get('/api/status', (req, res) => res.json({ status: 'running', version: '1.1.0', timestamp: new Date().toISOString() }));

  return {
    config,
    db,
    async listen(port = config.port) {
      await new Promise((resolve) => httpServer.listen({ port }, resolve));
      return httpServer.address().port;
    },
    async close() {
      await server.stop();
      if (httpServer.listening) await new Promise((resolve) => httpServer.close(resolve));
      db.close();
    },
  };
}

module.exports = { createApp };
