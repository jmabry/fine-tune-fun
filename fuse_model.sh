#!/bin/bash

# Fuse LoRA Adapters with Base Model
# This creates a standalone model by merging the LoRA adapters into the base model

set -e

MODEL="microsoft/Phi-3-mini-4k-instruct"
ADAPTER_PATH="./poetry_adapter"
OUTPUT_PATH="./poetry_model_fused"

echo "=== Fusing LoRA Adapters with Base Model ==="
echo

# Check if adapter exists
if [ ! -d "$ADAPTER_PATH" ]; then
    echo "Error: Adapter not found at $ADAPTER_PATH"
    echo "Please run the fine-tuning script first."
    exit 1
fi

echo "Base model: $MODEL"
echo "Adapter path: $ADAPTER_PATH"
echo "Output path: $OUTPUT_PATH"
echo

# Fuse the adapters with the base model
mlx_lm.fuse \
    --model "$MODEL" \
    --adapter-path "$ADAPTER_PATH" \
    --save-path "$OUTPUT_PATH"

echo
echo "=== Fusion Complete ==="
echo "Fused model saved to: $OUTPUT_PATH"
echo
echo "You can now use this model directly without adapters:"
echo "  mlx_lm.generate --model $OUTPUT_PATH --prompt 'Your prompt here'"
echo
