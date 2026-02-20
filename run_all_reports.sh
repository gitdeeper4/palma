#!/bin/bash
echo "========================================="
echo "🚀 تشغيل جميع تقارير PALMA"
echo "========================================="

# التقارير اليومية
echo -e "\n📊 إنشاء التقارير اليومية..."
python scripts/generate_report.py --site draa_valley --type daily --date 2026-02-19
python scripts/generate_report.py --site al_ahsa --type daily --date 2026-02-19
python scripts/generate_report.py --site tafilalet --type daily --date 2026-02-19

# التقارير الأسبوعية
echo -e "\n📊 إنشاء التقارير الأسبوعية..."
python scripts/generate_report.py --site draa_valley --type weekly --date 2026-02-10
python scripts/generate_report.py --site al_ahsa --type weekly --date 2026-02-10

# التقارير الشهرية
echo -e "\n📊 إنشاء التقارير الشهرية..."
python scripts/generate_report.py --site draa_valley --type monthly --date 2026-02
python scripts/generate_report.py --site al_ahsa --type monthly --date 2026-02

# فحص المستشعرات
echo -e "\n🔍 فحص المستشعرات..."
python scripts/validate_sensors.py --site draa_valley --export
python scripts/validate_sensors.py --site al_ahsa --export

echo -e "\n✅ تم إنشاء جميع التقارير بنجاح!"
echo "========================================="
