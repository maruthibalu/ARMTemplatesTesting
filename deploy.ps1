# Azure Web App and Storage Account Deployment Script
# This script deploys ARM templates for Azure Web App and Storage Account

param(
    [Parameter(Mandatory=$true)]
    [string]$ResourceGroupName,
    
    [Parameter(Mandatory=$false)]
    [string]$WebAppName,
    
    [Parameter(Mandatory=$false)]
    [string]$StorageAccountName,
    
    [Parameter(Mandatory=$false)]
    [string]$Location = "East US",
    
    [Parameter(Mandatory=$false)]
    [string]$Sku = "B1",
    
    [Parameter(Mandatory=$false)]
    [string]$Runtime = "DOTNETCORE|8.0",
    
    [Parameter(Mandatory=$false)]
    [bool]$EnableApplicationInsights = $true,
    
    [Parameter(Mandatory=$false)]
    [string]$StorageAccountType = "Standard_LRS",
    
    [Parameter(Mandatory=$false)]
    [switch]$DeployWebApp,
    
    [Parameter(Mandatory=$false)]
    [switch]$DeployStorageAccount,
    
    [Parameter(Mandatory=$false)]
    [switch]$DeployBoth
)

# Set error action preference
$ErrorActionPreference = "Stop"

# Validate parameters
if (-not $DeployWebApp -and -not $DeployStorageAccount -and -not $DeployBoth) {
    Write-Error "Please specify what to deploy: -DeployWebApp, -DeployStorageAccount, or -DeployBoth"
    exit 1
}

if (($DeployWebApp -or $DeployBoth) -and -not $WebAppName) {
    Write-Error "WebAppName is required when deploying web app"
    exit 1
}

if (($DeployStorageAccount -or $DeployBoth) -and -not $StorageAccountName) {
    Write-Error "StorageAccountName is required when deploying storage account"
    exit 1
}

Write-Host "Starting Azure deployment..." -ForegroundColor Green

# Check if logged in to Azure
try {
    $context = Get-AzContext
    if (!$context) {
        Write-Host "Please login to Azure first..." -ForegroundColor Yellow
        Connect-AzAccount
    }
    Write-Host "Connected to Azure subscription: $($context.Subscription.Name)" -ForegroundColor Green
}
catch {
    Write-Host "Please login to Azure first..." -ForegroundColor Yellow
    Connect-AzAccount
}

# Create resource group if it doesn't exist
try {
    $rg = Get-AzResourceGroup -Name $ResourceGroupName -ErrorAction SilentlyContinue
    if (!$rg) {
        Write-Host "Creating resource group: $ResourceGroupName" -ForegroundColor Yellow
        New-AzResourceGroup -Name $ResourceGroupName -Location $Location
        Write-Host "Resource group created successfully" -ForegroundColor Green
    } else {
        Write-Host "Using existing resource group: $ResourceGroupName" -ForegroundColor Green
    }
}
catch {
    Write-Error "Failed to create resource group: $_"
    exit 1
}

# Prepare deployment parameters
$webAppTemplateParameters = @{
    webAppName = $WebAppName
    location = $Location
    sku = $Sku
    runtime = $Runtime
    enableApplicationInsights = $EnableApplicationInsights
}

$storageTemplateParameters = @{
    storageAccountName = $StorageAccountName
    location = $Location
    storageAccountType = $StorageAccountType
}

# Deploy Web App ARM template
if ($DeployWebApp -or $DeployBoth) {
    try {
        Write-Host "Deploying Web App ARM template..." -ForegroundColor Yellow
        $webAppDeployment = New-AzResourceGroupDeployment `
            -ResourceGroupName $ResourceGroupName `
            -TemplateFile "webapp-deployment.json" `
            -TemplateParameterObject $webAppTemplateParameters `
            -Verbose
        
        if ($webAppDeployment.ProvisioningState -eq "Succeeded") {
            Write-Host "Web App deployment completed successfully!" -ForegroundColor Green
            Write-Host "Web App URL: $($webAppDeployment.Outputs.webAppUrl.Value)" -ForegroundColor Cyan
            
            if ($EnableApplicationInsights) {
                Write-Host "Application Insights Key: $($webAppDeployment.Outputs.applicationInsightsInstrumentationKey.Value)" -ForegroundColor Cyan
            }
        } else {
            Write-Error "Web App deployment failed with state: $($webAppDeployment.ProvisioningState)"
        }
    }
    catch {
        Write-Error "Web App deployment failed: $_"
        exit 1
    }
}

# Deploy Storage Account ARM template
if ($DeployStorageAccount -or $DeployBoth) {
    try {
        Write-Host "Deploying Storage Account ARM template..." -ForegroundColor Yellow
        $storageDeployment = New-AzResourceGroupDeployment `
            -ResourceGroupName $ResourceGroupName `
            -TemplateFile "storage-account-deployment.json" `
            -TemplateParameterObject $storageTemplateParameters `
            -Verbose
        
        if ($storageDeployment.ProvisioningState -eq "Succeeded") {
            Write-Host "Storage Account deployment completed successfully!" -ForegroundColor Green
            Write-Host "Storage Account Name: $($storageDeployment.Outputs.storageAccountName.Value)" -ForegroundColor Cyan
            Write-Host "Primary Blob Endpoint: $($storageDeployment.Outputs.primaryBlobEndpoint.Value)" -ForegroundColor Cyan
            Write-Host "Connection String: $($storageDeployment.Outputs.connectionString.Value)" -ForegroundColor Cyan
        } else {
            Write-Error "Storage Account deployment failed with state: $($storageDeployment.ProvisioningState)"
        }
    }
    catch {
        Write-Error "Storage Account deployment failed: $_"
        exit 1
    }
}

Write-Host "Deployment process completed!" -ForegroundColor Green
