
const { test } = require('node:test');
const assert = require('node:assert/strict');
const { once } = require('node:events');

const app = require('../server');

test('Application endpoints work correctly', async (t) => {
    // Start a temporary server on an available port
    const server = app.listen(0, '127.0.0.1');
    await once(server, 'listening');

    // Stop the temporary server after testing
    t.after(() => {
        return new Promise((resolve, reject) => {
            server.close((error) => {
                if (error) reject(error);
                else resolve();
            });
        });
    });

    const port = server.address().port;
    const baseUrl = `http://127.0.0.1:${port}`;

    // Test the main application endpoint
    await t.test('GET / returns Hello, World! Deployed automatically by GitHub Actions and Argo CD.', async () => {
        const response = await fetch(`${baseUrl}/`);

        assert.equal(response.status, 200);
        assert.equal(await response.text(), 'Hello, World! Deployed automatically by GitHub Actions and Argo CD.');
    });

  // Test the main application endpoint
  await t.test('GET / returns the GitOps message', async () => {
    const response = await fetch(`${baseUrl}/`);

    assert.equal(response.status, 200);
    assert.equal(
      await response.text(),
      'Hello, World! Deployed automatically by GitHub Actions and Argo CD.'
    );
  });

  // Test the health-check endpoint
  await t.test('GET /health returns healthy status', async () => {
    const response = await fetch(`${baseUrl}/health`);
    const data = await response.json();

    assert.equal(response.status, 200);
    assert.equal(data.status, 'healthy');
    assert.equal(data.service, 'hello-world');
  });
});
