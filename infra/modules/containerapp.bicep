@description('Azure region for Container Apps.')
param location string

@description('Container Apps Environment name.')
param environmentName string

@description('Container App name.')
param appName string

@description('Container image for the Order Intake API.')
param containerImage string = 'mcr.microsoft.com/k8se/quickstart:latest'

@description('Listening port inside the container.')
param targetPort int = 3000

@description('Minimum replicas (0 keeps idle spend near zero).')
@minValue(0)
param minReplicas int = 0

@description('Maximum replicas for the sandbox.')
@minValue(1)
param maxReplicas int = 3

resource managedEnvironment 'Microsoft.App/managedEnvironments@2024-03-01' = {
  name: environmentName
  location: location
  properties: {
    // Consumption workload profile — scale to zero when idle
    workloadProfiles: [
      {
        name: 'Consumption'
        workloadProfileType: 'Consumption'
      }
    ]
  }
}

resource containerApp 'Microsoft.App/containerApps@2024-03-01' = {
  name: appName
  location: location
  properties: {
    managedEnvironmentId: managedEnvironment.id
    workloadProfileName: 'Consumption'
    configuration: {
      ingress: {
        external: true
        targetPort: targetPort
        transport: 'auto'
        allowInsecure: false
      }
    }
    template: {
      containers: [
        {
          name: 'order-intake'
          image: containerImage
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
          env: [
            {
              name: 'PORT'
              value: string(targetPort)
            }
          ]
          // Add an HTTP liveness probe once containerImage points at the Order Intake build (/health).
        }
      ]
      scale: {
        minReplicas: minReplicas
        maxReplicas: maxReplicas
      }
    }
  }
}

output environmentId string = managedEnvironment.id
output fqdn string = containerApp.properties.configuration.ingress.fqdn
output appName string = containerApp.name
