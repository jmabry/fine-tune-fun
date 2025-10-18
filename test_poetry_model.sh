#!/bin/bash

# Poetry Model Testing and Evaluation Script

set -e

MODEL="microsoft/Phi-3-mini-4k-instruct"
ADAPTER_PATH="./poetry_adapter"

echo "=== Poetry Model Testing ==="

# Check if adapter exists
if [ ! -d "$ADAPTER_PATH" ]; then
    echo "Error: Adapter not found at $ADAPTER_PATH"
    echo "Please run the fine-tuning script first."
    exit 1
fi

# Test prompts inspired by your training data
declare -a test_prompts=(
    "Write a poem about existential despair and the search for meaning, using imagery of isolation and cosmic indifference."
    "Create a poem exploring themes of personal anguish and moral conflict, using metaphors of violence and love."
    "Write a poem about transformation and the tension between paralysis and perseverance."
    "Generate a poem about intense emotional connection and vulnerability amidst personal change."
    "Create a satirical poem critiquing authenticity and selling out in artistic culture."
    "Write a poem about a dream involving vast landscapes and voices of impending doom."
    "Compose a poem about boredom, emotional numbness, and the desperate search for feeling."
)

echo "Testing fine-tuned poetry model with various prompts..."
echo

for i in "${!test_prompts[@]}"; do
    echo "=== Test $((i+1)): ${test_prompts[i]::60}... ==="
    
    mlx_lm.generate \
        --model "$MODEL" \
        --adapter-path "$ADAPTER_PATH" \
        --prompt "${test_prompts[i]}" \
        --max-tokens 250 \
        --temp 0.7 \
        --top-p 0.9
    
    echo
    echo "---"
    echo
    
    # Add a small delay to prevent overwhelming the system
    sleep 2
done

echo "=== Evaluation Complete ==="
echo
echo "To run your own tests:"
echo "mlx_lm.generate --model $MODEL --adapter-path $ADAPTER_PATH --prompt \"Your prompt here\" --max-tokens 200"