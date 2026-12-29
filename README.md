# Azure Disaster Recovery with Terraform

A web app running in two Azure regions. Canada Central serves users, and Canada East is ready to take over. Traffic Manager checks both regions and sends users to the healthy one.

![Architecture](docs/architecture.png)

## How it works

- One Terraform module, `modules/regional-stack`, builds both regions, so they stay the same.
- Each region has a virtual network, a load balancer and a VM scale set running nginx.
- Traffic Manager uses **priority routing**. Primary is 1 and secondary is 2.
- It checks `/health` every 10 seconds. After repeated failures it marks the region as down and DNS starts pointing to the other one.
- The secondary keeps one VM running, so there is always something to fail over to.
- Azure Monitor sends an email when a region goes down.

## Deploy

You need the Azure CLI, Terraform and an SSH key at `~/.ssh/id_rsa.pub`.

```bash
az login
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform apply
terraform output app_url
```

`terraform.tfvars` holds the subscription ID and the alert email. Give the VMs a few minutes to install nginx. The page shows which region served it.

## Recovery runbook

### Planned failover (maintenance in the primary region)

```bash
./scripts/failover.sh
./scripts/status.sh
```

The script checks that the secondary is healthy before it touches anything, then scales it up and turns off the primary endpoint.

### Going back

```bash
./scripts/failback.sh
./scripts/status.sh
```

Scale the secondary back down only after the status shows primary as active.

### Testing an unplanned outage

Stop the primary VMs and let Traffic Manager notice by itself:

```bash
az vmss stop -g rg-drdemo-primary -n vmss-drdemo-primary
watch -n 5 ./scripts/status.sh
```

Then bring them back:

```bash
az vmss start -g rg-drdemo-primary -n vmss-drdemo-primary
```

Write down the results of each test:

| Date | Test | Time to switch | Time to go back | Notes |
|---|---|---|---|---|
| | | | | |

## How long does failover take?

Detection takes about 30 to 40 seconds: a check every 10 seconds, with 3 failures allowed. Clients may also keep the old DNS answer for up to the 30 second TTL. So expect one to two minutes, and measure it with the test above.

## Limits

- The site is static, so there is no data to replicate. A real app would also need a replicated database, for example a SQL failover group.
- Traffic Manager works through DNS. Browsers that cached the old address can take longer to move.
- HTTP only.

## Clean up

```bash
terraform destroy
```

---
Built with help from AI tools.
