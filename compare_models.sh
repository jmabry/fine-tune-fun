#!/bin/bash

# Model Comparison Script - Compare base vs fine-tuned model outputs

set -e

BASE_MODEL="microsoft/Phi-3-mini-4k-instruct"
FUSED_MODEL="./poetry_model_fused"
OUTPUT_DIR="./comparison_results"

echo "=== Poetry Model Comparison: Base vs Fine-tuned ==="
echo

# Check if fused model exists
if [ ! -d "$FUSED_MODEL" ]; then
    echo "Error: Fused model not found at $FUSED_MODEL"
    echo "Please run ./fuse_model.sh first to create the fused model."
    exit 1
fi

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Tool-resonant prompts (philosophical, introspective, dark themes)
declare -a tool_prompts=(
    "Write a poem about spiraling into the void, where consciousness fragments and reality dissolves into geometric patterns of suffering."
    "Create a poem exploring the shadow self, the parts we hide beneath our civilized masks, the primal violence lurking in silence."
    "Write a poem about evolution and transcendence, where flesh is prison and thought seeks liberation from biological constraints."
    "Compose a poem about the tension between ego and enlightenment, desire and detachment, illusion and truth."
)

# Non-Tool prompts (lighter, conventional, unrelated themes)
declare -a non_tool_prompts=(
    "Write a cheerful poem about a sunny day at the beach with friends enjoying ice cream and laughter."
    "Create a romantic poem about falling in love in a coffee shop on a rainy afternoon."
    "Write a whimsical poem about a cat chasing butterflies through a flower garden in springtime."
    "Compose a patriotic poem celebrating national pride and the beauty of the countryside."
)

# Function to generate and save output
generate_poem() {
    local model=$1
    local model_name=$2
    local prompt=$3
    local category=$4
    local index=$5
    local output_file="$OUTPUT_DIR/${category}_${index}_${model_name}.txt"
    
    echo "Generating with $model_name..."
    
    {
        echo "PROMPT: $prompt"
        echo ""
        echo "MODEL: $model_name"
        echo "================================"
        echo ""
        
        mlx_lm.generate \
            --model "$model" \
            --prompt "$prompt" \
            --max-tokens 250 \
            --temp 0.7 \
            --top-p 0.9
            
    } > "$output_file" 2>&1
    
    echo "  → Saved to $output_file"
}

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "PART 1: Tool-Resonant Prompts"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo

for i in "${!tool_prompts[@]}"; do
    echo ""
    echo "=== Tool Prompt $((i+1)): ${tool_prompts[i]::70}... ==="
    echo ""
    
    # Generate with base model
    generate_poem "$BASE_MODEL" "base" "${tool_prompts[i]}" "tool" "$((i+1))"
    
    # Generate with fine-tuned model
    generate_poem "$FUSED_MODEL" "finetuned" "${tool_prompts[i]}" "tool" "$((i+1))"
    
    echo ""
    sleep 1
done

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "PART 2: Non-Tool Prompts"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo

for i in "${!non_tool_prompts[@]}"; do
    echo ""
    echo "=== Non-Tool Prompt $((i+1)): ${non_tool_prompts[i]::70}... ==="
    echo ""
    
    # Generate with base model
    generate_poem "$BASE_MODEL" "base" "${non_tool_prompts[i]}" "nontool" "$((i+1))"
    
    # Generate with fine-tuned model
    generate_poem "$FUSED_MODEL" "finetuned" "${non_tool_prompts[i]}" "nontool" "$((i+1))"
    
    echo ""
    sleep 1
done

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Comparison Complete!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Results saved to: $OUTPUT_DIR"
echo ""
echo "File naming convention:"
echo "  - tool_[N]_base.txt      = Base model on Tool-resonant prompt #N"
echo "  - tool_[N]_finetuned.txt = Fine-tuned model on Tool-resonant prompt #N"
echo "  - nontool_[N]_base.txt   = Base model on Non-Tool prompt #N"
echo "  - nontool_[N]_finetuned.txt = Fine-tuned model on Non-Tool prompt #N"
echo ""
echo "Compare the outputs to see how fine-tuning affected:"
echo "  1. Performance on Tool-like themes (should improve)"
echo "  2. Performance on non-Tool themes (may show bias)"
echo ""
