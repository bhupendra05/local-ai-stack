#!/usr/bin/env bash
# local-ai-stack setup script
# Pulls recommended models after stack starts

set -e

OLLAMA_URL="http://localhost:${OLLAMA_PORT:-11434}"
MODELS=("llama3.2" "nomic-embed-text")

echo "🤖 local-ai-stack setup"
echo "━━━━━━━━━━━━━━━━━━━━━━━"

# Check Docker
if ! command -v docker &>/dev/null; then
    echo "❌ Docker not found. Install from https://docs.docker.com/get-docker/"
    exit 1
fi

# Check .env
if [ ! -f .env ]; then
    echo "📋 Creating .env from .env.example..."
    cp .env.example .env
    echo "   Edit .env to customise ports and secrets, then re-run this script."
fi

# Start stack
echo ""
echo "🚀 Starting services..."
docker compose up -d

# Wait for Ollama to be healthy
echo ""
echo "⏳ Waiting for Ollama to be ready..."
MAX_WAIT=60
ELAPSED=0
until curl -sf "$OLLAMA_URL/api/tags" > /dev/null 2>&1; do
    sleep 2
    ELAPSED=$((ELAPSED + 2))
    if [ $ELAPSED -ge $MAX_WAIT ]; then
        echo "❌ Ollama did not start within ${MAX_WAIT}s. Check logs: docker compose logs ollama"
        exit 1
    fi
    printf "."
done
echo " ready!"

# Pull models
echo ""
for MODEL in "${MODELS[@]}"; do
    echo "📥 Pulling model: $MODEL"
    curl -s -X POST "$OLLAMA_URL/api/pull" \
        -H "Content-Type: application/json" \
        -d "{\"name\": \"$MODEL\", \"stream\": false}" | \
        python3 -c "import sys,json; d=json.load(sys.stdin); print(' ✓', d.get('status','done'))" \
        || echo "   (pull may take a while for large models)"
done

# Print access info
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ local-ai-stack is running!"
echo ""
echo "  Open WebUI (chat):  http://localhost:${WEBUI_PORT:-3000}"
echo "  Ollama API:         http://localhost:${OLLAMA_PORT:-11434}"
echo "  LiteLLM proxy:      http://localhost:${LITELLM_PORT:-4000}"
echo "  Qdrant dashboard:   http://localhost:${QDRANT_PORT:-6333}/dashboard"
echo "  SearXNG search:     http://localhost:${SEARXNG_PORT:-8080}"
echo ""
echo "  Pull more models:   docker exec local-ai-ollama ollama pull <model>"
echo "  Stop:               docker compose down"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
