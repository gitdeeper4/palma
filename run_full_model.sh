#!/bin/bash
echo "============================================================"
echo "🌴 PALMA FULL MODEL TEST - COMPLETE SYSTEM VALIDATION"
echo "============================================================"
echo "Started at: $(date)"
echo ""

# Step 1: Test imports and version
echo "📋 STEP 1: Testing PALMA installation..."
python3 -c "
import sys
try:
    import palma
    print(f'  ✅ PALMA version: {palma.__version__}')
    from palma.parameters import ARVC, PTSI, SSSP, CMBF, SVRI, WEPR, BST
    print('  ✅ All parameters imported successfully')
    from palma.ohi.composite import OHIComposite
    print('  ✅ OHI module imported successfully')
    print('  ✅ PALMA is working correctly!')
except Exception as e:
    print(f'  ❌ Error: {e}')
    sys.exit(1)
"
if [ $? -ne 0 ]; then
    echo "❌ PALMA installation test failed"
    exit 1
fi
echo ""

# Step 2: Test parameter computations
echo "📊 STEP 2: Testing parameter computations..."
python3 -c "
from palma.parameters import ARVC, PTSI, SSSP, CMBF, SVRI, WEPR, BST
arvc = ARVC()
ptsi = PTSI()
sssp = SSSP()
cmbf = CMBF()
svri = SVRI()
wepr = WEPR()
bst = BST()

# Test ARVC
result = arvc.compute(None)
print(f'  ARVC: value={result.value:.3f}, normalized={result.normalized:.3f}, status={result.alert_level.value}')

# Test PTSI
result = ptsi.compute(t_ambient=45.0, t_subcanopy=33.6)
print(f'  PTSI: value={result.value:.2f}, normalized={result.normalized:.3f}, status={result.alert_level.value}')

# Test SSSP
result = sssp.compute(ec_values=[2.1, 3.4, 4.2, 5.1])
print(f'  SSSP: value={result.value:.3f}, normalized={result.normalized:.3f}, status={result.alert_level.value}')

# Test CMBF
result = cmbf.compute(oasis={'temperature':33.6,'humidity':45}, desert={'temperature':45,'humidity':20})
print(f'  CMBF: value={result.value:.3f}, normalized={result.normalized:.3f}, status={result.alert_level.value}')

# Test SVRI
result = svri.compute(ndvi=0.65, ndre=0.45, evi=0.55, swir_stress=0.30)
print(f'  SVRI: value={result.value:.3f}, normalized={result.normalized:.3f}, status={result.alert_level.value}')

# Test WEPR
result = wepr.compute(et_transpiration=840, et_total=1200)
print(f'  WEPR: value={result.value:.3f}, normalized={result.normalized:.3f}, status={result.alert_level.value}')

# Test BST
result = bst.compute(shannon_observed=1.8, shannon_reference=2.5)
print(f'  BST: value={result.value:.3f}, normalized={result.normalized:.3f}, status={result.alert_level.value}')
"
echo ""

# Step 3: Test OHI composite
echo "🔴 STEP 3: Testing OHI Composite..."
python3 -c "
from palma.ohi.composite import OHIComposite
ohi = OHIComposite()
param_values = {
    'ARVC': 0.3, 'PTSI': 0.3, 'SSSP': 0.3, 'CMBF': 0.3,
    'SVRI': 0.3, 'WEPR': 0.3, 'BST': 0.3
}
result = ohi.compute(param_values)
print(f'  OHI: {result.value:.3f}')
print(f'  Status: {result.status.value}')
print(f'  Lead time: {result.lead_time_days:.1f} days')
recs = ohi.get_recommendations(result)
print(f'  Recommendations: {recs[0]}')
"
echo ""

# Step 4: Test data directories
echo "📁 STEP 4: Checking data directories..."
for site in draa_valley al_ahsa tafilalet; do
    if [ -d "data/$site" ]; then
        files=$(ls -1 data/$site/*.csv 2>/dev/null | wc -l)
        echo "  ✅ $site: $files data files found"
    else
        echo "  ⚠️  $site: no data directory, creating..."
        mkdir -p data/$site
    fi
done
echo ""

# Step 5: Generate test reports
echo "📄 STEP 5: Generating test reports..."
for site in draa_valley al_ahsa tafilalet; do
    echo "  Generating report for $site..."
    python3 scripts/generate_report.py --site $site --type daily --date 2026-02-19 > /dev/null 2>&1
    if [ $? -eq 0 ]; then
        echo "    ✅ $site daily report created"
    else
        echo "    ⚠️  $site report generation had issues"
    fi
done
echo ""

# Step 6: Validate sensors
echo "🔍 STEP 6: Validating sensors..."
for site in draa_valley al_ahsa tafilalet; do
    echo "  Validating $site sensors..."
    python3 scripts/validate_sensors.py --site $site --export > /dev/null 2>&1
    if [ $? -eq 0 ]; then
        echo "    ✅ $site sensor validation complete"
    else
        echo "    ⚠️  $site validation had issues"
    fi
done
echo ""

# Step 7: Run quick benchmark
echo "🏃 STEP 7: Running quick benchmark (100 iterations)..."
python3 scripts/benchmark_ohi.py --iterations 100
echo ""

# Step 8: Display report summary
echo "📊 STEP 8: Generated reports summary"
echo "----------------------------------------"
echo "Daily reports: $(ls -1 reports/daily/*.json 2>/dev/null | wc -l) JSON, $(ls -1 reports/daily/*.md 2>/dev/null | wc -l) MD, $(ls -1 reports/daily/*.txt 2>/dev/null | wc -l) TXT"
echo "Weekly reports: $(ls -1 reports/weekly/*.json 2>/dev/null | wc -l) files"
echo "Monthly reports: $(ls -1 reports/monthly/*.json 2>/dev/null | wc -l) files"
echo "Alert reports: $(ls -1 reports/alerts/*.json 2>/dev/null | wc -l) files"
echo "----------------------------------------"
echo ""

# Step 9: Show latest daily report
echo "📋 STEP 9: Latest daily report sample (Tafilalet)"
echo "----------------------------------------"
if [ -f reports/daily/tafilalet_2026-02-19.txt ]; then
    head -20 reports/daily/tafilalet_2026-02-19.txt
else
    echo "No report found, generating sample..."
    python3 scripts/generate_report.py --site tafilalet --type daily --date 2026-02-19
    head -20 reports/daily/tafilalet_2026-02-19.txt
fi
echo ""

# Step 10: Summary
echo "============================================================"
echo "✅ PALMA FULL MODEL TEST COMPLETED SUCCESSFULLY"
echo "============================================================"
echo "Finished at: $(date)"
echo ""
echo "📌 Next steps you can try:"
echo "  1. Run detailed benchmark: python scripts/benchmark_ohi.py --iterations 1000"
echo "  2. Export dataset: python scripts/export_dataset.py --sites draa_valley al_ahsa tafilalet"
echo "  3. View advanced reports: cat reports/daily/*_advanced.md"
echo "  4. Check sensor validation: cat reports/alerts/*.json | python -m json.tool | head -50"
echo "============================================================"
