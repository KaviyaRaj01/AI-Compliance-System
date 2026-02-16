"""
Enhanced Rule Engine with Explainable AI
Returns detailed reasons for each decision and contributing factors
"""

from scholarship_config import SCHOLARSHIP_CONFIG


def check_rules_with_explanation(data):
    """
    Checks all eligibility rules and returns structured explanations
    
    Returns:
        {
            "rule_passed": bool,
            "failed_reasons": [],
            "passed_reasons": [],
            "positive_factors": [],
            "negative_factors": []
        }
    """
    failed_reasons = []
    passed_reasons = []
    positive_factors = []
    negative_factors = []
    
    config = SCHOLARSHIP_CONFIG["rules"]
    
    # ===================== RULE 1: Income Limit =====================
    income = data.get("annual_income", 0)
    income_limit = config["income_limit"]["threshold"]
    
    if income > income_limit:
        failed_reasons.append(f"Annual income (₹{income:,}) exceeds the limit (₹{income_limit:,})")
        negative_factors.append(f"Income is ₹{income:,}, exceeding the maximum limit of ₹{income_limit:,}")
    else:
        passed_reasons.append(f"Annual income (₹{income:,}) is within the limit (₹{income_limit:,})")
        
        # Positive factor: Very low income
        if income <= 100000:
            positive_factors.append("Very low annual income (below ₹1 lakh) - Strong positive indicator")
        
        # Negative factor: Income close to limit
        if income > 180000:
            negative_factors.append("Income is close to maximum limit - Limited financial need")
        elif income > 150000:
            negative_factors.append("Income is moderate - Reducing financial need priority")
    
    # ===================== RULE 2: Age Range =====================
    age = data.get("age", 0)
    age_min = config["age_range"]["min"]
    age_max = config["age_range"]["max"]
    
    if age < age_min or age > age_max:
        failed_reasons.append(f"Age ({age} years) is outside the eligible range ({age_min}-{age_max} years)")
    else:
        passed_reasons.append(f"Age ({age} years) is within the eligible range ({age_min}-{age_max} years)")
    
    # ===================== RULE 3: Institution Type =====================
    institution = data.get("institution_type", "")
    eligible_institutions = config["institution_types"]["eligible"]
    
    if institution not in eligible_institutions:
        failed_reasons.append(f"Institution type '{institution}' is not eligible. Only Government or Aided institutions qualify.")
        negative_factors.append(f"Institution is {institution} - Not in eligible institution types")
    else:
        passed_reasons.append(f"Institution type '{institution}' is eligible")
    
    # ===================== RULE 4: Land Ownership =====================
    land = data.get("land_owned", 0)
    land_limit = config["land_ownership"]["threshold"]
    
    if land > land_limit:
        failed_reasons.append(f"Land owned ({land} acres) exceeds the limit ({land_limit} acres)")
        negative_factors.append(f"Significant land ownership ({land} acres) - Indicates asset wealth")
    else:
        passed_reasons.append(f"Land owned ({land} acres) is within the limit ({land_limit} acres)")
        
        # Positive factor: Minimal land ownership
        if land < 0.5:
            positive_factors.append("Minimal or no land ownership - Asset disadvantage")
    
    # ===================== RULE 5: Previous Benefits =====================
    prev_benefits = data.get("previous_benefits", 0)
    benefits_limit = config["previous_benefits"]["threshold"]
    
    if prev_benefits > benefits_limit:
        failed_reasons.append(f"Previous scholarships ({prev_benefits}) exceed the allowed limit ({benefits_limit})")
        negative_factors.append(f"Multiple previous scholarships ({prev_benefits}) - Reduced need for additional support")
    else:
        passed_reasons.append(f"Previous scholarships ({prev_benefits}) are within the allowed limit ({benefits_limit})")
        
        # Positive factor: First time or minimal previous benefits
        if prev_benefits <= 1:
            positive_factors.append("First-time or minimal previous scholarship (≤1) - Fresh opportunity deserving")
    
    # ===================== RULE 6: Family Size (Positive Factor) =====================
    family_size = data.get("family_size", 0)
    if family_size >= 5:
        positive_factors.append(f"Large family size ({family_size} members) - Indicates financial burden")
    
    # ===================== RULE 7: Category (Positive Factor) =====================
    category = data.get("category", "")
    eligible_categories = config["eligible_categories"]
    
    if category in ["SC", "ST", "OBC"]:
        positive_factors.append(f"Belongs to {category} (reserved category) - Government priority")
    
    # Final decision on rules
    rule_passed = len(failed_reasons) == 0
    
    return {
        "rule_passed": rule_passed,
        "failed_reasons": failed_reasons,
        "passed_reasons": passed_reasons,
        "positive_factors": positive_factors,
        "negative_factors": negative_factors
    }


def get_risk_explanation(risk_level):
    """
    Returns human-readable explanation for risk level
    """
    risk_config = SCHOLARSHIP_CONFIG["risk_explanations"]
    
    if risk_level in risk_config:
        return risk_config[risk_level]
    
    return {
        "message": "Risk assessment completed",
        "detail": "Please review the risk score for details"
    }


def get_decision_message(final_decision):
    """
    Returns human-readable message for final decision
    """
    decision_config = SCHOLARSHIP_CONFIG["decision_templates"]
    
    if final_decision in decision_config:
        return decision_config[final_decision]
    
    return {
        "message": "Decision pending",
        "description": "Your application is being processed"
    }


# Keep backward compatibility
def check_rules(data):
    """
    Legacy function for backward compatibility
    Returns: (bool, list of reasons)
    """
    result = check_rules_with_explanation(data)
    return result["rule_passed"], result["failed_reasons"]