#!/usr/bin/env bash
set -euo pipefail
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib/environment.sh
source "$script_dir/lib/environment.sh"
vn_collect_environment
vn_environment_report
