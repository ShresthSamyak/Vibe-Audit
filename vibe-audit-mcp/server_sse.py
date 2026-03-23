import uvicorn
from fastapi import FastAPI
from mcp.server.sse import SseServerTransport
from starlette.requests import Request
from starlette.middleware.cors import CORSMiddleware

# Import the existing server instance
from server import server as mcp_server

app = FastAPI(title="Vibe-Audit MCP Server (SSE)")

# Add CORS middleware to allow cross-origin requests from AI clients
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Initialize the SSE transport and provide the endpoint where clients should post messages
sse = SseServerTransport("/messages")

@app.get("/sse")
async def handle_sse(request: Request):
    """
    Endpoint for MCP clients to establish an SSE connection.
    The client will listen here for events from the server.
    """
    async with sse.connect_sse(
        request.scope, request.receive, request._send
    ) as streams:
        await mcp_server.run(
            streams[0], streams[1], mcp_server.create_initialization_options()
        )

@app.post("/messages")
async def handle_messages(request: Request):
    """
    Endpoint for MCP clients to send JSON-RPC messages to the server.
    """
    await sse.handle_post_message(request.scope, request.receive, request._send)

if __name__ == "__main__":
    # Typically run via Docker or `uvicorn server_sse:app --host 0.0.0.0 --port 8000`
    uvicorn.run(app, host="0.0.0.0", port=8000)
