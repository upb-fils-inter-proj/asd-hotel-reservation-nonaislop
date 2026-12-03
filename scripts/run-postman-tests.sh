#!/usr/bin/env bash
# Runs the Postman collection against the running system with Newman (Postman's command-line runner).
# Needs Node.js (npx) and the system started with `docker compose up --build -d`.
# Extra arguments go to Newman, e.g. ./scripts/run-postman-tests.sh --folder "3. Booking and payment"
set -euo pipefail
cd "$(dirname "$0")/.."

NEWMAN_VERSION=6.2.3

command -v npx >/dev/null || { echo "npx not found: install Node.js 18 or newer (https://nodejs.org)" >&2; exit 1; }

# Fill a git-ignored copy of the environment with the passwords from ./secrets.
./scripts/make-postman-env.sh >/dev/null

if ! curl -fs -o /dev/null http://localhost:8090/login; then
  echo "The web app is not answering on http://localhost:8090: start the system first:" >&2
  echo "  docker compose up --build -d" >&2
  exit 1
fi

exec npx --yes "newman@${NEWMAN_VERSION}" run postman/hotel-reservation.postman_collection.json \
  -e postman/hotel-reservation-local.with-secrets.postman_environment.json "$@"
