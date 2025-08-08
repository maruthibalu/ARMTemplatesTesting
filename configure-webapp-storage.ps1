# Configure Web App Storage Mount Script
# This script adds storage account path mapping to an existing Azure Web App

param(
    [Parameter(Mandatory=$true)]
    [string]$ResourceGroupName,
    
    [Parameter(Mandatory=$true)]
    [string]$WebAppName,
    
    [Parameter(Mandatory=$true)]
    [string]$StorageAccountName,
    
    [Parameter(Mandatory=$false)]
    [string]$ContainerName = "libraries",
    
    [Parameter(Mandatory=$false)]
    [string]$MountPath = "/libraries",
    
    [Parameter(Mandatory=$false)]
    [string]$MountName = "libraries-mount"
)

# Set error action preference
$ErrorActionPreference = "Stop"

Write-Host "Starting Web App Storage Mount configuration..." -ForegroundColor Green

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

# Get storage account key
try {
    Write-Host "Retrieving storage account key..." -ForegroundColor Yellow
    $storageAccount = Get-AzStorageAccount -ResourceGroupName $ResourceGroupName -Name $StorageAccountName -ErrorAction Stop
    $storageKey = (Get-AzStorageAccountKey -ResourceGroupName $ResourceGroupName -Name $StorageAccountName)[0].Value
    Write-Host "Storage account key retrieved successfully" -ForegroundColor Green
}
catch {
    Write-Error "Failed to retrieve storage account key: $_"
    Write-Host "Make sure the storage account '$StorageAccountName' exists in resource group '$ResourceGroupName'" -ForegroundColor Red
    exit 1
}

# Check if web app exists
try {
    Write-Host "Checking if web app exists..." -ForegroundColor Yellow
    $webApp = Get-AzWebApp -ResourceGroupName $ResourceGroupName -Name $WebAppName -ErrorAction Stop
    Write-Host "Web app '$WebAppName' found" -ForegroundColor Green
}
catch {
    Write-Error "Web app '$WebAppName' not found in resource group '$ResourceGroupName': $_"
    exit 1
}

# Configure storage mount
try {
    Write-Host "Configuring storage mount..." -ForegroundColor Yellow
    
    # Create storage mount configuration
    $storageMount = @{
        $MountName = @{
            type = "AzureBlob"
            accountName = $StorageAccountName
            shareName = $ContainerName
            accessKey = $storageKey
            mountPath = $MountPath
        }
    }
    
    # Apply storage mount to web app
    Set-AzWebApp -ResourceGroupName $ResourceGroupName -Name $WebAppName -AzureStorageAccounts $storageMount
    
    Write-Host "Storage mount configured successfully!" -ForegroundColor Green
    Write-Host "`nStorage Mount Details:" -ForegroundColor Yellow
    Write-Host "- Mount Name: $MountName" -ForegroundColor White
    Write-Host "- Storage Account: $StorageAccountName" -ForegroundColor White
    Write-Host "- Container: $ContainerName" -ForegroundColor White
    Write-Host "- Mount Path: $MountPath" -ForegroundColor White
    Write-Host "- Web App: $WebAppName" -ForegroundColor White
    
    Write-Host "`nThe storage container is now accessible at '$MountPath' within your web app!" -ForegroundColor Cyan
}
catch {
    Write-Error "Failed to configure storage mount: $_"
    exit 1
}

Write-Host "Web App Storage Mount configuration completed!" -ForegroundColor Green
