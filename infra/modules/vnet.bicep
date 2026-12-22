param name string
param location string
param tags object
param addressPrefix string
param subnetName string
param subnetPrefix string
param nsgId string

resource vnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: name
  location: location
  tags: tags
  properties: {
    addressSpace: { addressPrefixes: [ addressPrefix ] }
    subnets: [
      {
        name: subnetName
        properties: {
          addressPrefix: subnetPrefix
          networkSecurityGroup: { id: nsgId }
        }
      }
    ]
  }
}

output id string = vnet.id
output name string = vnet.name
