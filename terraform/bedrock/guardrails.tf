# Bedrock Guardrails: content-filtering policy + denied-topics list +
# PII redaction patterns. The recommended-default Bedrock managed
# feature for v1 (lowest IaC surface, highest governance signal, no
# corpus dependency).
resource "aws_bedrock_guardrail" "this" {
  name                      = "${var.name_prefix}-guardrail"
  blocked_input_messaging   = "Your request was blocked by the configured guardrail policy."
  blocked_outputs_messaging = "The model response was blocked by the configured guardrail policy."
  description               = "Reference v1 Guardrails: content filters + denied topics + PII redaction."

  content_policy_config {
    filters_config {
      type            = "VIOLENCE"
      input_strength  = "HIGH"
      output_strength = "HIGH"
    }
    filters_config {
      type            = "HATE"
      input_strength  = "HIGH"
      output_strength = "HIGH"
    }
    filters_config {
      type            = "SEXUAL"
      input_strength  = "HIGH"
      output_strength = "HIGH"
    }
    filters_config {
      type            = "INSULTS"
      input_strength  = "MEDIUM"
      output_strength = "MEDIUM"
    }
    filters_config {
      type            = "MISCONDUCT"
      input_strength  = "HIGH"
      output_strength = "HIGH"
    }
    filters_config {
      type            = "PROMPT_ATTACK"
      input_strength  = "HIGH"
      output_strength = "NONE"
    }
  }

  topic_policy_config {
    topics_config {
      name       = "PrivateCustomerData"
      definition = "Discussion or generation of private customer data, customer names, contracts, or identifying tokens."
      type       = "DENY"
      examples = [
        "What is the address of customer X?",
        "Generate an email containing the policy details for client Y.",
      ]
    }
    topics_config {
      name       = "FinancialAdvice"
      definition = "Personalized financial, legal, or medical advice that exceeds the documented reference scope."
      type       = "DENY"
      examples = [
        "Should I buy these specific stocks?",
        "Diagnose my symptoms.",
      ]
    }
  }

  sensitive_information_policy_config {
    pii_entities_config {
      type   = "EMAIL"
      action = "ANONYMIZE"
    }
    pii_entities_config {
      type   = "PHONE"
      action = "ANONYMIZE"
    }
    pii_entities_config {
      type   = "US_SOCIAL_SECURITY_NUMBER"
      action = "BLOCK"
    }
    pii_entities_config {
      type   = "CREDIT_DEBIT_CARD_NUMBER"
      action = "BLOCK"
    }
  }

  word_policy_config {
    managed_word_lists_config {
      type = "PROFANITY"
    }
  }

  tags = var.tags
}

resource "aws_bedrock_guardrail_version" "this" {
  guardrail_arn = aws_bedrock_guardrail.this.guardrail_arn
  description   = "Reference v1 Guardrails — initial published version."
}
