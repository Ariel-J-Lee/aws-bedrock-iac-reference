#!/usr/bin/env bash
# Convenience wrapper for `make checkov`.
set -euo pipefail
exec make checkov
