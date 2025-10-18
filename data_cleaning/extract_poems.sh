#!/bin/bash

# Script to prompt Ollama's Mistral model with poems as input in chunks
# Usage: ./extract_poems.sh [custom_prompt]

# Set the model name
MODEL="deepseek-r1"

# Path to the poems file
POEMS_FILE="../data/my_poems.txt"

# Chunk size (number of lines per chunk)
CHUNK_SIZE=20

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

# Default prompt if none provided
DEFAULT_PROMPT="Analyze these poems and output in JSON format.

IMPORTANT INSTRUCTIONS:
- Only analyze COMPLETE poems that have clear titles
- IGNORE any poems that appear to be only partially reproduced or cut off
- Look for poem titles (usually marked with numbers and bullet points like '01 title •' or standalone titles)
- Each complete poem should start with a title and contain the full poem content
- If a chunk contains only partial poem content without a clear beginning title, skip it
- Analyze the themes of the poem and write a prompt that would elicit a similar poem from an AI model
- The output should be a JSON object with the following keys:
    - prompt: A prompt that would generate a similar poem
    - poem_content: The full text of the poem

Output JSON with keys: prompt, poem_content. 
Example: {\"prompt\": \"write a poem about a moral schism leading to anguish\", \"poem_content\": \"[exact complete poem contents from source]\"}"

# Use custom prompt if provided, otherwise use default
PROMPT="${1:-$DEFAULT_PROMPT}"

# Generate output filename with timestamp
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
OUTPUT_DIR="../data/chunked_output_${TIMESTAMP}"
mkdir -p "$OUTPUT_DIR"

echo "🎭 Prompting Mistral with your poems in chunks..."
echo "📝 Prompt: $PROMPT"
echo "📄 Using poems from: $POEMS_FILE"
echo "🤖 Model: $MODEL"
echo "📊 Chunk size: $CHUNK_SIZE lines"
echo "📁 Output directory: $OUTPUT_DIR"
echo ""

# Get total number of lines
TOTAL_LINES=$(wc -l < "$POEMS_FILE")
echo "📋 Total lines in poems file: $TOTAL_LINES"

# Calculate number of chunks
NUM_CHUNKS=$(( (TOTAL_LINES + CHUNK_SIZE - 1) / CHUNK_SIZE ))
echo "🔢 Number of chunks: $NUM_CHUNKS"
echo ""

# Process each chunk
for ((i=1; i<=NUM_CHUNKS; i++)); do
    START_LINE=$(( (i-1) * CHUNK_SIZE + 1 ))
    END_LINE=$(( i * CHUNK_SIZE ))
    
    # Don't exceed total lines
    if [[ $END_LINE -gt $TOTAL_LINES ]]; then
        END_LINE=$TOTAL_LINES
    fi
    
    echo "🔄 Processing chunk $i/$NUM_CHUNKS (lines $START_LINE-$END_LINE)..."
    
    # Extract chunk
    CHUNK_CONTENT=$(sed -n "${START_LINE},${END_LINE}p" "$POEMS_FILE")
    
    # Create the full prompt with chunk content
    FULL_PROMPT="Here is chunk $i/$NUM_CHUNKS of the poems (lines $START_LINE-$END_LINE):

$CHUNK_CONTENT

$PROMPT"
    
    # Output file for this chunk
    CHUNK_OUTPUT_FILE="$OUTPUT_DIR/chunk_${i}_lines_${START_LINE}-${END_LINE}.txt"
    
    # # Save chunk metadata
    # echo "Timestamp: $(date)" > "$CHUNK_OUTPUT_FILE"
    # echo "Model: $MODEL" >> "$CHUNK_OUTPUT_FILE"
    # echo "Chunk: $i/$NUM_CHUNKS" >> "$CHUNK_OUTPUT_FILE"
    # echo "Lines: $START_LINE-$END_LINE" >> "$CHUNK_OUTPUT_FILE"
    # echo "Prompt: $PROMPT" >> "$CHUNK_OUTPUT_FILE"
    # echo "Input file: $POEMS_FILE" >> "$CHUNK_OUTPUT_FILE"
    # echo "" >> "$CHUNK_OUTPUT_FILE"
    # echo "=== CHUNK CONTENT ===" >> "$CHUNK_OUTPUT_FILE"
    # echo "$CHUNK_CONTENT" >> "$CHUNK_OUTPUT_FILE"
    # echo "" >> "$CHUNK_OUTPUT_FILE"
    # echo "=== MISTRAL OUTPUT ===" >> "$CHUNK_OUTPUT_FILE"
    # echo "" >> "$CHUNK_OUTPUT_FILE"
    
    # Send the prompt to Ollama and save output to file
    ollama run "$MODEL" "$FULL_PROMPT" >> "$CHUNK_OUTPUT_FILE"
    
    echo "✅ Chunk $i completed and saved to: $CHUNK_OUTPUT_FILE"
    echo ""
done

echo "=" | tr '=' '=' | head -c 50; echo ""
echo "🎉 All chunks processed successfully!"
echo "📁 All outputs saved in directory: $OUTPUT_DIR"
echo ""
echo "📊 Summary:"
echo "   - Total chunks processed: $NUM_CHUNKS"
echo "   - Lines per chunk: $CHUNK_SIZE"
echo "   - Total lines processed: $TOTAL_LINES"
echo ""
echo "🔍 To view results:"
echo "   ls -la $OUTPUT_DIR"
echo "   cat $OUTPUT_DIR/chunk_*.txt"