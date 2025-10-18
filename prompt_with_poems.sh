#!/bin/bash

# Script to prompt Ollama's Mistral model with poems as input
# Usage: ./prompt_with_poems.sh [custom_prompt]

# Set the model name
MODEL="mistral:instruct"

# Path to the poems file
POEMS_FILE="./data/my_poems.txt"

# Check if poems file exists
if [[ ! -f "$POEMS_FILE" ]]; then
    echo "Error: Poems file not found at $POEMS_FILE"
    echo "Please ensure the file exists in the data directory."
    exit 1
fi

# Check if Ollama is running
if ! command -v ollama &> /dev/null; then
    echo "Error: Ollama command not found. Please make sure Ollama is installed and in your PATH."
    exit 1
fi

# Check if the model is available
if ! ollama list | grep -q "$MODEL"; then
    echo "Warning: $MODEL model not found in Ollama. Attempting to pull..."
    ollama pull "$MODEL"
    if [[ $? -ne 0 ]]; then
        echo "Error: Failed to pull $MODEL model."
        exit 1
    fi
fi

# Read the poems content
POEMS_CONTENT=$(cat "$POEMS_FILE")

# Default prompt if none provided
DEFAULT_PROMPT="Analyze these poems Output in JSON format.
JSON with keys: title, prompt, poem_content. Example {\"title\": \"schism\", \"prompt\": \"write a poem about a schism\", \"poem_content\": \"[exact poem contents from source]\"}"

# Use custom prompt if provided, otherwise use default
PROMPT="${1:-$DEFAULT_PROMPT}"

# Create the full prompt with poems content (prompt at the end)
FULL_PROMPT="Here are the poems:

$POEMS_CONTENT

$PROMPT"

# Generate output filename with timestamp
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
OUTPUT_FILE="./data/mistral_output_${TIMESTAMP}.txt"

echo "🎭 Prompting Mistral with your poems..."
echo "📝 Prompt: $PROMPT"
echo "📄 Using poems from: $POEMS_FILE"
echo "🤖 Model: $MODEL"
echo "💾 Output will be saved to: $OUTPUT_FILE"
echo ""
echo "🔄 Processing... (this may take a moment)"
echo "=" | tr '=' '=' | head -c 50; echo ""

# Send the prompt to Ollama and save output to file
echo "Timestamp: $(date)" > "$OUTPUT_FILE"
echo "Model: $MODEL" >> "$OUTPUT_FILE"
echo "Prompt: $PROMPT" >> "$OUTPUT_FILE"
echo "Input file: $POEMS_FILE" >> "$OUTPUT_FILE"
echo "" >> "$OUTPUT_FILE"
echo "=== MISTRAL OUTPUT ===" >> "$OUTPUT_FILE"
echo "" >> "$OUTPUT_FILE"

ollama run "$MODEL" "$FULL_PROMPT" | tee -a "$OUTPUT_FILE"

echo ""
echo "=" | tr '=' '=' | head -c 50; echo ""
echo "✅ Done! Mistral has finished analyzing your poems."
echo "📁 Output saved to: $OUTPUT_FILE"