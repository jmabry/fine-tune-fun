#!/bin/bash

# Simple Poetry Fine-tuning Script using YAML config
# For 24GB Mac systems

set -e

echo "=== Poetry Fine-tuning with MLX (Config-based) ==="

# Check if MLX-LM is installed
if ! command -v mlx_lm.lora &> /dev/null; then
    echo "Installing MLX-LM..."
    pip install "mlx-lm[train]"
fi

# Create data splits directory
mkdir -p "./data/splits"

# Prepare training data splits (90% train, 10% validation)
TRAINING_FILE="./data/training_data_robust_20251017_201324.jsonl"
TOTAL_LINES=$(wc -l < "$TRAINING_FILE")
TRAIN_LINES=$((TOTAL_LINES * 90 / 100))

echo "Splitting data: $TOTAL_LINES total examples"
echo "Training: $TRAIN_LINES examples"
echo "Validation: $((TOTAL_LINES - TRAIN_LINES)) examples"

head -n $TRAIN_LINES "$TRAINING_FILE" > "./data/splits/train.jsonl"
tail -n $((TOTAL_LINES - TRAIN_LINES)) "$TRAINING_FILE" > "./data/splits/valid.jsonl"

echo "Data splits created in ./data/splits/"
echo

# Run fine-tuning with config file
echo "Starting fine-tuning..."
mlx_lm.lora --config poetry_config.yaml

echo
echo "=== Fine-tuning Complete! ==="
echo "Test your model:"
echo 'mlx_lm.generate --model microsoft/Phi-3-mini-4k-instruct --adapter-path ./poetry_adapter --prompt "Write a poem about technology and human connection" --max-tokens 200'