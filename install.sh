#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if [[ $# -eq 1 && "$1" == --check ]]; then
    exec "$root/scripts/check-environment.sh"
fi
exec python3 "$root/scripts/deploy.py" install "$@"
