# local-ai-stack

> Run a complete local AI setup in one command — ChatGPT-like UI, OpenAI-compatible API, vector database, private web search. No cloud, no API costs, 100% private.

![Docker](https://img.shields.io/badge/docker-compose-blue) ![License](https://img.shields.io/badge/license-MIT-green) ![Stars](https://img.shields.io/github/stars/bhupendra05/local-ai-stack?style=social)

```bash
git clone https://github.com/bhupendra05/local-ai-stack
cd local-ai-stack
./scripts/setup.sh
```

That's it. Open http://localhost:3000 and start chatting.

---

## What's Included

| Service | Port | Purpose |
|---------|------|---------|
| [Ollama](https://ollama.com) | 11434 | LLM runtime — run Llama, Mistral, Phi, CodeLlama locally |
| [Open WebUI](https://github.com/open-webui/open-webui) | 3000 | ChatGPT-like chat interface |
| [LiteLLM](https://litellm.ai) | 4000 | OpenAI-compatible API proxy for all models |
| [Qdrant](https://qdrant.tech) | 6333 | Vector database for RAG applications |
| [SearXNG](https://searxng.org) | 8080 | Private web search (no Google API key needed) |

## Requirements

- Docker + Docker Compose v2
- 8GB RAM minimum (16GB recommended)
- 20GB free disk for models

## Quick Start

```bash
# Clone and start everything
git clone https://github.com/bhupendra05/local-ai-stack
cd local-ai-stack
./scripts/setup.sh
```

The setup script will:
1. Create `.env` from `.env.example`
2. Start all services
3. Pull `llama3.2` and `nomic-embed-text` models automatically

## Manual Start

```bash
cp .env.example .env
docker compose up -d

# Pull models manually
docker exec local-ai-ollama ollama pull llama3.2
docker exec local-ai-ollama ollama pull mistral
```

## Pull Model Presets

```bash
# Minimal (just llama3.2)
./scripts/pull_models.sh minimal

# Recommended (llama3.2 + mistral + embeddings)
./scripts/pull_models.sh recommended

# Coding models
./scripts/pull_models.sh coding

# Full suite
./scripts/pull_models.sh full
```

## Use with OpenAI SDK (drop-in replacement)

LiteLLM exposes an OpenAI-compatible API on port 4000. Any app that uses the OpenAI SDK works without modification:

```python
from openai import OpenAI

client = OpenAI(
    base_url="http://localhost:4000",
    api_key="sk-local-ai-master",   # from .env LITELLM_MASTER_KEY
)

response = client.chat.completions.create(
    model="llama3.2",          # or "gpt-3.5-turbo" → maps to llama3.2
    messages=[{"role": "user", "content": "Hello!"}]
)
```

## Use Qdrant for RAG

```python
from qdrant_client import QdrantClient

client = QdrantClient(host="localhost", port=6333)
# Create collections, insert vectors, search — all local
```

## GPU Support (NVIDIA)

Uncomment the `deploy` section in `docker-compose.yml` under the `ollama` service:

```yaml
deploy:
  resources:
    reservations:
      devices:
        - driver: nvidia
          count: all
          capabilities: [gpu]
```

Then restart: `docker compose up -d`

## Customise Ports

Edit `.env`:
```env
WEBUI_PORT=3001
OLLAMA_PORT=11435
LITELLM_PORT=4001
```

## Service URLs

| Service | URL |
|---------|-----|
| Chat UI | http://localhost:3000 |
| Ollama API | http://localhost:11434 |
| LiteLLM API | http://localhost:4000 |
| Qdrant Dashboard | http://localhost:6333/dashboard |
| SearXNG | http://localhost:8080 |

## Stop / Reset

```bash
# Stop services (keep data)
docker compose down

# Stop and delete all data (clean slate)
docker compose down -v
```

## Screenshots

![local-ai-stack running](docs/demo.png)

## License

MIT © bhupendra05
