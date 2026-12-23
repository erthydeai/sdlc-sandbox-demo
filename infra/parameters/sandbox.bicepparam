using '../main.bicep'

// Replace nameSuffix with a short unique value (for example initials + digits).
param nameSuffix = 'ed01'

// Swap to your published Order Intake image after the first container build.
param containerImage = 'mcr.microsoft.com/k8se/quickstart:latest'

param publisherEmail = 'sandbox@example.com'
