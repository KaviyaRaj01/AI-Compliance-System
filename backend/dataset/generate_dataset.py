import pandas as pd
import random

NUM_RECORDS = 8000  # You can increase later

data = []

education_levels = ["School", "Undergraduate", "Postgraduate", "Dropped"]
institution_types = ["Government", "Private"]
categories = ["SC", "ST", "OBC", "GEN"]
regions = ["Rural", "Urban"]
genders = ["Male", "Female"]

for _ in range(NUM_RECORDS):
    age = random.randint(16, 30)
    gender = random.choice(genders)
    family_size = random.randint(2, 7)

    annual_income = random.randint(50000, 600000)

    education_level = random.choices(
        education_levels,
        weights=[30, 40, 20, 10]
    )[0]

    institution_type = random.choice(institution_types)
    category = random.choice(categories)
    region_type = random.choice(regions)

    land_owned = random.choices([0, 1], weights=[70, 30])[0]

    previous_benefits = random.choices(
        [0, 1, 2, 3, 4],
        weights=[40, 30, 15, 10, 5]
    )[0]

    benefit_amount_last_year = 0
    if previous_benefits > 0:
        benefit_amount_last_year = random.randint(5000, 50000)

    # -------- Eligibility Logic --------
    eligible = 1
    if (
        annual_income > 250000
        or age < 17
        or education_level == "Dropped"
        or previous_benefits > 2
    ):
        eligible = 0

    data.append([
        age, gender, annual_income, family_size, education_level,
        institution_type, category, region_type, land_owned,
        previous_benefits, benefit_amount_last_year, eligible
    ])

columns = [
    "age", "gender", "annual_income", "family_size", "education_level",
    "institution_type", "category", "region_type", "land_owned",
    "previous_benefits", "benefit_amount_last_year", "eligible"
]

df = pd.DataFrame(data, columns=columns)
df.to_csv("dataset/beneficiaries.csv", index=False)

print("Dataset generated successfully!")
