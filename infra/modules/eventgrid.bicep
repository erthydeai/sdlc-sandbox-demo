@description('Azure region for Event Grid.')
param location string

@description('Event Grid topic name.')
param name string

resource topic 'Microsoft.EventGrid/topics@2025-02-15' = {
  name: name
  location: location
  // Basic tier is the default public topic SKU for Event Grid custom topics
  properties: {
    inputSchema: 'EventGridSchema'
  }
}

output topicId string = topic.id
output topicEndpoint string = topic.properties.endpoint
output topicName string = topic.name
