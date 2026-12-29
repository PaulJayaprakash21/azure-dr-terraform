#!/usr/bin/env bash
# Show which region is serving users and the health of both.
set -euo pipefail
cd "$(dirname "$0")/.."

curl -s -m 10 "$(terraform output -raw app_url)" || echo "No answer from the app"
az network traffic-manager endpoint list -o table \
  -g "$(terraform output -raw global_resource_group)" \
  --profile-name "$(terraform output -raw traffic_manager_name)" \
  --query "[].{region:name, enabled:endpointStatus, health:endpointMonitorStatus}"
