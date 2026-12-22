targetScope = 'resourceGroup'

param location string = resourceGroup().location
param owner string
param env string = 'lab'
param costCenter string = 'personal'

var tags = { owner: owner, env: env, costCenter: costCenter }

module law 'modules/loganalytics.bicep' = {
  name: 'law'
  params: { name: 'law-lab-weu', location: location, tags: tags }
}

module nsgMgmt 'modules/nsg.bicep' = {
  name: 'nsg-mgmt'
  params: {
    name: 'nsg-hub-mgmt'
    location: location
    tags: tags
    workspaceId: law.outputs.id
    rules: [
      {
        name: 'Allow-SSH-From-Spoke'
        properties: {
          priority: 100, direction: 'Inbound', access: 'Allow', protocol: 'Tcp'
          sourceAddressPrefix: '10.1.0.0/16', sourcePortRange: '*'
          destinationAddressPrefix: '*', destinationPortRange: '22'
        }
      }
    ]
  }
}

module nsgWork 'modules/nsg.bicep' = {
  name: 'nsg-work'
  params: {
    name: 'nsg-spoke-workload'
    location: location
    tags: tags
    workspaceId: law.outputs.id
    rules: [
      {
        name: 'Allow-SSH-From-Hub-Mgmt'
        properties: {
          priority: 100, direction: 'Inbound', access: 'Allow', protocol: 'Tcp'
          sourceAddressPrefix: '10.0.1.0/24', sourcePortRange: '*'
          destinationAddressPrefix: '*', destinationPortRange: '22'
        }
      }
    ]
  }
}

module hub 'modules/vnet.bicep' = {
  name: 'vnet-hub'
  params: {
    name: 'vnet-hub-weu', location: location, tags: tags
    addressPrefix: '10.0.0.0/16', subnetName: 'snet-mgmt', subnetPrefix: '10.0.1.0/24'
    nsgId: nsgMgmt.outputs.id
  }
}

module spoke 'modules/vnet.bicep' = {
  name: 'vnet-spoke'
  params: {
    name: 'vnet-spoke-weu', location: location, tags: tags
    addressPrefix: '10.1.0.0/16', subnetName: 'snet-workload', subnetPrefix: '10.1.1.0/24'
    nsgId: nsgWork.outputs.id
  }
}

module hubToSpoke 'modules/peering.bicep' = {
  name: 'peer-hub-spoke'
  params: { localVnetName: hub.outputs.name, remoteVnetId: spoke.outputs.id, peeringName: 'hub-to-spoke' }
}

module spokeToHub 'modules/peering.bicep' = {
  name: 'peer-spoke-hub'
  params: { localVnetName: spoke.outputs.name, remoteVnetId: hub.outputs.id, peeringName: 'spoke-to-hub' }
}
