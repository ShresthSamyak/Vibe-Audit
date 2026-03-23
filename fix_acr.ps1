$ErrorActionPreference = "Stop"
$AZ = "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd"
$RG = "vibe-audit-rg-korea"
$ACR = "vibeauditmcpacrkorea"
$APP = "vibe-audit-mcp-app-korea"

Write-Host "Enabling Admin User on ACR..."
& $AZ acr update -n $ACR --admin-enabled true | Out-Null

Write-Host "Retrieving ACR Password..."
$PASSWORD = (& $AZ acr credential show --name $ACR --query "passwords[0].value" -o tsv)

Write-Host "Configuring Web App Registry Credentials..."
& $AZ webapp config container set --name $APP --resource-group $RG `
    --docker-custom-image-name "$ACR.azurecr.io/vibe-audit-mcp:latest" `
    --docker-registry-server-url "https://$ACR.azurecr.io" `
    --docker-registry-server-user $ACR `
    --docker-registry-server-password $PASSWORD | Out-Null

Write-Host "Restarting Web App..."
& $AZ webapp restart --name $APP --resource-group $RG

Write-Host "Done!"
