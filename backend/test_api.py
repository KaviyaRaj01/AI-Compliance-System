import requests

url = "http://127.0.0.1:5000/predict"

data = {
    "age": 20,
    "gender": "Male",
    "annual_income": 2000000,
    "family_size": 2,
    "education_level": "Undergraduate",
    "institution_type": "Government",
    "category": "OBC",
    "region_type": "Urban",
    "land_owned": 2,
    "previous_benefits": 1,
    "benefit_amount_last_year": 10000
}

response = requests.post(url, json=data)
print(response.json())
