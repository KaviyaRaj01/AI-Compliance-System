def check_rules(data):
    reasons = []

    # Rule 1: Income limit
    if data["annual_income"] > 200000:
        reasons.append("Income exceeds scholarship limit")

    # Rule 2: Age limit
    if data["age"] < 17 or data["age"] > 30:
        reasons.append("Age not within eligible range")

    # Rule 3: Only Government / Aided institutions
    if data["institution_type"] not in ["Government", "Aided"]:
        reasons.append("Institution type not eligible")

    # Rule 4: Land owned should be small (example rule)
    if data["land_owned"] > 2:
        reasons.append("Land ownership exceeds limit")

    # Rule 5: Too many previous benefits
    if data["previous_benefits"] > 3:
        reasons.append("Too many previous benefits taken")

    # Final decision
    if len(reasons) == 0:
        return True, ["All rules satisfied"]
    else:
        return False, reasons
