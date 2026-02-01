import requests

url = "http://127.0.0.1:5000/predict"

data = {
    "age": 21,
    "gender": "Female",
    "annual_income": 85000,
    "family_size": 4,
    "education_level": "Undergraduate",
    "institution_type": "Government",
    "category": "OBC",
    "region_type": "Rural",
    "land_owned": 0.5,
    "previous_benefits": 1,
    "benefit_amount_last_year": 20000
}

response = requests.post(url, json=data)
print(response.json())
