# azure-bicep-landing-zone

Hub-and-spoke Azure network in modular Bicep, deployed by GitHub Actions with OIDC.

![architecture](docs/architecture.png)

## What it deploys (rg-lab-weu, West Europe)
- Hub VNet `10.0.0.0/16` (snet-mgmt) and spoke VNet `10.1.0.0/16` (snet-workload)
- Two-way VNet peering
- NSGs: allow only SSH between mgmt and workload, deny all other inbound
- Log Analytics (30 days, 1 GB/day cap) + NSG diagnostic settings
- Tags: owner, env, costCenter

## Pipeline
| Stage | Trigger | Action |
|---|---|---|
| Validate | Pull request | bicep build, lint, what-if |
| Deploy | Merge to main | `az deployment group create` after `prod` approval |

Sign-in uses OIDC. No secrets stored, only IDs. See [docs/oidc-setup.md](docs/oidc-setup.md).

## Local deploy (week 1)
```bash
az login
az group create -n rg-lab-weu -l westeurope
az deployment group create -g rg-lab-weu -f infra/main.bicep -p infra/main.bicepparam
```

## Cost control
Budget alert at $5. Delete the RG after each session: `az group delete -n rg-lab-weu --yes`.

## What I learned
_TODO_
