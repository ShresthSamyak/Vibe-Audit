# Deploying Vibe-Audit MCP Server to Azure

This guide explains how to deploy the Vibe-Audit MCP server to Azure. Since the server interacts with local and external dependencies (`git` and `whois`), packaging it as a Docker container is the recommended approach.

We provide instructions for deploying to **Azure App Service for Containers** (a fully managed PaaS).

## Prerequisites
- Docker Desktop installed locally
- [Azure CLI `az` installed](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli)
- An active Azure Subscription

## 1. Build and Test the Docker Image Locally

Navigate to the root of the `Vibe-Audit` repository (the folder that contains both `vibe-audit-backend` and `vibe-audit-mcp`).

```bash
docker build -t vibe-audit-mcp -f vibe-audit-mcp/Dockerfile .
```

Test it locally before pushing:
```bash
docker run -p 8000:8000 vibe-audit-mcp
```
The SSE endpoint will be available at `http://localhost:8000/sse`.

## 2. Push Image to Azure Container Registry (ACR) or Docker Hub

### Option A: Use Azure Container Registry (ACR)

1. Create a registry (if you don't have one):
   ```bash
   az group create --name vibe-audit-rg --location eastus
   az acr create --resource-group vibe-audit-rg --name myacrname --sku Basic
   ```
2. Log in to ACR:
   ```bash
   az acr login --name myacrname
   ```
3. Tag and push the image:
   ```bash
   docker tag vibe-audit-mcp myacrname.azurecr.io/vibe-audit-mcp:latest
   docker push myacrname.azurecr.io/vibe-audit-mcp:latest
   ```

### Option B: Use Docker Hub
```bash
docker tag vibe-audit-mcp yourusername/vibe-audit-mcp:latest
docker push yourusername/vibe-audit-mcp:latest
```

## 3. Deploy to Azure App Service

We will create a Linux Web App for Containers that scales nicely and is easy to manage.

1. Ensure the Resource Group and App Service Plan exist.
   ```bash
   # Create a Linux app service plan
   az appservice plan create --name vibe-audit-plan --resource-group vibe-audit-rg --sku B1 --is-linux
   ```

2. Create the Web App.
   *If using ACR:*
   ```bash
   az webapp create --resource-group vibe-audit-rg --plan vibe-audit-plan --name my-vibe-audit-mcp --container-image-name myacrname.azurecr.io/vibe-audit-mcp:latest
   ```
   *If using Docker Hub:*
   ```bash
   az webapp create --resource-group vibe-audit-rg --plan vibe-audit-plan --name my-vibe-audit-mcp --container-image-name yourusername/vibe-audit-mcp:latest
   ```

3. Configure Web App Settings
   Because our Docker container runs on port 8000, we need to instruct Azure App Service to route HTTP traffic correctly.
   ```bash
   az webapp config appsettings set --resource-group vibe-audit-rg --name my-vibe-audit-mcp --settings WEBSITES_PORT=8000
   ```

## 4. Connect to Your MCP Server

Your MCP server is now deployed! 

You can configure any MCP Client (like Cursor, Claude Desktop, or another AI framework) to connect to your remote MCP server via HTTP Server-Sent Events (SSE):

- **Transport**: SSE (Server-Sent Events)
- **URL**: `https://my-vibe-audit-mcp.azurewebsites.net/sse`
