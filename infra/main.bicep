targetScope = 'resourceGroup'

@description('Azure region for sandbox resources.')
param location string = resourceGroup().location

@description('Short unique suffix to keep globally unique names collision-free.')
@minLength(3)
@maxLength(8)
param nameSuffix string

@description('Container image for the Order Intake API. Replace after first ACR/GHCR publish.')
param containerImage string = 'mcr.microsoft.com/k8se/quickstart:latest'

@description('Optional APIM publisher email.')
param publisherEmail string = 'sandbox@example.com'

var suffix = toLower(nameSuffix)
var apimName = 'apim-sdlc-${suffix}'
var sbName = 'sb-sdlc-${suffix}'
var egName = 'eg-orders-${suffix}'
var logicAppName = 'la-order-sink-${suffix}'
var caeName = 'cae-sdlc-${suffix}'
var caName = 'ca-order-intake-${suffix}'

var ordersPolicyXml = loadTextContent('apim/policies/orders-policy.xml')

module containerApp 'modules/containerapp.bicep' = {
  name: 'containerapp'
  params: {
    location: location
    environmentName: caeName
    appName: caName
    containerImage: containerImage
  }
}

module serviceBus 'modules/servicebus.bicep' = {
  name: 'servicebus'
  params: {
    location: location
    name: sbName
  }
}

module eventGrid 'modules/eventgrid.bicep' = {
  name: 'eventgrid'
  params: {
    location: location
    name: egName
  }
}

module logicApp 'modules/logicapp.bicep' = {
  name: 'logicapp'
  params: {
    location: location
    name: logicAppName
  }
}

module apim 'modules/apim.bicep' = {
  name: 'apim'
  params: {
    location: location
    name: apimName
    publisherEmail: publisherEmail
    backendUrl: 'https://${containerApp.outputs.fqdn}'
    ordersPolicyXml: ordersPolicyXml
  }
}

output apimGatewayUrl string = apim.outputs.gatewayUrl
output containerAppFqdn string = containerApp.outputs.fqdn
output serviceBusNamespace string = serviceBus.outputs.namespaceName
output eventGridTopicEndpoint string = eventGrid.outputs.topicEndpoint
output logicAppName string = logicApp.outputs.workflowName
