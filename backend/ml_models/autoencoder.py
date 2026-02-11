import pandas as pd
import numpy as np
import torch
import torch.nn as nn
from sklearn.preprocessing import StandardScaler
import joblib

# ==============================
# 1. Load Dataset
# ==============================
df = pd.read_csv("dataset/beneficiaries.csv")

# Drop target column (VERY IMPORTANT)
df = df.drop(columns=["eligible"])

# ==============================
# 2. Define Columns
# ==============================
continuous_cols = [
    "age",
    "annual_income",
    "family_size",
    "land_owned",
    "previous_benefits",
    "benefit_amount_last_year"
]

categorical_cols = [
    "gender",
    "education_level",
    "institution_type",
    "category",
    "region_type"
]

# Ensure correct dtypes
df[continuous_cols] = df[continuous_cols].astype(float)
df[categorical_cols] = df[categorical_cols].astype(str)

# ==============================
# 3. Encoding + Scaling
# ==============================
df_encoded = pd.get_dummies(df, columns=categorical_cols)

scaler = StandardScaler()
X_scaled = scaler.fit_transform(df_encoded)

# Save scaler
joblib.dump(scaler, "ml_models/autoencoder_scaler.pkl")

X_tensor = torch.tensor(X_scaled, dtype=torch.float32)

# ==============================
# 4. Autoencoder Model
# ==============================
class AutoEncoder(nn.Module):
    def __init__(self, input_dim):
        super().__init__()
        self.encoder = nn.Sequential(
            nn.Linear(input_dim, 64),
            nn.ReLU(),
            nn.Linear(64, 32),
            nn.ReLU()
        )
        self.decoder = nn.Sequential(
            nn.Linear(32, 64),
            nn.ReLU(),
            nn.Linear(64, input_dim)
        )

    def forward(self, x):
        encoded = self.encoder(x)
        decoded = self.decoder(encoded)
        return decoded

model = AutoEncoder(X_tensor.shape[1])

criterion = nn.MSELoss()
optimizer = torch.optim.Adam(model.parameters(), lr=0.001)

# ==============================
# 5. Training
# ==============================
EPOCHS = 50

for epoch in range(EPOCHS):
    optimizer.zero_grad()
    output = model(X_tensor)
    loss = criterion(output, X_tensor)
    loss.backward()
    optimizer.step()

    if epoch % 10 == 0:
        print(f"Epoch {epoch} | Loss: {loss.item():.4f}")

# Save model
torch.save(model.state_dict(), "ml_models/autoencoder.pth")

# ==============================
# 6. Fraud / Risk Detection
# ==============================
model.eval()
with torch.no_grad():
    reconstructed = model(X_tensor)
    reconstruction_error = torch.mean(
        (X_tensor - reconstructed) ** 2, dim=1
    ).numpy()

df_result = df.copy()
df_result["reconstruction_error"] = reconstruction_error

# Normalize to 0–1 risk score
df_result["risk_score"] = (
    df_result["reconstruction_error"] - df_result["reconstruction_error"].min()
) / (
    df_result["reconstruction_error"].max()
    - df_result["reconstruction_error"].min()
)

def risk_label(score):
    if score > 0.7:
        return "High"
    elif score > 0.4:
        return "Medium"
    else:
        return "Low"

df_result["risk_level"] = df_result["risk_score"].apply(risk_label)

# ==============================
# 7. Save Output
# ==============================
df_result.to_csv("dataset/fraud_detection_output.csv", index=False)

print("\nFraud detection completed successfully ✅")
print(df_result[["risk_score", "risk_level"]].head())
