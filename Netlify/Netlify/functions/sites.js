// PALMA Sites API
// Returns information about monitored oasis sites from database
exports.handler = async (event, context) => {
  const headers = {
    'Content-Type': 'application/json',
    'Access-Control-Allow-Origin': '*'
  };

  try {
    const params = event.queryStringParameters || {};
    const site_id = params.id;

    // TODO: Fetch sites from database
    
    return {
      statusCode: 200,
      headers,
      body: JSON.stringify({
        message: 'PALMA API - Sites endpoint',
        site_id: site_id || 'all',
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
