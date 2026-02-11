from flask import Flask, request, jsonify
import pandas as pd
import torch
import torch.nn as nn
import joblib
from pytorch_tabular import TabularModel
from rule_engine import check_rules

from flask_cors import CORS


app = Flask(__name__)
CORS(app)

# =========================
# 1. Load Eligibility Model
# =========================
eligibility_model = TabularModel.load_model(
    "ml_models/tabtransformer_model"
)


# =========================
# 2. Load Autoencoder
# =========================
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
        return self.decoder(self.encoder(x))

scaler = joblib.load("ml_models/autoencoder_scaler.pkl")

# dummy to get input dim
dummy_df = pd.read_csv("dataset/beneficiaries.csv").drop(columns=["eligible"])
dummy_df = pd.get_dummies(dummy_df)
input_dim = dummy_df.shape[1]

autoencoder = AutoEncoder(input_dim)
autoencoder.load_state_dict(torch.load("ml_models/autoencoder.pth"))
autoencoder.eval()

# =========================
# 3. Prediction API
# =========================
@app.route("/predict", methods=["POST"])
def predict():
    data = request.json
    df = pd.DataFrame([data])

    # ---------- Eligibility ----------
    eligibility_result = eligibility_model.predict(df)

    eligible = int(eligibility_result["eligible_prediction"].iloc[0])
    probability = float(
        eligibility_result[
            "eligible_1_probability" if eligible == 1 else "eligible_0_probability"
        ].iloc[0]
    )

    # ---------- Fraud Detection ----------
    fraud_df = df.drop(columns=["eligible"], errors="ignore")
    fraud_df = pd.get_dummies(fraud_df)

    # align columns
    fraud_df = fraud_df.reindex(columns=dummy_df.columns, fill_value=0)

    scaled = scaler.transform(fraud_df)
    tensor = torch.tensor(scaled, dtype=torch.float32)

    with torch.no_grad():
        recon = autoencoder(tensor)
        error = torch.mean((tensor - recon) ** 2).item()

    # normalize risk score
    risk_score = min(error * 10, 1.0)

    if risk_score > 0.7:
        risk_level = "High"
    elif risk_score > 0.4:
        risk_level = "Medium"
    else:
        risk_level = "Low"

    rule_passed, rule_reasons = check_rules(data)
    if not rule_passed:
        final_decision = "REJECTED (Rule Violation)"
    elif eligible == 1 and risk_level == "Low":
        final_decision = "APPROVED"
    elif eligible == 1 and risk_level != "Low":
        final_decision = "MANUAL REVIEW"
    else:
        final_decision = "REJECTED"


    return jsonify({
    "eligible": "Yes" if eligible == 1 else "No",
    "eligibility_probability": round(probability, 2),
    "risk_score": round(risk_score, 2),
    "risk_level": risk_level,
    "rule_check": "Passed" if rule_passed else "Failed",
    "rule_reasons": rule_reasons,
    "final_decision": final_decision
})


# =========================
# 4. Run Server
# =========================
if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)

