#!/bin/bash
echo "========================================="
echo "🚀 PALMA FINAL EXECUTION"
echo "========================================="

# Step 1: Generate daily reports
echo -e "\n📊 Generating daily reports..."
python scripts/generate_report.py --site draa_valley --type daily --date 2026-02-19
python scripts/generate_report.py --site al_ahsa --type daily --date 2026-02-19
python scripts/generate_report.py --site tafilalet --type daily --date 2026-02-19

# Step 2: Generate weekly reports
echo -e "\n📊 Generating weekly reports..."
python scripts/generate_report.py --site draa_valley --type weekly --date 2026-02-10
python scripts/generate_report.py --site al_ahsa --type weekly --date 2026-02-10
python scripts/generate_report.py --site tafilalet --type weekly --date 2026-02-10

# Step 3: Generate monthly reports
echo -e "\n📊 Generating monthly reports..."
python scripts/generate_report.py --site draa_valley --type monthly --date 2026-02
python scripts/generate_report.py --site al_ahsa --type monthly --date 2026-02
python scripts/generate_report.py --site tafilalet --type monthly --date 2026-02

# Step 4: Validate sensors
echo -e "\n🔍 Validating sensors..."
python scripts/validate_sensors.py --site draa_valley --export
python scripts/validate_sensors.py --site al_ahsa --export
python scripts/validate_sensors.py --site tafilalet --export

# Step 5: Run benchmark
echo -e "\n🏃 Running benchmark..."
python scripts/benchmark_ohi.py --iterations 100

# Step 6: Display summary
echo -e "\n📋 Final Summary:"
echo "========================================="
ls -la reports/daily/ | tail -6
ls -la reports/weekly/ | tail -6
ls -la reports/monthly/ | tail -6
ls -la reports/alerts/ | tail -6

echo -e "\n✅ PALMA execution completed successfully!"
echo "========================================="
