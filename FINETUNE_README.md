# Poetry Fine-tuning with MLX

This repository contains scripts for fine-tuning language models on poetry data using MLX on Mac systems with Apple Silicon.

## Files Overview

- `finetune_poetry_model.sh` - Comprehensive fine-tuning script with detailed configuration
- `finetune_simple.sh` - Simple fine-tuning using YAML configuration
- `poetry_config.yaml` - Configuration file optimized for 24GB Mac systems
- `test_poetry_model.sh` - Test the fine-tuned model with various prompts
- `evaluate_model.sh` - Evaluate model perplexity and compare with base model

## Quick Start

1. **Install dependencies:**
   ```bash
   pip install "mlx-lm[train]"
   ```

2. **Run simple fine-tuning:**
   ```bash
   ./finetune_simple.sh
   ```

3. **Test your model:**
   ```bash
   ./test_poetry_model.sh
   ```

## Memory Optimization for 24GB Mac

The scripts are optimized for 24GB RAM systems with the following settings:

- **Small model**: Using `microsoft/Phi-3-mini-4k-instruct` (~7GB)
- **Batch size**: 1 with gradient accumulation (effective batch size: 4)
- **Reduced layers**: 8 layers for LoRA adaptation (vs default 16)
- **Gradient checkpointing**: Enabled to trade compute for memory
- **Sequence length**: 2048 tokens (reasonable for poetry)

## Configuration Options

Edit `poetry_config.yaml` to customize:

- **Model**: Change to different models (Phi-3.5, Llama-3.2-3B, etc.)
- **LoRA parameters**: Adjust rank, alpha, dropout
- **Training settings**: Learning rate, iterations, batch size
- **Memory settings**: Number of layers, gradient checkpointing

## Alternative Models

For different memory/performance trade-offs:

```yaml
# Ultra-light (fits in 16GB)
model: "microsoft/Phi-3-mini-4k-instruct"

# More capacity (needs ~24GB)
model: "microsoft/Phi-3.5-mini-instruct"

# Alternative architecture
model: "meta-llama/Llama-3.2-3B-Instruct"
```

## Usage Examples

### Basic Generation
```bash
mlx_lm.generate \
    --model microsoft/Phi-3-mini-4k-instruct \
    --adapter-path ./poetry_adapter \
    --prompt "Write a poem about technology and human connection" \
    --max-tokens 200 \
    --temp 0.7
```

### Continue Training
```bash
mlx_lm.lora \
    --config poetry_config.yaml \
    --resume-adapter-file ./poetry_adapter/adapters.safetensors \
    --iters 200
```

### Fuse Model for Better Inference
```bash
mlx_lm.fuse \
    --model microsoft/Phi-3-mini-4k-instruct \
    --adapter-path ./poetry_adapter \
    --save-path ./poetry_fused_model
```

## Memory Troubleshooting

If you encounter memory issues:

1. **Reduce batch size**: Set `batch_size: 1` in config
2. **Fewer layers**: Set `num_layers: 4` or lower
3. **Shorter sequences**: Reduce `max_seq_length`
4. **Enable gradient checkpointing**: Set `grad_checkpoint: true`
5. **Use quantization**: Convert model with `mlx_lm.convert` and `-q` flag

## Data Format

Your training data is in the `chat` format:
```json
{
  "messages": [
    {"role": "system", "content": "You are a helpful poetry assistant..."},
    {"role": "user", "content": "Write a poem about..."},
    {"role": "assistant", "content": "The actual poem..."}
  ]
}
```

## Expected Performance

On M-series Mac with 24GB RAM:
- **Training speed**: ~200-300 tokens/second
- **Memory usage**: ~18-22GB during training
- **Training time**: ~2-4 hours for 600 iterations (depends on data size)

## Tips for Best Results

1. **Quality over quantity**: Your 39 examples are good - focus on quality data
2. **Consistent format**: Keep the system message consistent
3. **Diverse prompts**: Use varied user prompts to improve generalization
4. **Temperature tuning**: Adjust `--temp` (0.7-0.9) for creative vs coherent output
5. **Iteration tuning**: Start with 600 iterations, adjust based on results