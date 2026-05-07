# Bedrock surface

This release ships the minimum Bedrock surface per [`../ROADMAP.md`](../ROADMAP.md): model invocation IaC plus one Bedrock managed feature.

## Shipped at v1

| # | Bedrock element | Shape in this release |
|---|---|---|
| 1 | **Model invocation** | IAM role scoped for `bedrock:InvokeModel`, `bedrock:InvokeModelWithResponseStream`, `bedrock:Converse`, `bedrock:ConverseStream`, `bedrock:ApplyGuardrail`. Region pinned `us-east-1`. Model family: `anthropic.claude-3-5-sonnet-20241022-v2:0`. The Resource list pins exactly two ARNs — the foundation-model ARN and the Guardrail ARN — no wildcards on the Bedrock API surface. |
| 2 | **Bedrock Guardrails** | The recommended-default managed feature for v1 (lowest IaC surface, highest governance signal, no corpus dependency). Configuration documented below. |

## Bedrock Guardrails configuration

| Section | Setting |
|---|---|
| Content filters | VIOLENCE / HATE / SEXUAL / MISCONDUCT / PROMPT_ATTACK at HIGH (input + output where applicable); INSULTS at MEDIUM. PROMPT_ATTACK has output_strength=NONE because output filtering doesn't apply to that category. |
| Topic policy | Two denied topics: `PrivateCustomerData` (private customer data, contracts, identifying tokens), `FinancialAdvice` (personalized financial / legal / medical advice). Each carries 2 example phrases per the AWS API. |
| PII redaction | `EMAIL` and `PHONE` anonymized; `US_SOCIAL_SECURITY_NUMBER` and `CREDIT_DEBIT_CARD_NUMBER` blocked. |
| Word policy | Managed `PROFANITY` word list. |
| Versioning | `aws_bedrock_guardrail_version` resource publishes the initial version. The Lambda environment binds the Guardrail ID + version explicitly. |

## Lambda harness (canonical entry point)

`terraform/bedrock/lambda.tf` ships a minimal Lambda function (`{name_prefix}-bedrock-invoker`):

- Runtime: Python 3.12 on `arm64`
- Reserved concurrency: 5 (cost-control)
- VPC: attached to the private subnets via the network module's Lambda SG
- KMS: environment variables encrypted with the same CMK; the role has Decrypt + GenerateDataKey on the CMK
- Tracing: X-Ray active mode
- Logging: JSON application format; INFO application + WARN system levels; CloudWatch log group already provisioned in the observability module

The handler at `terraform/bedrock/lambda_src/handler.py` is a public reference — it documents the IAM-condition surface that ties the Lambda execution role to a specific Bedrock model + Guardrails ARN. The handler is never invoked at any version of this repo. A deployable build of the same module would replace the handler with a real boto3 Bedrock client call.

## Alternative managed features (not shipped at v1)

The Bedrock surface contract requires "at least one of {Guardrails, Knowledge Bases, Agents/action groups}." This release ships Guardrails. Future iterations may add:

- **Knowledge Bases** — strongest cross-portfolio tie-in (vector retrieval), but adds corpus dependency. Not at v1 to keep the slice corpus-free.
- **Agents / action groups** — overlaps semantically with the sibling `agent-runtime-observability` repo's lane. Not at v1 to avoid sister-repo drift.

Either alternative would land in a separate packet with its own IaC and dry-run evidence.

## Optional v1 add — captured

- **Lambda invocation harness** (per the v1 contract's optional list): shipped above.
- **Prompt caching stanza** (per the v1 contract's optional list): not shipped at v1; acceptable v2 addition when the chosen model supports it for the Converse API and AWS provider models the resource cleanly.
