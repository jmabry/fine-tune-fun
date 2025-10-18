#!/bin/bash

# Simple wrapper script to count tokens in my_poems.txt
# Usage: ./count_tokens.sh [method]

POEMS_FILE="../data/my_poems.txt"

# Check if poems file exists
if [[ ! -f "$POEMS_FILE" ]]; then
    echo "❌ Error: Poems file not found at $POEMS_FILE"
    exit 1
fi

# Use the method argument if provided, otherwise default to 'all'
METHOD="${1:-all}"

echo "🎭 Counting tokens in your poems..."
echo ""

# Run the Python token counter
python3 ./count_tokens.py "$POEMS_FILE" --method "$METHOD"

echo ""
echo "🤖 Checking Ollama model details..."
echo ""

# Check if Ollama is available and show model details
if command -v ollama &> /dev/null; then
    echo "📋 Available Ollama models:"
    ollama list
    echo ""
    
    # Show details for the mistral model if it exists
    if ollama list | grep -q "mistral"; then
        echo "🔍 Mistral model details:"
        ollama show mistral
    else
        echo "⚠️  Mistral model not found. Run 'ollama pull mistral' to download it."
    fi
else
    echo "❌ Ollama not found. Please install Ollama to use model features."
fi

echo ""
echo "✅ Token counting complete!"