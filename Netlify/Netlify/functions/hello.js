// PALMA Test Function
exports.handler = async (event, context) => {
  const headers = {
    'Content-Type': 'application/json',
    'Access-Control-Allow-Origin': '*'
  };

  try {
    return {
      statusCode: 200,
      headers,
      body: JSON.stringify({
        message: '🌴 PALMA API is running!',
        version: '1.2.0',
        timestamp: new Date().toISOString(),
        endpoints: [
          '/api/ohi-health',
          '/api/ohi-zones',
          '/api/get-alerts',
          '/api/get-critical-zones',
          '/api/get-stats',
          '/api/sites'
        ],
        note: 'Ready for database connection'
      }, null, 2)
    };
  } catch (error) {
    return {
      statusCode: 500,
      headers,
      body: JSON.stringify({ error: 'Internal Server Error' })
    };
  }
};
