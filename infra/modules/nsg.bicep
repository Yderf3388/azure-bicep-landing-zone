param name string
param location string
param tags object
param rules array = []
param workspaceId string

// Custom rules sit above a final explicit deny of all other inbound traffic.
var denyAll = {
  name: 'Deny-All-Inbound'
  properties: {
    priority: 4096, direction: 'Inbound', access: 'Deny', protocol: '*'
    sourceAddressPrefix: '*', sourcePortRange: '*'
    destinationAddressPrefix: '*', destinationPortRange: '*'
  }
}

resource nsg 'Microsoft.Network/networkSecurityGroups@2023-11-01' = {
  name: name
  location: location
  tags: tags
  properties: { securityRules: concat(rules, [ denyAll ]) }
}

resource diag 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'diag-${name}'
  scope: nsg
  properties: {
    workspaceId: workspaceId
    logs: [ { categoryGroup: 'allLogs', enabled: true } ]
  }
}

output id string = nsg.id
