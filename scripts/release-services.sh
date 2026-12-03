#!/usr/bin/env bash
# Print the images a release consists of: the Compose services, or "main" for
# an app with a single Dockerfile. Every service must be built from this repository.
set -euo pipefail
if [[ -f docker-compose.yml ]]; then
    docker compose -f docker-compose.yml config --format json | jq -er '
        .services | if length > 0 and all(.[]; .build) then keys[]
        else error("every Compose service needs a build") end'
else
    [[ -f Dockerfile ]]
    echo main
fi
