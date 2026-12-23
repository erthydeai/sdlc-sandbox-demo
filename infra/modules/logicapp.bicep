@description('Azure region for the Logic App.')
param location string

@description('Logic App (Consumption) workflow name.')
param name string

@description('Display name used inside the workflow definition.')
param workflowDisplayName string = 'Order accepted sink'

// Consumption Logic Apps are Microsoft.Logic/workflows — no always-on Standard plan.
resource workflow 'Microsoft.Logic/workflows@2019-05-01' = {
  name: name
  location: location
  properties: {
    state: 'Enabled'
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      contentVersion: '1.0.0.0'
      parameters: {}
      triggers: {
        manual: {
          type: 'Request'
          kind: 'Http'
          inputs: {
            schema: {
              type: 'object'
              properties: {
                orderId: { type: 'string' }
                customerId: { type: 'string' }
                sku: { type: 'string' }
                quantity: { type: 'integer' }
              }
            }
          }
        }
      }
      actions: {
        Compose_acknowledgement: {
          type: 'Compose'
          inputs: {
            message: 'Order accepted sink (sandbox)'
            workflow: workflowDisplayName
            body: '@triggerBody()'
          }
        }
      }
      outputs: {}
    }
  }
}

output workflowId string = workflow.id
output workflowName string = workflow.name
