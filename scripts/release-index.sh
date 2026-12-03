#!/usr/bin/env bash
# Join the images staged per architecture into one index per service and hand
# their digests to the publish job.
set -euo pipefail
(($#)) || { echo 'expected the architectures of the release' >&2; exit 1; }
export DOCKER_CONFIG
DOCKER_CONFIG=$(mktemp -d)
trap 'rm -rf "$DOCKER_CONFIG"' EXIT
app_key=$(ironflock app publish --print-app-key)
[[ $app_key =~ ^[1-9][0-9]*$ ]]
version=$(cat VERSION)
prefix=$(ironflock app publish --app "$app_key" --registry-login < /dev/null)
images=()
for service in $(bash scripts/release-services.sh); do
    target="$prefix/$service:$version"
    docker buildx imagetools create --tag "$target" "${@/#/$target-}"
    digest=$(docker buildx imagetools inspect "$target" --format '{{json .Manifest}}' |
        jq -er '.digest | select(test("^sha256:[0-9a-f]{64}$"))')
    images+=("$service=$digest")
done
# The CLI's --image flag accepts a comma-separated service=digest map.
(IFS=,; echo "images=${images[*]}") >> "$GITHUB_OUTPUT"
echo "app_key=$app_key" >> "$GITHUB_OUTPUT"
