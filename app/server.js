
const express = require('express');

const app = express();

const PORT = process.env.PORT || 3000;
const HOST = '0.0.0.0';

// Disable unnecessary framework information
app.disable('x-powered-by');

// Main application endpoint
app.get('/', (req, res) => {
  res.status(200).send('Hello, World! Deployed automatically by GitHub Actions and Argo CD.');
});

// Application health-check endpoint
app.get('/health', (req, res) => {
    res.status(200).json({
        status: 'healthy',
        service: 'hello-world'
    });
});

// Start the server when executed directly
if (require.main === module) {
    app.listen(PORT, HOST, () => {
        console.log(`Server running on port ${PORT}`);
    });
}

// Export the application for automated testing
module.exports = app;

