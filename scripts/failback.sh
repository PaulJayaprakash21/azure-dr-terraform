#!/usr/bin/env bash
# Return users to the primary region.
set -euo pipefail
cd "$(dirname "$0")/.."

RG=$(terraform output -raw global_resource_group)
TM=$(terraform output -raw traffic_manager_name)
PRIMARY_URL=$(terraform output -raw primary_url)

echo "Checking the primary region first..."
curl -fsS -m 10 "$PRIMARY_URL/health"

echo "Turning the primary endpoint back on..."
az network traffic-manager endpoint update -g "$RG" --profile-name "$TM" \
  --type azureEndpoints -n primary --endpoint-status Enabled -o none

echo "Done. Once scripts/status.sh shows primary as active, scale the secondary back to 1:"
echo "az vmss scale --new-capacity 1 -g $(terraform output -raw secondary_resource_group) -n $(terraform output -raw secondary_vmss_name)"
