#!/bin/bash
# Check the latest upstream swaks release and update SWAKS_VERSION in the Dockerfile.
set -Eeuo pipefail

cd "$(dirname "$0")"

LATEST=$(curl -fsSL https://api.github.com/repos/jetmore/swaks/releases/latest \
    | sed -nE 's/.*"tag_name": *"v([^"]+)".*/\1/p' \
    | head -n1)

if [ -z "${LATEST}" ]; then
    echo "Could not determine latest swaks version from GitHub API" >&2
    exit 1
fi

CURRENT=$(sed -nE 's/^ARG SWAKS_VERSION=(.*)$/\1/p' Dockerfile)

if [ "${CURRENT}" = "${LATEST}" ]; then
    echo "Already up to date (SWAKS_VERSION=${CURRENT})"
    exit 0
fi

echo "Updating SWAKS_VERSION: ${CURRENT} -> ${LATEST}"
sed -r -i "s@^(ARG SWAKS_VERSION=).*@\1${LATEST}@g" Dockerfile

if [ "${COMMIT:-0}" = "1" ]; then
    git add Dockerfile
    git commit -m "update swaks to ${LATEST}"
fi
