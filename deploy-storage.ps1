# Azure Storage Account Deployment Script
# This script deploys the ARM template for Azure Storage Account

param(
    [Parameter(Mandatory=$true)]
    [string]$ResourceGroupName,
    
    [Parameter(Mandatory=$true)]
    [string]$StorageAccountName,
    
    [Parameter(Mandatory=$false)]
    [string]$Location = "East US",
    
    [Parameter(Mandatory=$false)]
    [string]$StorageAccountType = "Standard_LRS",
    
    [Parameter(Mandatory=$false)]
    [string]$StorageAccountKind = "StorageV2",
    
    [Parameter(Mandatory=$false)]
    [string]$AccessTier = "Hot",
    
    [Parameter(Mandatory=$false)]
    [bool]$EnableHttpsTrafficOnly = $true,
    
    [Parameter(Mandatory=$false)]
    [bool]$CreateBlobContainer = $true,
    
    [Parameter(Mandatory=$false)]
    [string]$BlobContainerName = "libraries"
)

# Set error action preference
$ErrorActionPreference = "Stop"

Write-Host "Starting Azure Storage Account deployment..." -ForegroundColor Green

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
$templateParameters = @{
    storageAccountName = $StorageAccountName
    location = $Location
    storageAccountType = $StorageAccountType
    storageAccountKind = $StorageAccountKind
    accessTier = $AccessTier
    enableHttpsTrafficOnly = $EnableHttpsTrafficOnly
    createBlobContainer = $CreateBlobContainer
    blobContainerName = $BlobContainerName
}

# Deploy the ARM template
try {
    Write-Host "Deploying Storage Account ARM template in incremental mode..." -ForegroundColor Yellow
    $deployment = New-AzResourceGroupDeployment `
        -ResourceGroupName $ResourceGroupName `
        -TemplateFile "storage-account-deployment.json" `
        -TemplateParameterObject $templateParameters `
        -Mode Incremental `
        -Verbose
    
    if ($deployment.ProvisioningState -eq "Succeeded") {
        Write-Host "Deployment completed successfully!" -ForegroundColor Green
        Write-Host "Storage Account Name: $($deployment.Outputs.storageAccountName.Value)" -ForegroundColor Cyan
        Write-Host "Primary Blob Endpoint: $($deployment.Outputs.primaryBlobEndpoint.Value)" -ForegroundColor Cyan
        Write-Host "Connection String: $($deployment.Outputs.connectionString.Value)" -ForegroundColor Cyan
        
        Write-Host "`nStorage Account Details:" -ForegroundColor Yellow
        Write-Host "- Account Type: $StorageAccountType" -ForegroundColor White
        Write-Host "- Account Kind: $StorageAccountKind" -ForegroundColor White
        Write-Host "- Access Tier: $AccessTier" -ForegroundColor White
        Write-Host "- HTTPS Only: $EnableHttpsTrafficOnly" -ForegroundColor White
        if ($CreateBlobContainer) {
            Write-Host "- Blob Container: $BlobContainerName" -ForegroundColor White
        }
    } else {
        Write-Error "Deployment failed with state: $($deployment.ProvisioningState)"
    }
}
catch {
    Write-Error "Deployment failed: $_"
    exit 1
}

Write-Host "Storage Account deployment process completed!" -ForegroundColor Green
