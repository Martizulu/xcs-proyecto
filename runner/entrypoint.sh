#!/usr/bin/env bash

set -euo pipefail

if [[ ! -f .runner ]]; then
    ./config.sh --unattended --replace \
        --url "$REPO_URL" \
        --token "$RUNNER_TOKEN" \
        --name preprod-runner \
        --labels preprod
fi

exec ./run.sh
