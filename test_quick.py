#!/usr/bin/env python3
"""
Quick test of PALMA core parameters
"""

import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))

from palma.parameters import ARVC, PTSI, SSSP
from palma.ohi.composite import OHIComposite

def main():
    print("\n" + "="*60)
    print("PALMA QUICK TEST")
    print("="*60)
    
    # Test ARVC
    print("\n🔵 Testing ARVC (Aquifer Recharge)...")
    arvc = ARVC()
    result = arvc.compute(None)
    print(f"  Value: {result.value:.4f}")
    print(f"  Normalized: {result.normalized:.4f}")
    print(f"  Alert: {result.alert_level.value}")
    
    # Test PTSI
    print("\n🟢 Testing PTSI (Thermal Shielding)...")
    ptsi = PTSI()
    result = ptsi.compute()
    print(f"  Value: {result.value:.2f}")
    print(f"  Normalized: {result.normalized:.4f}")
    print(f"  Alert: {result.alert_level.value}")
    
    # Test SSSP
    print("\n🟠 Testing SSSP (Salinity Stress)...")
    sssp = SSSP()
    result = sssp.compute()
    print(f"  Value: {result.value:.4f}")
    print(f"  Normalized: {result.normalized:.4f}")
    print(f"  Alert: {result.alert_level.value}")
    
    # Test OHI
    print("\n🔴 Testing OHI (Oasis Health Index)...")
    ohi = OHIComposite()
    param_values = {
        'ARVC': 0.3,
        'PTSI': 0.3,
        'SSSP': 0.3,
        'CMBF': 0.3,
        'SVRI': 0.3,
        'WEPR': 0.3,
        'BST': 0.3
    }
    result = ohi.compute(param_values)
    print(f"  OHI: {result.value:.4f}")
    print(f"  Status: {result.status.value}")
    print(f"  Lead time: {result.lead_time_days:.1f} days")
    
    print("\n" + "="*60)
    print("✅ TEST COMPLETED SUCCESSFULLY")
    print("="*60)

if __name__ == "__main__":
    main()
