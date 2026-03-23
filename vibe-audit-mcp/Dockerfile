# Use the official Python image
FROM python:3.11-slim

# Install system dependencies (git for cloning repos, whois for domain lookups)
RUN apt-get update && apt-get install -y \
    git \
    whois \
    && rm -rf /var/lib/apt/lists/*

# Set the working directory to the top-level repo folder
# because vibe-audit-mcp imports from vibe-audit-backend
WORKDIR /app

# Copy the backend code first (shared dependency)
COPY vibe-audit-backend /app/vibe-audit-backend

# Copy the MCP server code
COPY vibe-audit-mcp /app/vibe-audit-mcp

# Setup the python environment. We install dependencies for both the backend and the MCP server.
# The backend contains all the scanner modules.
RUN pip install --no-cache-dir -r /app/vibe-audit-backend/requirements.txt
RUN pip install --no-cache-dir -r /app/vibe-audit-mcp/requirements.txt

# The MCP Server requires the `mcp` pip package and `uvicorn` for SSE.
RUN pip install --no-cache-dir "mcp>=1.3.0" uvicorn fastapi

# Expose the port the app runs on
EXPOSE 8000

# Set working directory to vibe-audit-mcp for the prompt to start
WORKDIR /app/vibe-audit-mcp

# Command to run the SSE server using Uvicorn
CMD ["uvicorn", "server_sse:app", "--host", "0.0.0.0", "--port", "8000"]
