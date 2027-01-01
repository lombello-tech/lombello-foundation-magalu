#!/usr/bin/env bash
# Runs every offline check. Needs network access for the provider, but no Magalu account.
#
#   scripts/check.sh              everything
#   scripts/check.sh terraform    one group: static, security or terraform
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

export PATH="$PWD/.tools/bin:$PATH"
export CHECKPOINT_DISABLE=1 TF_IN_AUTOMATION=1 TF_INPUT=0
export TF_PLUGIN_CACHE_DIR="$PWD/.tools/plugin-cache"
export TFLINT_PLUGIN_DIR="$PWD/.tools/tflint-plugins"
unset MGC_API_KEY TF_VAR_api_key
mkdir -p "$TF_PLUGIN_CACHE_DIR" "$TFLINT_PLUGIN_DIR"

for tool in terraform tflint gitleaks actionlint shellcheck; do
  command -v "$tool" >/dev/null || { echo "$tool not found: run scripts/install-tools.py" >&2; exit 1; }
done

check_static() {
  terraform fmt -check -recursive -diff .
  shellcheck scripts/*.sh
  actionlint
  tflint --recursive --config "$PWD/.tflint.hcl" --minimum-failure-severity=warning
}

# No scanner here knows the mgc provider. What is insecure is refused by the tests.
check_security() {
  gitleaks dir --no-banner --redact --log-level warn .
}

# Validate one directory and run its tests. The output appears only on failure.
check_directory() {
  local dir=$1 log
  log=$(mktemp)
  if (
    cd "$dir"
    [[ -f $LOCK && $dir != examples/* ]] && cp "$LOCK" .terraform.lock.hcl
    terraform init -backend=false -no-color -lockfile=readonly
    terraform validate -no-color
    terraform test -no-color
  ) >"$log" 2>&1; then
    echo "ok    $dir $(grep -o '[0-9]* passed' "$log")"
    rm -f "$log"
  else
    echo "FAIL  $dir"
    cat "$log"
    rm -f "$log"
    return 1
  fi
}
export -f check_directory

check_terraform() {
  export LOCK="$PWD/examples/single-server/.terraform.lock.hcl"
  # Fill the plugin cache once: parallel downloads into it are not safe.
  (cd examples/single-server && terraform init -backend=false -lockfile=readonly >/dev/null)
  # shellcheck disable=SC2016 # $1 belongs to the inner shell.
  git ls-files --cached --others --exclude-standard '*/versions.tf' | xargs -n1 dirname | sort |
    xargs -P "${JOBS:-4}" -I{} bash -euo pipefail -c 'check_directory "$1"' _ {}
}

groups=("$@")
[[ ${#groups[@]} -gt 0 ]] || groups=(static security terraform)
for group in "${groups[@]}"; do
  [[ $group =~ ^(static|security|terraform)$ ]] || { echo "unknown group: $group" >&2; exit 2; }
  echo "== $group"
  "check_$group"
done
echo "All checks passed: ${groups[*]}"
