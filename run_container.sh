#!/usr/bin/env bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

docker run --rm -it \
    --name eo-jules-dev \
    --mount type=bind,source="$PROJECT_DIR",target=/workspace \
    eo-jules:dev