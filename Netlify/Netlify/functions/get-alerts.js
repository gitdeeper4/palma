// PALMA Alerts API
// Returns active alerts from database
exports.handler = async (event, context) => {
  const headers = {
    'Content-Type': 'application/json',
    'Access-Control-Allow-Origin': '*'
  };

  try {
    const params = event.queryStringParameters || {};
    const site = params.site || 'all';
    const severity = params.severity || 'all';

    // TODO: Fetch alerts from database
    
    return {
      statusCode: 200,
      headers,
      body: JSON.stringify({
        message: 'PALMA API - Alerts endpoint',
        site: site,
        severity: severity,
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
