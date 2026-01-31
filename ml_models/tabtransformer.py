import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.metrics import accuracy_score, classification_report
from pytorch_tabular import TabularModel
from pytorch_tabular.models import TabTransformerConfig
from pytorch_tabular.config import DataConfig, TrainerConfig, OptimizerConfig

# -----------------------------
# Load Dataset
# -----------------------------
df = pd.read_csv("dataset/beneficiaries.csv")

target = ["eligible"]

categorical_cols = [
    "gender",
    "education_level",
    "institution_type",
    "category",
    "region_type",
    "land_owned"
]

numerical_cols = [
    "age",
    "annual_income",
    "family_size",
    "previous_benefits",
    "benefit_amount_last_year"
]

# -----------------------------
# Train-Test Split
# -----------------------------
train, test = train_test_split(
    df,
    test_size=0.2,
    random_state=42,
    stratify=df[target]
)

# -----------------------------
# Data Configuration
# -----------------------------
data_config = DataConfig(
    target=target,
    continuous_cols=numerical_cols,
    categorical_cols=categorical_cols
)

# -----------------------------
# Model Configuration
# -----------------------------
model_config = TabTransformerConfig(
    task="classification",
    learning_rate=1e-3,
    metrics=["accuracy"]
)

# -----------------------------
# Trainer Configuration
# -----------------------------
trainer_config = TrainerConfig(
    max_epochs=20,
    batch_size=256,
    accelerator="cpu"
)

optimizer_config = OptimizerConfig()

# -----------------------------
# Build Model
# -----------------------------
model = TabularModel(
    data_config=data_config,
    model_config=model_config,
    trainer_config=trainer_config,
    optimizer_config=optimizer_config
)

# -----------------------------
# Train
# -----------------------------
model.fit(train=train)

# -----------------------------
# Evaluate
# -----------------------------
preds = model.predict(test)
y_true = test[target].values
y_pred = preds["eligible_prediction"].values

print("Accuracy:", accuracy_score(y_true, y_pred))
print(classification_report(y_true, y_pred))

# -----------------------------
# Save Model
# -----------------------------
model.save_model("ml_models/tabtransformer_model")
print("Model saved successfully!")
