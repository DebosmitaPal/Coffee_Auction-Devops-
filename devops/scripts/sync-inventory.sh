#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF_DIR="${SCRIPT_DIR}/../terraform"
ANSIBLE_DIR="${SCRIPT_DIR}/../ansible"

ENTRY="$(terraform -chdir="$TF_DIR" output -raw ansible_inventory_entry)"

cat > "${ANSIBLE_DIR}/inventory.ini" <<EOF
[coffee_auction]
${ENTRY}
EOF

echo "Updated ${ANSIBLE_DIR}/inventory.ini:"
cat "${ANSIBLE_DIR}/inventory.ini"
