#!/usr/bin/env bash
set -euo pipefail

image="${1:?Missing image}"
if [[ ! "$image" =~ ^ghcr\.io/[a-z0-9._-]+/[a-z0-9._-]+:[a-f0-9]{40}$ ]]; then
  printf 'Invalid image tag\n' >&2
  exit 1
fi

cd /opt/tryout-app
umask 077
previous=""
if [[ -f .deployed-image ]]; then
  previous="$(< .deployed-image)"
fi

export APP_IMAGE="$image"
docker compose pull app
if docker compose up -d --wait --wait-timeout 90 app; then
  printf '%s\n' "$image" > .deployed-image.new
  mv .deployed-image.new .deployed-image
  exit 0
fi

printf 'Deployment failed health checks\n' >&2
if [[ -n "$previous" && "$previous" != "$image" ]]; then
  export APP_IMAGE="$previous"
  docker compose up -d --wait --wait-timeout 90 app
fi
exit 1
