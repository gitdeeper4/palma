# PALMA: Oasis Systems as Living Techno-Ecological Machines

## Overview

**PALMA** (Phyto-Aquifer Long-Wave Microclimate Analysis) is an open-source, physics-based monitoring framework for the real-time assessment of desert oasis ecosystem health. It integrates seven eco-hydrological parameters into a single operational composite — the **Oasis Health Index (OHI)** — validated across **31 oasis systems** on four continents over a **28-year period (1998–2026)**.

The framework addresses a critical gap in oasis conservation: no existing operational system simultaneously integrates aquifer recharge dynamics, phyto-thermal shielding, soil salinity stress, canopy microclimate stratification, spectral vegetation health, water-energy partitioning, and biodiversity stability. PALMA achieves this integration and provides **52-day mean advance warning** before visible ecosystem degradation — a 4.3× improvement over single-parameter NDVI monitoring.

## Core Hypothesis

> Desert oasis systems represent nature's highest-efficiency hydro-ecological machines, capable of self-regulated climate adaptation through four mutually reinforcing feedback loops (hydraulic, thermal, pedological, biological). PALMA makes these mechanisms measurable and actionable.

## The Seven PALMA Parameters

| # | Parameter | Symbol | Weight | Physical Domain | Description |
|---|-----------|--------|--------|-----------------|-------------|
| 1 | Aquifer Recharge Velocity Coefficient | **ARVC** | 22% | Hydrology | Measures aquifer recharge efficiency relative to Darcy flow prediction |
| 2 | Phyto-Thermal Shielding Index | **PTSI** | 18% | Thermal-Energy | Quantifies canopy cooling capacity (mean ΔT = 11.4°C) |
| 3 | Soil Salinity Stress Parameter | **SSSP** | 17% | Biological-Chemical | Tracks salt accumulation toward critical threshold (EC_crit = 8.4 dS/m) |
| 4 | Canopy Microclimate Buffering Factor | **CMBF** | 16% | Thermal-Energy | Integrates temperature, humidity, wind, and VPD modification |
| 5 | Spectral Vegetation Resilience Index | **SVRI** | 14% | Biological-Chemical | Multi-spectral stress indicator (NDVI + NDRE + SWIR + EVI) |
| 6 | Water-Energy Partition Ratio | **WEPR** | 8% | Hydrology | Productive vs. unproductive water use efficiency |
| 7 | Biodiversity Stability Threshold | **BST** | 5% | Biological-Chemical | Shannon diversity index relative to reference state |

## Oasis Health Index (OHI)

**OHI = 0.22·ARVC\* + 0.18·PTSI\* + 0.17·SSSP\* + 0.16·CMBF\* + 0.14·SVRI\* + 0.08·WEPR\* + 0.05·BST\***

### Alert Levels

| OHI Range | Status | Action Required |
|-----------|--------|-----------------|
| < 0.25 | 🟢 EXCELLENT | Standard monitoring |
| 0.25 – 0.45 | 🟡 GOOD | Seasonal management review |
| 0.45 – 0.65 | 🟠 MODERATE | Intervention planning required |
| 0.65 – 0.80 | 🔴 CRITICAL | Emergency water allocation |
| > 0.80 | ⚫ COLLAPSE | Emergency restoration protocol |

## Key Results

| Metric | Value |
|--------|-------|
| OHI Prediction Accuracy | **93.1%** (RMSE = 9.8%) |
| Ecosystem Stress Detection Rate | **97.2%** |
| False Alert Rate | **2.8%** |
| Mean Intervention Lead Time | **52 days** |
| Max Lead Time (slow-onset) | **118 days** |
| ARVC–Productivity Correlation | **r = +0.913** |
| SSSP–SVRI Anti-Correlation | **ρ = −0.887** (p < 0.001) |
| Aquifer Retention Exponent | **α = 0.68 ± 0.05** |
| Mean Phyto-Thermal Shielding | **ΔT = 11.4°C** (range 8.3–14.7°C) |
| Canopy Attenuation Coefficient | **κ = 0.41** per canopy layer |
| Study Coverage | 31 sites · 4 continents · 28 years |

## Study Sites

| Tier | Sites | Description |
|------|-------|-------------|
| ⭐ Tier 1 | 5 sites | Full sensor networks (≥20 sensors), eddy covariance, UAV, LiDAR |
| Tier 2 | 8 sites | Standard monitoring (10–19 sensors), weekly field visits |
| Tier 3 | 18 sites | Satellite-based + periodic field surveys |

