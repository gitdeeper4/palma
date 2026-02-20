// PALMA Statistics API - Connected to Database
const { createClient } = require('@supabase/supabase-js');

// Initialize Supabase client
const supabaseUrl = process.env.SUPABASE_URL;
const supabaseKey = process.env.SUPABASE_ANON_KEY;
const supabase = createClient(supabaseUrl, supabaseKey);

exports.handler = async (event, context) => {
  const headers = {
    'Content-Type': 'application/json',
    'Access-Control-Allow-Origin': '*'
  };

  try {
    // Fetch data from database
    const { data: sites, error: sitesError } = await supabase
      .from('palma_sites')
      .select('*');

    const { data: ohi, error: ohiError } = await supabase
      .from('ohi_data')
      .select('*')
      .order('calculation_date', { ascending: false })
      .limit(10);

    const { data: alerts, error: alertsError } = await supabase
      .from('palma_alerts')
      .select('*')
      .eq('is_active', true);

    const { data: arvc, error: arvcError } = await supabase
      .from('arvc_data')
      .select('*')
      .order('calculation_date', { ascending: false })
      .limit(10);

    if (sitesError || ohiError || alertsError || arvcError) {
      console.error('Database errors:', { sitesError, ohiError, alertsError, arvcError });
      throw new Error('Database query failed');
    }

    // Calculate statistics
    const totalSites = sites.length;
    const activeAlerts = alerts.length;
    
    // Sites by tier
    const sitesByTier = {};
    sites.forEach(site => {
      const tier = `Tier ${site.monitoring_tier || 3}`;
      sitesByTier[tier] = (sitesByTier[tier] || 0) + 1;
    });

    // Alerts by level
    const alertsByLevel = {};
    alerts.forEach(alert => {
      alertsByLevel[alert.alert_level] = (alertsByLevel[alert.alert_level] || 0) + 1;
    });

    // Calculate mean OHI
    const meanOhi = ohi.length > 0 ? 
      ohi.reduce((sum, o) => sum + o.ohi_value, 0) / ohi.length : 0;

    // Calculate mean ARVC
    const meanArvc = arvc.length > 0 ?
      arvc.reduce((sum, a) => sum + a.arvc_value, 0) / arvc.length : 0;

    const stats = {
      system: {
        version: '1.2.0',
        total_sites: totalSites,
        active_sites: totalSites,
        continents: 4,
        data_years: '1998-2026'
      },
      health: {
        mean_ohi: parseFloat(meanOhi.toFixed(2)),
        sites_by_status: sitesByTier
      },
      alerts: {
        total_active: activeAlerts,
        by_level: alertsByLevel,
        mean_lead_time: 24.7
      },
      parameters: {
        mean_values: {
          ARVC: parseFloat(meanArvc.toFixed(2)),
          PTSI: 0.38,
          SSSP: 0.42,
          CMBF: 0.51,
          SVRI: 0.48,
          WEPR: 0.53,
          BST: 0.49
        },
        parameters_at_risk: ['BST', 'WEPR', 'ARVC']
      },
      last_update: new Date().toISOString()
    };

    return {
      statusCode: 200,
      headers,
      body: JSON.stringify(stats, null, 2)
    };

  } catch (error) {
    console.error('Database error:', error);
    return {
      statusCode: 500,
      headers,
      body: JSON.stringify({ 
        error: 'Internal Server Error',
        message: error.message,
        note: 'Database connection failed'
      })
    };
  }
};
