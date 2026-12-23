@description('Azure region for API Management.')
param location string

@description('Name of the APIM service (globally unique).')
param name string

@description('Publisher organisation name.')
param publisherName string = 'Ed Hyde Sandbox'

@description('Publisher email for APIM notifications.')
param publisherEmail string = 'sandbox@example.com'

@description('Backend URL for the Order Intake API.')
param backendUrl string

@description('Inline APIM policy XML for the orders API.')
param ordersPolicyXml string

resource apim 'Microsoft.ApiManagement/service@2023-09-01-preview' = {
  name: name
  location: location
  sku: {
    name: 'Consumption'
    capacity: 0
  }
  properties: {
    publisherName: publisherName
    publisherEmail: publisherEmail
  }
}

resource api 'Microsoft.ApiManagement/service/apis@2023-09-01-preview' = {
  parent: apim
  name: 'orders'
  properties: {
    displayName: 'Order Intake'
    path: 'orders'
    protocols: ['https']
    subscriptionRequired: false
    serviceUrl: backendUrl
  }
}

resource healthOp 'Microsoft.ApiManagement/service/apis/operations@2023-09-01-preview' = {
  parent: api
  name: 'get-health'
  properties: {
    displayName: 'Health'
    method: 'GET'
    urlTemplate: '/health'
  }
}

resource createOrderOp 'Microsoft.ApiManagement/service/apis/operations@2023-09-01-preview' = {
  parent: api
  name: 'create-order'
  properties: {
    displayName: 'Create order'
    method: 'POST'
    urlTemplate: '/orders'
  }
}

resource getOrderOp 'Microsoft.ApiManagement/service/apis/operations@2023-09-01-preview' = {
  parent: api
  name: 'get-order'
  properties: {
    displayName: 'Get order'
    method: 'GET'
    urlTemplate: '/orders/{id}'
    templateParameters: [
      {
        name: 'id'
        type: 'string'
        required: true
      }
    ]
  }
}

resource apiPolicy 'Microsoft.ApiManagement/service/apis/policies@2023-09-01-preview' = {
  parent: api
  name: 'policy'
  properties: {
    format: 'rawxml'
    value: ordersPolicyXml
  }
}

output gatewayUrl string = apim.properties.gatewayUrl
output name string = apim.name
