# Azure ARM Templates

This repository contains ARM templates for deploying Azure resources including Web Apps and Storage Accounts.

## Templates Available

### 1. Web App Template (`webapp-deployment.json`)
Deploys an Azure Web App with the following resources:

- **App Service Plan** - The hosting plan for the web application
- **Web App** - The main web application resource
- **Application Insights** (optional) - For monitoring and telemetry
- **App Settings Configuration** - Basic configuration for the web app

### 2. Storage Account Template (`storage-account-deployment.json`)
Deploys an Azure Storage Account with the following features:

- **Storage Account** - With configurable replication and performance options
- **Blob Service** - With retention policies and versioning options
- **Blob Container** (optional) - A default container for blob storage
- **Security Configuration** - HTTPS enforcement, TLS settings, and access controls

## Web App Parameters

| Parameter | Type | Default Value | Description |
|-----------|------|---------------|-------------|
| `webAppName` | string | *Required* | Name of the web app (must be globally unique) |
| `appServicePlanName` | string | `{webAppName}-plan` | Name of the App Service Plan |
| `location` | string | Resource Group location | Location for all resources |
| `sku` | string | `F1` | SKU of the App Service Plan (F1, B1, S1, P1, etc.) |
| `runtime` | string | `DOTNETCORE|8.0` | Runtime stack for the application |
| `enableApplicationInsights` | bool | `true` | Whether to create Application Insights |
| `applicationInsightsName` | string | `{webAppName}-insights` | Name of Application Insights resource |
| `enableHttpsOnly` | bool | `true` | Force HTTPS only access |
| `ftpsState` | string | `Disabled` | FTPS configuration |

## Storage Account Parameters

| Parameter | Type | Default Value | Description |
|-----------|------|---------------|-------------|
| `storageAccountName` | string | *Required* | Name of storage account (3-24 chars, globally unique) |
| `location` | string | Resource Group location | Location for the storage account |
| `storageAccountType` | string | `Standard_LRS` | Replication type (LRS, GRS, ZRS, etc.) |
| `storageAccountKind` | string | `StorageV2` | Storage account kind |
| `accessTier` | string | `Hot` | Access tier for blob storage (Hot/Cool) |
| `enableHttpsTrafficOnly` | bool | `true` | Enforce HTTPS traffic only |
| `minimumTlsVersion` | string | `TLS1_2` | Minimum TLS version |
| `enableBlobPublicAccess` | bool | `false` | Allow blob public access |
| `enableVersioning` | bool | `false` | Enable blob versioning |
| `enableDeleteRetention` | bool | `true` | Enable blob delete retention |
| `deleteRetentionDays` | int | `7` | Days to retain deleted blobs |
| `createBlobContainer` | bool | `false` | Create a default blob container |
| `blobContainerName` | string | `data` | Name of the blob container |

## Supported Storage Types

- **Standard_LRS** - Locally redundant storage
- **Standard_GRS** - Geo-redundant storage  
- **Standard_ZRS** - Zone-redundant storage
- **Standard_RAGRS** - Read-access geo-redundant storage
- **Premium_LRS** - Premium locally redundant storage

## Supported Runtimes

- .NET Core: `DOTNETCORE|8.0`, `DOTNETCORE|6.0`
- Node.js: `NODE|18-lts`, `NODE|16-lts`
- Python: `PYTHON|3.11`, `PYTHON|3.10`, `PYTHON|3.9`
- PHP: `PHP|8.2`, `PHP|8.1`
- Java: `JAVA|11-java11`, `JAVA|17-java17`

## Deployment Instructions

### Using Azure CLI

1. **Login to Azure:**
   ```bash
   az login
   ```

2. **Create a Resource Group:**
   ```bash
   az group create --name myResourceGroup --location "East US"
   ```

3. **Deploy Web App template:**
   ```bash
   az deployment group create \
     --resource-group myResourceGroup \
     --template-file webapp-deployment.json \
     --parameters webapp-deployment.parameters.json
   ```

4. **Deploy Storage Account template:**
   ```bash
   az deployment group create \
     --resource-group myResourceGroup \
     --template-file storage-account-deployment.json \
     --parameters storage-account-deployment.parameters.json
   ```

### Using PowerShell

1. **Login to Azure:**
   ```powershell
   Connect-AzAccount
   ```

2. **Deploy Web App only:**
   ```powershell
   .\deploy.ps1 -ResourceGroupName "myResourceGroup" -WebAppName "mywebapp123" -DeployWebApp
   ```

3. **Deploy Storage Account only:**
   ```powershell
   .\deploy-storage.ps1 -ResourceGroupName "myResourceGroup" -StorageAccountName "mystorageacct123"
   ```

4. **Deploy both Web App and Storage Account:**
   ```powershell
   .\deploy.ps1 -ResourceGroupName "myResourceGroup" -WebAppName "mywebapp123" -StorageAccountName "mystorageacct123" -DeployBoth
   ```

### Using Azure Portal

1. Go to the Azure Portal
2. Navigate to "Create a resource" > "Template deployment (deploy using custom templates)"
3. Click "Build your own template in the editor"
4. Copy and paste the contents of `webapp-deployment.json`
5. Save and configure the parameters
6. Deploy

## Important Notes

### Web App
1. **Web App Name**: Must be globally unique across Azure
2. **SKU Selection**: 
   - `F1` (Free) - Limited resources, good for development
   - `B1` (Basic) - Better for production workloads
   - `S1` (Standard) - Includes staging slots and custom domains
   - `P1` (Premium) - High performance with additional features
3. **Runtime Configuration**: Make sure to select the correct runtime for your application

### Storage Account
1. **Storage Account Name**: Must be globally unique, 3-24 characters, lowercase letters and numbers only
2. **Replication Selection**:
   - **LRS** - Lowest cost, single datacenter
   - **GRS** - Geographic redundancy for disaster recovery
   - **ZRS** - Zone redundancy within a region
3. **Security**: HTTPS-only and TLS 1.2 are enforced by default
4. **Access Tiers**: Use Hot for frequently accessed data, Cool for infrequently accessed data

## Post-Deployment

### Web App
After deployment, you can:
1. Access your web app at: `https://{webAppName}.azurewebsites.net`
2. Deploy your application code using:
   - Git deployment
   - Visual Studio
   - Azure DevOps
   - GitHub Actions
   - ZIP deployment

### Storage Account
After deployment, you can:
1. Upload files using Azure Storage Explorer
2. Use the connection string in your applications
3. Configure additional containers or file shares
4. Set up lifecycle management policies

## Outputs

### Web App Template
- `webAppUrl`: The URL of the deployed web application
- `webAppName`: The name of the web app
- `appServicePlanName`: The name of the app service plan
- `applicationInsightsInstrumentationKey`: Application Insights key (if enabled)

### Storage Account Template
- `storageAccountName`: The name of the storage account
- `storageAccountId`: The resource ID of the storage account
- `primaryEndpoints`: Object containing all primary endpoints
- `primaryBlobEndpoint`: The primary blob storage endpoint
- `primaryKey`: The primary access key
- `connectionString`: Complete connection string for applications

## Customization

You can customize this template by:

1. Adding custom app settings in the `appSettings` array
2. Configuring connection strings
3. Adding deployment slots
4. Configuring custom domains and SSL certificates
5. Adding Azure Key Vault integration
