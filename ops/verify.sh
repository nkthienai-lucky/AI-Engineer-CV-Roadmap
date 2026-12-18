#!/usr/bin/env bash
# Local gate for the docs-only roadmap repo; CI runs exactly this script.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

python3 ops/check_docs.py --self-test
python3 ops/check_docs.py
