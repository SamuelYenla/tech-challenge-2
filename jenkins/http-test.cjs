const assert = require('node:assert/strict');

const baseUrl = process.env.TEST_BASE_URL ||
    'http://127.0.0.1:3000';

const sleep = ms =>
    new Promise(resolve => setTimeout(resolve, ms));

async function testApplication() {
    let lastError;

    for (let attempt = 1; attempt <= 20; attempt++) {
        try {
            const root = await fetch(`${baseUrl}/`, {
                signal: AbortSignal.timeout(3000)
            });

            assert.equal(root.status, 200);

            const body = await root.text();
assert.equal(
  body.trim(),
  'Hello, World! Deployed automatically by GitHub Actions and Argo CD.'
);
            const health = await fetch(`${baseUrl}/health`, {
                signal: AbortSignal.timeout(3000)
            });

            assert.equal(health.status, 200);

            console.log('Root endpoint: PASSED');
            console.log('Health endpoint: PASSED');
            return;

        } catch (error) {
            lastError = error;
            await sleep(1000);
        }
    }

    throw lastError;
}

testApplication().catch(error => {
    console.error(error);
    process.exit(1);
});
