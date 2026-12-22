import { createAppServer } from './http/router.js';

const port = Number(process.env.PORT ?? 4000);
const server = createAppServer();

server.listen(port, () => {
  process.stdout.write(`QL17-M backend listening on http://localhost:${port}\n`);
});

function shutdown() {
  server.close(() => {
    process.exit(0);
  });
}

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
