# azure-bicep-landing-zone

Hub-and-spoke Azure network in modular Bicep, deployed by GitHub Actions with OIDC, a what-if preview on every pull request and a manual approval gate.

![architecture](docs/architecture.png)

## What it deploys (rg-lab-neu, North Europe)
- Hub VNet `10.0.0.0/16` (snet-mgmt) and spoke VNet `10.1.0.0/16` (snet-workload)
- Two-way VNet peering
- NSGs: allow only SSH between mgmt and workload, deny all other inbound
- Log Analytics (30 days, 1 GB/day cap) + NSG diagnostic settings
- Tags on everything: owner, env, costCenter

## Pipeline
| Stage | Trigger | Action |
|---|---|---|
| Validate | Pull request | bicep build, lint, what-if |
| Deploy | Merge to main | `az deployment group create` after `prod` approval |

Sign-in uses OIDC (workload identity federation). No passwords are stored, only IDs.
The app registration has Contributor on `rg-lab-neu` only (least privilege). See [docs/oidc-setup.md](docs/oidc-setup.md).

## Local deploy
```bash
az login
az group create -n rg-lab-neu -l northeurope --tags owner=fryderyk env=lab costCenter=personal
az deployment group what-if -g rg-lab-neu -f infra/main.bicep -p infra/main.bicepparam
az deployment group create  -g rg-lab-neu -f infra/main.bicep -p infra/main.bicepparam
