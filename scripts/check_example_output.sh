#!/usr/bin/env bash
# Fails if the checked-in example output under data/ no longer matches what
# the generator produces. Run by pre-commit (.pre-commit-config.yaml) and by
# the "Example output freshness" CI step, so both say the same thing.
# It regenerates the files itself, so the fix after a local failure is to stage
# them and commit again; CI starts from a clean checkout, so there the fix is to
# regenerate locally and commit the result.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
uv run --frozen python scripts/regenerate_examples.py > /dev/null
if ! git diff --exit-code data/ > /dev/null; then
  if [ "${GITHUB_ACTIONS:-}" = "true" ]; then
    echo "::error::data/ example output is stale — run 'python scripts/regenerate_examples.py' and commit the result"
  else
    echo "The example output under data/ was stale. It has just been regenerated:" >&2
    git diff --stat data/ >&2
    echo "Stage the changed files (git add data/) and commit again." >&2
  fi
  exit 1
fi
