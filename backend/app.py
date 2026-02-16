from flask import Flask, request, jsonify
import pandas as pd
import torch
import torch.nn as nn
import joblib
from pytorch_tabular import TabularModel
from rule_engine import check_rules, check_rules_with_explanation, get_risk_explanation, get_decision_message
from scholarship_config import get_scholarship_details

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
# 3. Scholarship Details API
# =========================
@app.route("/scholarship-details", methods=["GET"])
def scholarship_details():
    """
    Returns centralized scholarship configuration for frontend
    Ensures consistency between backend rules and frontend display
    """
    return jsonify(get_scholarship_details())


# =========================
# 4. Prediction API
# =========================
@app.route("/predict", methods=["POST"])
def predict():
    """
    Enhanced prediction endpoint with Explainable AI
    Returns structured explanations for the decision
    """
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

    # ---------- Enhanced Rule Checking with Explanations ----------
    rule_result = check_rules_with_explanation(data)
    rule_passed = rule_result["rule_passed"]
    
    # Determine Final Decision
    if not rule_passed:
        final_decision = "REJECTED (Rule Violation)"
    elif eligible == 1 and risk_level == "Low":
        final_decision = "APPROVED"
    elif eligible == 1 and risk_level != "Low":
        final_decision = "MANUAL REVIEW"
    else:
        final_decision = "REJECTED"

    # Get human-readable messages
    risk_explanation = get_risk_explanation(risk_level)
    decision_message = get_decision_message(final_decision)

    # Build comprehensive response
    response = {
        # ===== Basic Decision =====
        "final_decision": final_decision,
        "decision_summary": decision_message,
        
        # ===== Eligibility Section =====
        "eligibility": {
            "eligible": "Yes" if eligible == 1 else "No",
            "eligibility_probability": round(probability, 2),
            "interpretation": "Meets eligibility criteria" if eligible == 1 else "Does not meet eligibility criteria"
        },
        
        # ===== Risk Assessment Section =====
        "risk_assessment": {
            "risk_score": round(risk_score, 2),
            "risk_level": risk_level,
            "risk_explanation": risk_explanation["message"],
            "risk_detail": risk_explanation["detail"]
        },
        
        # ===== Rule Compliance Section =====
        "rule_compliance": {
            "rule_check": "Passed" if rule_passed else "Failed",
            "passed_rules": rule_result["passed_reasons"],
            "failed_rules": rule_result["failed_reasons"]
        },
        
        # ===== Contributing Factors (Explainability) =====
        "contributing_factors": {
            "positive_factors": rule_result["positive_factors"],
            "negative_factors": rule_result["negative_factors"]
        }
    }

    return jsonify(response)


# =========================
# 5. Run Server
# =========================
if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)

