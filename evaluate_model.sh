#!/bin/bash

# Model Evaluation Script - Create test set and evaluate perplexity

set -e

FUSED_MODEL="./poetry_model_fused"
BASE_MODEL="microsoft/Phi-3-mini-4k-instruct"
DATA_DIR="./data/splits"

echo "=== Poetry Model Evaluation ==="

# Create test set if it doesn't exist
if [ ! -f "$DATA_DIR/test.jsonl" ]; then
    echo "Creating test set from validation data..."
    
    # Use a subset of validation data as test set
    VAL_LINES=$(wc -l < "$DATA_DIR/valid.jsonl")
    TEST_LINES=$((VAL_LINES / 2))
    
    head -n $TEST_LINES "$DATA_DIR/valid.jsonl" > "$DATA_DIR/test.jsonl"
    tail -n $((VAL_LINES - TEST_LINES)) "$DATA_DIR/valid.jsonl" > "$DATA_DIR/valid_new.jsonl"
    mv "$DATA_DIR/valid_new.jsonl" "$DATA_DIR/valid.jsonl"
    
    echo "Test set created with $TEST_LINES examples"
else
    echo "Test set already exists"
fi

# Check if fused model exists
if [ ! -d "$FUSED_MODEL" ]; then
    echo "Error: Fused model not found at $FUSED_MODEL"
    echo "Please run ./fuse_model.sh first to create the fused model."
    exit 1
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "1. Evaluating BASE model perplexity"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Evaluate the base model
python -m mlx_lm.perplexity \
    --model "$BASE_MODEL" \
    --data-path "$DATA_DIR" \
    --num-samples 3 2>&1 | tee /tmp/base_model_results.txt

# Extract perplexity from base model results
BASE_PERPLEXITY=$(grep "Perplexity:" /tmp/base_model_results.txt | awk '{print $2}')

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "2. Evaluating FINE-TUNED model perplexity"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Evaluate the fused (fine-tuned) model
python -m mlx_lm.perplexity \
    --model "$FUSED_MODEL" \
    --data-path "$DATA_DIR" \
    --num-samples 3 2>&1 | tee /tmp/finetuned_model_results.txt

# Extract perplexity from fine-tuned model results
FINETUNED_PERPLEXITY=$(grep "Perplexity:" /tmp/finetuned_model_results.txt | awk '{print $2}')

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "COMPARISON RESULTS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Base Model:       $BASE_PERPLEXITY"
echo "Fine-tuned Model: $FINETUNED_PERPLEXITY"
echo ""

# Calculate improvement
if command -v bc &> /dev/null; then
    IMPROVEMENT=$(echo "scale=2; (($BASE_PERPLEXITY - $FINETUNED_PERPLEXITY) / $BASE_PERPLEXITY) * 100" | bc)
    if (( $(echo "$FINETUNED_PERPLEXITY < $BASE_PERPLEXITY" | bc -l) )); then
        echo "✅ Improvement: ${IMPROVEMENT}% (lower is better)"
    else
        DEGRADATION=$(echo "scale=2; (($FINETUNED_PERPLEXITY - $BASE_PERPLEXITY) / $BASE_PERPLEXITY) * 100" | bc)
        echo "⚠️  Degradation: ${DEGRADATION}% (higher perplexity)"
    fi
else
    echo "Note: Install 'bc' for automatic improvement calculation"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

echo
echo "=== Evaluation Complete ==="
