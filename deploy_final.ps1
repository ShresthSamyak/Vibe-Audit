$ErrorActionPreference = "Stop"
$AZ = "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd"
$RG = "vibe-audit-rg-korea"
$ACR = "vibeauditmcpacrkorea"
$APP = "vibe-audit-mcp-app-korea"
$PLAN = "vibe-audit-plan-korea"

Write-Host "Logging into ACR..."
& $AZ acr login --name $ACR
if ($LASTEXITCODE -ne 0) { throw "ACR login failed" }

Write-Host "Tagging Image..."
docker tag vibe-audit-mcp "$ACR.azurecr.io/vibe-audit-mcp:latest"

Write-Host "Pushing Image..."
docker push "$ACR.azurecr.io/vibe-audit-mcp:latest"
if ($LASTEXITCODE -ne 0) { throw "Docker push failed" }

Write-Host "Creating App Service Plan..."
& $AZ appservice plan create --name $PLAN --resource-group $RG --sku B1 --is-linux

Write-Host "Creating Web App for Containers..."
& $AZ webapp create --resource-group $RG --plan $PLAN --name $APP --container-image-name "$ACR.azurecr.io/vibe-audit-mcp:latest"

Write-Host "Configuring Web App Port..."
& $AZ webapp config appsettings set --resource-group $RG --name $APP --settings WEBSITES_PORT=8000

Write-Host "Restarting Web App..."
& $AZ webapp restart --resource-group $RG --name $APP

Write-Host "DONE! https://$APP.azurewebsites.net/sse"
