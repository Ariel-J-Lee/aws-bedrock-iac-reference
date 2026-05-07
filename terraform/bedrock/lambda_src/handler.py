"""Minimal Lambda handler — Bedrock invocation entry point.

Public synthetic reference; not a deployable application. The handler
demonstrates the IAM-condition surface that ties the Lambda execution
role to a specific Bedrock model + Guardrails ARN. No live deployment
runs this code at any version of this repo.
"""

from __future__ import annotations

import json
import logging
import os
from typing import Any, Dict

logger = logging.getLogger()
logger.setLevel(os.environ.get("LOG_LEVEL", "INFO"))

MODEL_ID = os.environ.get("BEDROCK_MODEL_ID", "")
GUARDRAIL_ID = os.environ.get("BEDROCK_GUARDRAIL", "")
GUARDRAIL_VERSION = os.environ.get("BEDROCK_GUARDRAIL_V", "")
REGION = os.environ.get("BEDROCK_REGION", "")


def invoke(event: Dict[str, Any], context: Any) -> Dict[str, Any]:
    """Reference Bedrock-invocation entry point.

    The real boto3 client construction + Converse API call would land
    here in a deployable build of this module. This reference repo
    intentionally leaves the call site documented but unexecuted to
    avoid any implication that live AWS interaction has been observed.
    """
    logger.info(
        json.dumps(
            {
                "event": "bedrock.invoke.requested",
                "model_id": MODEL_ID,
                "guardrail_id": GUARDRAIL_ID,
                "guardrail_version": GUARDRAIL_VERSION,
                "region": REGION,
            }
        )
    )

    return {
        "status": "reference_handler_placeholder",
        "message": (
            "This handler ships in a public reference repo. The "
            "real Bedrock invocation lands in a deployable build."
        ),
        "model_id": MODEL_ID,
        "guardrail_id": GUARDRAIL_ID,
    }
