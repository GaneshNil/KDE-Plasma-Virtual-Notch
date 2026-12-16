#!/usr/bin/env bash
set -euo pipefail
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib/environment.sh
source "$script_dir/lib/environment.sh"
vn_collect_environment
if [[ ${1:-} == --plasma-version ]]; then
    printf '%s\n' "$VN_PLASMA_VERSION"
else
    vn_environment_report
fi
