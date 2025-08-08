# Azure Web App Deployment Script with Storage Mount
# This script deploys the ARM template for Azure Web App with optional storage mounting

param(
    [Parameter(Mandatory=$true)]
    [string]$ResourceGroupName,
    
    [Parameter(Mandatory=$true)]
    [string]$WebAppName,
    
    [Parameter(Mandatory=$false)]
    [string]$Location = "East US",
    
    [Parameter(Mandatory=$false)]
    [string]$Sku = "B1",
    
    [Parameter(Mandatory=$false)]
    [string]$Runtime = "DOTNETCORE|8.0",
    
    [Parameter(Mandatory=$false)]
    [bool]$EnableStorageMount = $true,
    
    [Parameter(Mandatory=$false)]
    [string]$StorageAccountName = "balatestsa123",
    
    [Parameter(Mandatory=$false)]
    [string]$StorageAccountResourceGroup = "",
    
    [Parameter(Mandatory=$false)]
    [string]$ContainerName = "libraries",
    
    [Parameter(Mandatory=$false)]
    [string]$MountPath = "/libraries"
)

# Set error action preference
$ErrorActionPreference = "Stop"

# Use current resource group for storage if not specified
if ([string]::IsNullOrEmpty($StorageAccountResourceGroup)) {
    $StorageAccountResourceGroup = $ResourceGroupName
}

Write-Host "Starting Azure Web App deployment with storage mount..." -ForegroundColor Green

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

# Validate storage account exists if storage mount is enabled
if ($EnableStorageMount) {
    try {
        Write-Host "Validating storage account: $StorageAccountName" -ForegroundColor Yellow
        $storageAccount = Get-AzStorageAccount -ResourceGroupName $StorageAccountResourceGroup -Name $StorageAccountName -ErrorAction Stop
        Write-Host "Storage account validated successfully" -ForegroundColor Green
    }
    catch {
        Write-Error "Storage account '$StorageAccountName' not found in resource group '$StorageAccountResourceGroup'. Please ensure it exists before proceeding."
        exit 1
    }
}

# Prepare deployment parameters
$templateParameters = @{
    webAppName = $WebAppName
    appServicePlanName = "$WebAppName-plan"
    location = $Location
    sku = $Sku
    runtime = $Runtime
    enableApplicationInsights = $true
    applicationInsightsName = "$WebAppName-insights"
    enableHttpsOnly = $true
    ftpsState = "Disabled"
    enableStorageMount = $EnableStorageMount
    storageAccountName = $StorageAccountName
    storageAccountResourceGroup = $StorageAccountResourceGroup
    containerName = $ContainerName
    mountPath = $MountPath
    mountName = "libraries-mount"
}

# Deploy the ARM template
try {
    Write-Host "Deploying Web App ARM template in incremental mode..." -ForegroundColor Yellow
    $deployment = New-AzResourceGroupDeployment `
        -ResourceGroupName $ResourceGroupName `
        -TemplateFile "webapp-deployment.json" `
        -TemplateParameterObject $templateParameters `
        -Mode Incremental `
        -Verbose
    
    if ($deployment.ProvisioningState -eq "Succeeded") {
        Write-Host "Deployment completed successfully!" -ForegroundColor Green
        Write-Host "Web App URL: $($deployment.Outputs.webAppUrl.Value)" -ForegroundColor Cyan
        Write-Host "Web App Name: $($deployment.Outputs.webAppName.Value)" -ForegroundColor Cyan
        Write-Host "App Service Plan: $($deployment.Outputs.appServicePlanName.Value)" -ForegroundColor Cyan
        
        Write-Host "`nWeb App Details:" -ForegroundColor Yellow
        Write-Host "- SKU: $Sku" -ForegroundColor White
        Write-Host "- Runtime: $Runtime" -ForegroundColor White
        Write-Host "- HTTPS Only: True" -ForegroundColor White
        Write-Host "- Application Insights: Enabled" -ForegroundColor White
        
        if ($EnableStorageMount) {
            Write-Host "`nStorage Mount Details:" -ForegroundColor Yellow
            Write-Host "- Storage Account: $StorageAccountName" -ForegroundColor White
            Write-Host "- Container: $ContainerName" -ForegroundColor White
            Write-Host "- Mount Path: $MountPath" -ForegroundColor White
            Write-Host "- Status: Configured" -ForegroundColor Green
        }
    } else {
        Write-Error "Deployment failed with state: $($deployment.ProvisioningState)"
    }
}
catch {
    Write-Error "Deployment failed: $_"
    exit 1
}

Write-Host "Web App deployment process completed!" -ForegroundColor Green
