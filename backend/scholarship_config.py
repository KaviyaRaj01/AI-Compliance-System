"""
Centralized Scholarship Configuration
This file contains all rules, thresholds, and scholarship details
Ensures consistency between backend logic and frontend display
"""

SCHOLARSHIP_CONFIG = {
    # =============== Scholarship Metadata ===============
    "name": "National Merit Scholarship for Underprivileged Students",
    "short_description": "A government scholarship program designed to support economically disadvantaged students pursuing higher education.",
    "long_description": "This comprehensive scholarship program aims to provide financial assistance to meritorious but economically disadvantaged students. The scholarship supports education at government and aided institutions across India.",
    
    "vision_statement": "To ensure no talented student is left behind due to financial constraints",
    "target_students": "Meritorious students from economically disadvantaged backgrounds",
    
    # =============== Benefit Details ===============
    "annual_benefit_amount": 50000,
    "benefit_currency": "INR",
    "payment_method": "Direct Bank Transfer",
    "fund_coverage": [
        "Tuition fees",
        "Hostel charges",
        "Books and study materials",
        "Educational technology access"
    ],
    
    # =============== Eligibility Thresholds ===============
    "rules": {
        "income_limit": {
            "threshold": 200000,
            "description": "Annual family income",
            "detail": "Family annual income must not exceed ₹2,00,000",
            "unit": "INR"
        },
        "age_range": {
            "min": 17,
            "max": 30,
            "description": "Age requirement",
            "detail": "Applicant must be between 17 and 30 years of age"
        },
        "institution_types": {
            "eligible": ["Government", "Aided"],
            "description": "Institution type",
            "detail": "Must be studying in Government or Aided institutions"
        },
        "land_ownership": {
            "threshold": 2,
            "description": "Land ownership limit",
            "detail": "Total land owned should not exceed 2 acres",
            "unit": "acres"
        },
        "previous_benefits": {
            "threshold": 3,
            "description": "Maximum previous scholarship benefits",
            "detail": "Applicant should not have received more than 3 scholarships previously",
            "unit": "count"
        },
        "eligible_categories": [
            "General",
            "OBC",
            "SC",
            "ST"
        ],
        "eligible_regions": [
            "Rural",
            "Urban",
            "Semi-Urban"
        ]
    },
    
    # =============== Positive Contributing Factors ===============
    "positive_factors_config": {
        "very_low_income": {
            "threshold": 100000,
            "text": "Very low annual income (below ₹1 lakh) - Strong positive indicator"
        },
        "large_family": {
            "threshold": 5,
            "text": "Large family size (5+ members) - Indicates financial burden"
        },
        "reserved_category": {
            "categories": ["SC", "ST", "OBC"],
            "text": "Belongs to reserved category - Government priority"
        },
        "low_previous_benefits": {
            "threshold": 1,
            "text": "First-time or minimal previous scholarship (≤1) - Fresh opportunity deserving"
        }
    },
    
    # =============== Negative Contributing Factors ===============
    "negative_factors_config": {
        "high_income": {
            "threshold": 180000,
            "text": "Income is close to maximum limit - Limited financial need"
        },
        "large_land_ownership": {
            "threshold": 1.5,
            "text": "Significant land ownership - Indicates asset wealth"
        },
        "multiple_previous_benefits": {
            "threshold": 2,
            "text": "Multiple previous scholarships (>2) - Reduced need for additional support"
        },
        "private_institution": {
            "text": "Institution is private - Against current eligibility criteria"
        }
    },
    
    # =============== Risk Assessment Template ===============
    "risk_explanations": {
        "low": {
            "message": "Profile matches historical normal applicants",
            "detail": "Application data aligns with typical patterns of legitimate scholarship recipients"
        },
        "medium": {
            "message": "Slight deviation from normal applicant patterns",
            "detail": "Some application details show minor inconsistencies that warrant attention"
        },
        "high": {
            "message": "Strong deviation from typical historical patterns",
            "detail": "Application contains significant anomalies requiring manual review and verification"
        }
    },
    
    # =============== Decision Templates ===============
    "decision_templates": {
        "APPROVED": {
            "message": "Congratulations! Your application has been approved.",
            "description": "You meet all eligibility criteria and have been selected for the scholarship."
        },
        "MANUAL REVIEW": {
            "message": "Your application is under review.",
            "description": "Your application requires manual verification by our team. You will receive an update within 5-7 business days."
        },
        "REJECTED (Rule Violation)": {
            "message": "Your application does not meet eligibility criteria.",
            "description": "Unfortunately, your application has been rejected as it does not satisfy the required eligibility rules."
        },
        "REJECTED": {
            "message": "Your application has been rejected.",
            "description": "Your application does not meet the scholarship requirements at this time."
        }
    }
}


def get_scholarship_details():
    """
    Returns scholarship configuration for frontend display
    """
    return {
        "name": SCHOLARSHIP_CONFIG["name"],
        "short_description": SCHOLARSHIP_CONFIG["short_description"],
        "long_description": SCHOLARSHIP_CONFIG["long_description"],
        "vision_statement": SCHOLARSHIP_CONFIG["vision_statement"],
        "target_students": SCHOLARSHIP_CONFIG["target_students"],
        
        "annual_benefit_amount": SCHOLARSHIP_CONFIG["annual_benefit_amount"],
        "benefit_currency": SCHOLARSHIP_CONFIG["benefit_currency"],
        "payment_method": SCHOLARSHIP_CONFIG["payment_method"],
        "fund_coverage": SCHOLARSHIP_CONFIG["fund_coverage"],
        
        "eligibility_criteria": {
            "income_limit": {
                "value": SCHOLARSHIP_CONFIG["rules"]["income_limit"]["threshold"],
                "description": SCHOLARSHIP_CONFIG["rules"]["income_limit"]["detail"],
                "unit": SCHOLARSHIP_CONFIG["rules"]["income_limit"]["unit"]
            },
            "age_range": {
                "min": SCHOLARSHIP_CONFIG["rules"]["age_range"]["min"],
                "max": SCHOLARSHIP_CONFIG["rules"]["age_range"]["max"],
                "description": SCHOLARSHIP_CONFIG["rules"]["age_range"]["detail"]
            },
            "institution_types": SCHOLARSHIP_CONFIG["rules"]["institution_types"]["eligible"],
            "land_ownership_limit": {
                "value": SCHOLARSHIP_CONFIG["rules"]["land_ownership"]["threshold"],
                "description": SCHOLARSHIP_CONFIG["rules"]["land_ownership"]["detail"],
                "unit": SCHOLARSHIP_CONFIG["rules"]["land_ownership"]["unit"]
            },
            "max_previous_benefits": {
                "value": SCHOLARSHIP_CONFIG["rules"]["previous_benefits"]["threshold"],
                "description": SCHOLARSHIP_CONFIG["rules"]["previous_benefits"]["detail"]
            },
            "eligible_categories": SCHOLARSHIP_CONFIG["rules"]["eligible_categories"],
            "eligible_regions": SCHOLARSHIP_CONFIG["rules"]["eligible_regions"]
        }
    }


if __name__ == "__main__":
    import json
    print(json.dumps(get_scholarship_details(), indent=2))
