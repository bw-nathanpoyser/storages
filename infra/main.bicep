param location string = 'Australia Southeast'
param storageAccountName string = 'historianstorages'
param functionAppName string = 'webservice-historian-storages-bicep'
param blobName string = 'app-package-${functionAppName}'

@allowed([
  'Production'
  'Development'
])

param environmentType string

var storageEndpointSuffix = environment().suffixes.storage


// module storageAccount 'modules/dataStorage.bicep' = {
//   name: 'dataStorage'
//   params: {
//     location: location
//     storageAccountName: storageAccountName
//     environmentType: environmentType
//   }
// }

resource appServicePlan 'Microsoft.Web/serverfarms@2024-11-01' = {
    name: '${functionAppName}-plan'
    location: location
    kind: 'linux'
    tags: {
        Description: 'Service Plan for the ${functionAppName}'
        Environment: environmentType
        owner: 'Nathan Poyser'
    }
    sku: {
        name: 'FC1'
        tier: 'FlexConsumption'
    }
    properties: {
        reserved: true
        zoneRedundant: false
    }
}

var storageAccountSkuName = (environmentType == 'Production') ? 'Standard_GRS' : 'Standard_LRS'

resource storageAccount 'Microsoft.Storage/storageAccounts@2025-01-01' = {
    name: storageAccountName
    location: location
    sku: {
        name: storageAccountSkuName
    }
    kind: 'StorageV2'
    tags: {
        Environment: environmentType
        Description: 'Historian Storages Data resource ${resourceGroup().id}'
        owner: 'Nathan Poyser'
    }
    properties: {
        accessTier: 'Hot'
    }
}

// This section can be added as it is used by the interface but it can also be ignored
// resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2022-05-01' = {
//     parent: storageAccount
//     name: 'default'
// }

// resource blobContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2022-05-01' = {
//     parent: blobService
//     name: '${blobName}'
// }

// Application Insights
resource appInsights 'Microsoft.Insights/components@2020-02-02' = {
    name: '${functionAppName}-insights'
    location: location
    kind: 'web'
    tags: {
        Environment: environmentType
        Description: 'Application Insights for this function app'
        owner: 'Nathan Poyser'
    }
    properties: {
        Application_Type: 'web'
        Request_Source: 'rest'
    }
}

resource functionApp 'Microsoft.Web/sites@2023-12-01' = {
    name: functionAppName
    location: location
    kind: 'functionapp,linux'
    tags: {
        Description: 'Service Plan for the ${functionAppName}'
        Environment: environmentType
        owner: 'Nathan Poyser'
    }
    properties: {
        serverFarmId: appServicePlan.id
        functionAppConfig: {
            deployment: {
                storage: {
                    type: 'blobContainer'
                    value: 'https://${storageAccountName}.blob.${storageEndpointSuffix}/${blobName}'
                    authentication: {
                        type: 'StorageAccountConnectionString'
                        storageAccountConnectionStringName: 'DEPLOYMENT_STORAGE_CONNECTION_STRING'
                    }
                }
            }
            scaleAndConcurrency: {
                maximumInstanceCount: 100
                instanceMemoryMB: 2048
            }
            runtime: {
                name: 'python'
                version: '3.13'
            }
        }
        appSettings: [
            {
                name: 'APPINSIGHTS_INSTRUMENTATIONKEY'
                value: appInsights.properties.InstrumentationKey
            }
            {
                name: 'APPLICATIONINSIGHTS_CONNECTION_STRING'
                value: appInsights.properties.ConnectionString
            }
        ]
    }
}

// output OutputUser string = storageAccount.outputs.OutputUser


