#!/usr/bin/env bash
# Build the images of the checked-out release commit for this runner's
# architecture and push them to the app's staging registry.
set -euo pipefail
arch=${1:?expected amd64 or arm64}
export DOCKER_CONFIG
DOCKER_CONFIG=$(mktemp -d)
trap 'rm -rf "$DOCKER_CONFIG"' EXIT
app_key=$(ironflock app publish --print-app-key)
[[ $app_key =~ ^[1-9][0-9]*$ ]]

services=$(bash scripts/release-services.sh)
if [[ -f docker-compose.yml ]]; then
    tags=()
    for service in $services; do tags+=(--set "$service.tags=release/$service:$arch"); done
    docker buildx bake -f docker-compose.yml --set "*.platform=linux/$arch" "${tags[@]}" --provenance=false --load
else
    docker buildx build --platform "linux/$arch" --tag "release/main:$arch" --provenance=false --load .
fi

version=$(cat VERSION)
for service in $services; do
    # Renew the short-lived login after the build and before each push.
    prefix=$(ironflock app publish --app "$app_key" --registry-login < /dev/null)
    docker tag "release/$service:$arch" "$prefix/$service:$version-$arch"
    docker push "$prefix/$service:$version-$arch"
done
