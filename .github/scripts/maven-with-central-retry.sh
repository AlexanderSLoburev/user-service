#!/usr/bin/env bash
set -euo pipefail

max_attempts=3

for ((attempt = 1; attempt <= max_attempts; attempt++)); do
  log_file="$(mktemp)"

  if mvn -B "$@" 2>&1 | tee "$log_file"; then
    rm -f "$log_file"
    exit 0
  else
    status=$?
  fi

  if [[ "$attempt" -eq "$max_attempts" ]] ||
    ! grep -Eiq 'HTTP Status: 429|status( code)?: 429|Too Many Requests' "$log_file"; then
    rm -f "$log_file"
    exit "$status"
  fi

  rm -f "$log_file"
  delay=$((30 * (2 ** (attempt - 1))))
  echo "Maven Central rate-limited the request; retrying in ${delay}s (attempt $((attempt + 1))/$max_attempts)."
  sleep "$delay"
done
