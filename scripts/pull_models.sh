#!/usr/bin/env bash
# Pull a curated set of models into Ollama
# Usage: ./scripts/pull_models.sh [preset]
# Presets: minimal | recommended | full

set -e
OLLAMA_URL="http://localhost:${OLLAMA_PORT:-11434}"
PRESET="${1:-recommended}"

declare -A PRESETS
PRESETS[minimal]="llama3.2"
PRESETS[recommended]="llama3.2 mistral nomic-embed-text"
PRESETS[full]="llama3.2 llama3.1:8b mistral phi3 codellama nomic-embed-text"
PRESETS[coding]="codellama qwen2.5-coder:7b"
PRESETS[embedding]="nomic-embed-text mxbai-embed-large"

MODELS="${PRESETS[$PRESET]}"
if [ -z "$MODELS" ]; then
    echo "Unknown preset: $PRESET"
    echo "Available: ${!PRESETS[@]}"
    exit 1
fi

echo "📥 Pulling '$PRESET' models: $MODELS"
echo ""
for MODEL in $MODELS; do
    echo "→ $MODEL"
    curl -s -X POST "$OLLAMA_URL/api/pull" \
        -H "Content-Type: application/json" \
        -d "{\"name\": \"$MODEL\"}" | \
        while IFS= read -r line; do
            STATUS=$(echo "$line" | python3 -c "import sys,json; d=json.loads(sys.stdin.read()); print(d.get('status',''))" 2>/dev/null || true)
            if [ -n "$STATUS" ]; then printf "\r  %s          " "$STATUS"; fi
        done
    echo ""
    echo "  ✓ $MODEL done"
done

echo ""
echo "✅ All models pulled."
