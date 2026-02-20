// PALMA Oasis Zones API
// Returns monitoring zones for each site from database
exports.handler = async (event, context) => {
  const headers = {
    'Content-Type': 'application/json',
    'Access-Control-Allow-Origin': '*'
  };

  try {
    const params = event.queryStringParameters || {};
    const site = params.site || 'all';

    // TODO: Fetch zones from database
    
    return {
      statusCode: 200,
      headers,
      body: JSON.stringify({ 
        message: 'PALMA API - Zones endpoint',
        site: site,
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
