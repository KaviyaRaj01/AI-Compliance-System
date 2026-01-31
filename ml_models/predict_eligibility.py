import pandas as pd
from pytorch_tabular import TabularModel

model = TabularModel.load_model("ml_models/tabtransformer_model")

sample = pd.DataFrame([{
    "age": 19,
    "gender": "Female",
    "annual_income": 12000,
    "family_size": 4,
    "education_level": "Undergraduate",
    "institution_type": "Government",
    "category": "OBC",
    "region_type": "Rural",
    "land_owned": 0,
    "previous_benefits": 1,
    "benefit_amount_last_year": 15000
}])

result = model.predict(sample)
print(result.columns)
print(result)

eligibility = result["eligible_prediction"].iloc[0]
probability = result["eligible_1_probability"].iloc[0]

print("Eligible:", "Yes" if eligibility == 1 else "No")
print("Probability:", round(probability, 2))
