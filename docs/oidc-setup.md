# OIDC setup (run once, Azure CLI / Cloud Shell)

```bash
REPO="Yderf3388/azure-bicep-landing-zone"
RG="rg-lab-neu"; LOC="northeurope"
SUB=$(az account show --query id -o tsv)
TENANT=$(az account show --query tenantId -o tsv)

az group create -n $RG -l $LOC --tags owner=fryderyk env=lab costCenter=personal

APP_ID=$(az ad app create --display-name gh-azure-bicep-lz --query appId -o tsv)
az ad sp create --id $APP_ID

# Federated credential for pull requests (validate.yml)
az ad app federated-credential create --id $APP_ID --parameters '{
  "name":"gh-pr","issuer":"https://token.actions.githubusercontent.com",
  "subject":"repo:'$REPO':pull_request","audiences":["api://AzureADTokenExchange"]}'

# Federated credential for the prod environment (deploy.yml)
az ad app federated-credential create --id $APP_ID --parameters '{
  "name":"gh-prod","issuer":"https://token.actions.githubusercontent.com",
  "subject":"repo:'$REPO':environment:prod","audiences":["api://AzureADTokenExchange"]}'

# Contributor on the resource group only
az role assignment create --assignee $APP_ID --role Contributor \
  --scope /subscriptions/$SUB/resourceGroups/$RG

echo "AZURE_CLIENT_ID=$APP_ID"; echo "AZURE_TENANT_ID=$TENANT"; echo "AZURE_SUBSCRIPTION_ID=$SUB"
```

Then in GitHub: **Settings > Secrets and variables > Actions** add the 3 values.
**Settings > Environments > New `prod`** > Required reviewers = you.
**Settings > Branches** > protect `main`, require the `validate` check.

Note: deleting the RG removes the role assignment. Re-run `az group create` and the
`az role assignment create` line before redeploying.
