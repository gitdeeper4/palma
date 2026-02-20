// PALMA Oasis Health Index API
// Connects to external database
exports.handler = async (event, context) => {
  const headers = {
    'Content-Type': 'application/json',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'Content-Type',
    'Access-Control-Allow-Methods': 'GET, OPTIONS'
  };

  // Handle preflight OPTIONS request
  if (event.httpMethod === 'OPTIONS') {
    return { statusCode: 200, headers, body: '' };
  }

  try {
    // Get query parameters
    const params = event.queryStringParameters || {};
    const site = params.site || 'draa_valley';
    const days = params.days || 7;

    // TODO: Connect to external database
    // Database connection will be added here
    
    return {
      statusCode: 200,
      headers,
      body: JSON.stringify({ 
        message: 'PALMA API - OHI Health endpoint',
        site: site,
        days: days,
        note: 'Database connection pending'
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