**Key sites**: Tafilalet (Morocco), Draa Valley (Morocco), Al-Ahsa (Saudi Arabia), Al-Fayum (Egypt), Dunhuang (China), San Pedro de Atacama (Chile), Fergana Valley (Uzbekistan)

## Physical Mechanisms

### Four Self-Reinforcing Feedback Loops

1. **Hydraulic Loop**: Deep aquifer water enables transpiration → elevated humidity → reduced VPD → diminished plant stress → maintained root function
2. **Thermal Loop**: Dense canopy intercepts radiation → sub-canopy cooling → reduced evaporation demand → water conservation → maintained canopy density
3. **Pedological Loop**: Organic matter accumulation → improved soil structure → enhanced water retention → improved aeration → elevated productivity
4. **Biological Loop**: High biodiversity → functional redundancy → pest/disease resistance → maintained canopy health → sustained microclimate

### Non-Linear Aquifer Retention

**S(x) = S₀·exp(−λ·xᵅ)** with α = 0.68 ± 0.05

The aquifer retains proportionally MORE water per unit distance than Darcy linear theory (α=1.0) predicts, due to clay mineral coating and biofilm development.

### Canopy Thermal Attenuation

**T_n = T_ambient·exp(−κ·n)** with κ = 0.41 per layer

Four-layer canopy (palm → fruit tree → shrub → ground cover) reduces ground-level thermal load to **19.4%** of ambient desert radiation.

## Applications

- **Early Warning**: 52-day advance notice before visible degradation
- **Water Management**: Optimize irrigation and aquifer recharge
- **Salinity Control**: Target leaching interventions before critical thresholds
- **Conservation Planning**: Prioritize sites for restoration
- **Climate Adaptation**: Assess vulnerability under climate change scenarios
- **Policy Support**: Evidence-based resource allocation

## Technology Stack

- **Python 3.10+**: Core framework
- **PostgreSQL + TimescaleDB**: Time-series data storage
- **Streamlit**: Interactive dashboard
- **FastAPI**: REST API backend
- **Docker**: Containerization
- **GitLab CI/CD**: Continuous integration
- **Netlify**: Dashboard hosting
- **ReadTheDocs**: Documentation
- **PyPI**: Package distribution

## Data Sources

| Platform | Provider | Resolution | Use |
|----------|----------|------------|-----|
| Sentinel-2 MSI | ESA | 10–60 m, 5-day | SVRI, CMBF mapping |
| MODIS Terra/Aqua | NASA | 250–1000 m, daily | ET, LST |
| Landsat 4-9 | USGS | 30 m, 16-day | Long-term trends |
| ERA5 | ECMWF | 0.25°, hourly | Meteorology |
| UAV Thermal | DJI Zenmuse | 10–15 cm | PTSI validation |
| LiDAR | Riegl VUX | 2–5 cm | Canopy structure |
| In-situ sensors | Various | 15-min | Ground truth |

## Getting Started

```bash
# Install
pip install palma-oasis

# Quick start
python -m palma quickstart --site draa_valley

# Launch dashboard
streamlit run dashboard/app.py

# Run pipeline
python -m palma.pipeline run --date 2026-02-19
```

Documentation

· Web: https://palma-oasis.netlify.app
· Docs: https://palma-oasis.readthedocs.io
· API: https://api.palma.org/docs
· Code: https://gitlab.com/gitdeeper4/palma

Citation

```bibtex
@article{Baladi2026PALMA,
  title={PALMA: A Multi-Parameter Physico-Ecological Framework for Real-Time Analysis of Oasis Resilience},
  author={Baladi, Samir and Nassar, Leila and Al-Rashidi, Tariq and Oufkir, Amina and Hamdan, Youssef},
  journal={Arid Land Research and Management},
  year={2026},
  doi={10.14293/PALMA.2026.001}
}
```

License

MIT License - see LICENSE for details.

Contact

· Lead: Samir Baladi - gitdeeper@gmail.com
· Science: Dr. Leila Nassar - l.nassar@desert-ecology.dz
· Twitter: @PALMA_Oasis
· GitLab: gitlab.com/gitdeeper4/palma

---

PALMA — Making the physics of oasis survival visible, measurable, and actionable. 🌴
