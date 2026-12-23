@description('Azure region for Service Bus.')
param location string

@description('Service Bus namespace name (globally unique).')
param name string

@description('Queue name for accepted orders.')
param queueName string = 'orders-accepted'

resource namespace 'Microsoft.ServiceBus/namespaces@2022-10-01-preview' = {
  name: name
  location: location
  sku: {
    name: 'Basic'
    tier: 'Basic'
  }
  properties: {}
}

resource queue 'Microsoft.ServiceBus/namespaces/queues@2022-10-01-preview' = {
  parent: namespace
  name: queueName
  properties: {
    deadLetteringOnMessageExpiration: true
    maxDeliveryCount: 10
  }
}

output namespaceId string = namespace.id
output namespaceName string = namespace.name
output queueName string = queue.name
