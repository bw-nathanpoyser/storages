param location string
param storageAccountName string

@allowed([
  'Production'
  'Development'
])

param environmentType string

var storageAccountSkuName = (environmentType == 'Production') ? 'Standard_GRS' : 'Standard_LRS'

resource storageAccount 'Microsoft.Storage/storageAccounts@2025-01-01' = {
    name: storageAccountName
    location: location
    sku: {
        name: storageAccountSkuName
    }
    kind: 'StorageV2'
    tags: {
        Environment: 'Development'
        Description: 'Historian Storages Data resource ${resourceGroup().id}'
        owner: 'Nathan Poyser'
    }
    properties: {
        accessTier: 'Hot'
    }
}

output OutputUser string = deployment().name
