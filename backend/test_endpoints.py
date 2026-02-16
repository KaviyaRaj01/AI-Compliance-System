#!/usr/bin/env python3
"""
Quick test to verify backend endpoints are working
"""

import requests
import json

BASE_URL = "http://10.107.220.181:5000"

print("Testing Backend Endpoints...")
print("=" * 50)

# Test 1: Scholarship Details
print("\n1. Testing GET /scholarship-details")
try:
    response = requests.get(f"{BASE_URL}/scholarship-details", timeout=5)
    if response.status_code == 200:
        print("✓ SUCCESS - Endpoint accessible")
        data = response.json()
        print(f"  - Response keys: {list(data.keys())[:3]}...")
    else:
        print(f"✗ FAILED - Status: {response.status_code}")
        print(f"  Response: {response.text}")
except Exception as e:
    print(f"✗ ERROR: {str(e)}")
    print("  Make sure backend is running: python app.py")

# Test 2: Predict Endpoint (Sample)
print("\n2. Testing POST /predict (Sample data)")
sample_data = {
    "age": 22,
    "annual_income": 100000,
    "family_size": 5,
    "institution_type": "Government",
    "category": "OBC",
    "land_owned": 0.5,
    "previous_benefits": 0,
    "education_level": "Undergraduate",
    "region_type": "Rural",
    "gender": "Female",
    "benefit_amount_last_year": 0
}

try:
    response = requests.post(f"{BASE_URL}/predict", json=sample_data, timeout=5)
    if response.status_code == 200:
        print("✓ SUCCESS - Endpoint accessible")
        data = response.json()
        print(f"  - Final Decision: {data.get('final_decision')}")
        print(f"  - Response has {len(data)} keys")
    else:
        print(f"✗ FAILED - Status: {response.status_code}")
        print(f"  Response: {response.text}")
except Exception as e:
    print(f"✗ ERROR: {str(e)}")

print("\n" + "=" * 50)
print("If both tests pass, reload Flutter app with: flutter run --no-build-cache")
