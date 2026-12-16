#!/usr/bin/env bash
# Compile-only test: every data/<group>/<name>.json and
# test-data/<group>/<name>/<case>.json must produce a PDF from
# templates/<group>/<name>.typ via pdfgenrs.
set -euo pipefail

cd "$(dirname "$0")/.."

# Match the architecture of the pinned pdfgenrs image, including on ARM hosts.
PLATFORM=linux/amd64
CONTAINER=""
RESPONSE="$(mktemp)"

cleanup() {
  rm -f "$RESPONSE"
  if [ -n "$CONTAINER" ]; then
    docker rm -f "$CONTAINER" >/dev/null 2>&1 || true
  fi
}
trap cleanup EXIT

# Let Docker choose a free loopback port unless the caller requests one.
IMAGE=$(docker build --quiet --platform "$PLATFORM" --network=none --target development .)
CONTAINER=$(docker run --platform "$PLATFORM" --publish "127.0.0.1:${PORT:-}:8080" --detach "$IMAGE")
BASE_URL="http://$(docker port "$CONTAINER" 8080/tcp)"

ready=false
for i in $(seq 1 30); do
  if curl --noproxy "*" --max-time 3 -sf -o /dev/null "$BASE_URL/internal/is_ready"; then
    ready=true
    break
  fi
  echo "Waiting for pdfgenrs... ($i/30)"
  sleep 2
done
if [ "$ready" != true ]; then
  echo "::error::pdfgenrs did not become ready in time"
  docker logs "$CONTAINER"
  exit 1
fi

failed=0
total=0
while IFS= read -r data_file; do
  case "$data_file" in
    test-data/*)
      relative="${data_file#test-data/}"
      group="${relative%%/*}"
      name="$(basename "$(dirname "$relative")")"
      label="$group/$name ($(basename "$relative"))"
      ;;
    *)
      relative="${data_file#data/}"
      group="$(dirname "$relative")"
      name="$(basename "$relative" .json)"
      label="$group/$name"
      ;;
  esac
  total=$((total + 1))

  http_status=$(curl --noproxy "*" --max-time 30 -sS -w "%{http_code}" \
    -X POST \
    -H "Content-Type: application/json" \
    --data-binary @"$data_file" \
    -o "$RESPONSE" \
    "$BASE_URL/api/v1/genpdf/$group/$name")
  file_type=$(file --mime-type -b "$RESPONSE")

  if [ "$http_status" = "200" ] && [ "$file_type" = "application/pdf" ]; then
    echo "OK: $label"
  else
    echo "::error title=PDF compile failed::$label: HTTP $http_status, $file_type"
    failed=$((failed + 1))
  fi
done < <(find data test-data -name '*.json' -type f | sort)

echo "=== Results: $((total - failed))/$total templates compiled ==="
if [ "$total" -eq 0 ]; then
  echo "::error::No data files found"
  exit 1
fi
if [ "$failed" -ne 0 ]; then
  echo "--- pdfgenrs logs ---"
  docker logs "$CONTAINER" 2>&1
  exit 1
fi
