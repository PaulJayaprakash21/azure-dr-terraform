#!/usr/bin/env bash
# Move users to the secondary region.
set -euo pipefail
cd "$(dirname "$0")/.."

RG=$(terraform output -raw global_resource_group)
TM=$(terraform output -raw traffic_manager_name)
SECONDARY_URL=$(terraform output -raw secondary_url)

echo "Checking the secondary region first..."
curl -fsS -m 10 "$SECONDARY_URL/health"

echo "Scaling the secondary region to 2 instances..."
az vmss scale --new-capacity 2 -o none \
  -g "$(terraform output -raw secondary_resource_group)" \
  -n "$(terraform output -raw secondary_vmss_name)"

echo "Turning off the primary endpoint..."
az network traffic-manager endpoint update -g "$RG" --profile-name "$TM" \
  --type azureEndpoints -n primary --endpoint-status Disabled -o none

echo "Done. New DNS lookups go to the secondary region. Check with scripts/status.sh"
