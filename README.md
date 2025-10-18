# fine-tune-fun

A comprehensive toolkit for fine-tuning language models on poetry using MLX, optimized for Apple Silicon Macs.

## Overview

This repository provides end-to-end tools for:
- 🎯 **Fine-tuning** language models with LoRA adapters using MLX
- 📊 **Evaluating** model performance and comparing base vs fine-tuned models
- 🧪 **Testing** models with interactive prompts
- 🔧 **Data processing** and preparation utilities
- 📈 **Model comparison** with comprehensive test results

## Quick Start

### Installation

Using `uv` (recommended):
```bash
uv sync
```

Or using pip:
```bash
pip install "mlx-lm[train,eval]" lm-eval tiktoken
```

### Fine-tune a Model

```bash
./finetune_simple.sh
```

This will fine-tune `microsoft/Phi-3-mini-4k-instruct` on your poetry data using optimized settings for 24GB RAM systems.

### Test the Fine-tuned Model

```bash
./test_poetry_model.sh
```

### Compare Base vs Fine-tuned Models

```bash
./compare_models.sh
```

### Fuse Model for Production

```bash
./fuse_model.sh
```

## Repository Structure

```
fine-tune-fun/
├── README.md                 # This file
├── FINETUNE_README.md        # Detailed fine-tuning documentation
├── pyproject.toml            # Project dependencies
├── poetry_config.yaml        # MLX fine-tuning configuration
│
├── Scripts/
│   ├── finetune_simple.sh    # Main fine-tuning script
│   ├── test_poetry_model.sh  # Interactive model testing
│   ├── compare_models.sh     # Compare base vs fine-tuned
│   ├── evaluate_model.sh     # Evaluate model perplexity
│   └── fuse_model.sh         # Merge adapter with base model
│
├── data/
│   ├── my_poems.txt          # Source poetry text
│   ├── training_data_robust_*.jsonl  # Formatted training data
│   └── splits/               # Train/valid/test splits
│       ├── train.jsonl
│       ├── valid.jsonl
│       └── test.jsonl
│
├── data_cleaning/
│   ├── extract_poems.sh      # Extract poems from source
│   ├── create_jsonl_robust.sh # Create training data
│   ├── count_tokens.py       # Token counting utility
│   └── README.md             # Data processing docs
│
├── models/
│   ├── poetry_adapter/       # LoRA adapter checkpoints
│   └── poetry_model_fused/   # Fused model (base + adapter)
│
└── comparison_results/       # Model comparison outputs
    ├── tool_1_base.txt
    ├── tool_1_finetuned.txt
    └── ...
```

## Features

### 🎯 Fine-tuning with MLX

- **Optimized for Apple Silicon**: Leverages Metal Performance Shaders
- **Memory efficient**: Works on 24GB RAM systems with gradient checkpointing
- **LoRA adapters**: Fast, parameter-efficient fine-tuning
- **Configurable**: YAML-based configuration for easy experimentation

### 📊 Model Evaluation

- **Perplexity evaluation**: Measure model quality on test set
- **Side-by-side comparison**: Compare base vs fine-tuned outputs
- **Multiple test scenarios**: Tool-use and non-tool scenarios included
- **Automated testing**: Scripts handle all comparison workflows

### 🔧 Data Processing

- **Text extraction**: Extract and clean poetry from source files
- **JSONL formatting**: Convert to MLX-compatible chat format
- **Token counting**: Monitor dataset size and distribution
- **Train/valid/test splits**: Proper data splitting for evaluation

## Configuration

Edit `poetry_config.yaml` to customize:

```yaml
model: "microsoft/Phi-3-mini-4k-instruct"
train: true
data: "./data"
iters: 600
steps_per_eval: 100
batch_size: 1
grad_checkpoint: true

lora_parameters:
  rank: 8
  alpha: 16
  dropout: 0.05
  scale: 10.0
```

### Memory Optimization for 24GB Mac

The default configuration is optimized for 24GB RAM:
- **Small base model**: Phi-3-mini (~7GB)
- **Batch size 1**: With gradient accumulation
- **Gradient checkpointing**: Enabled
- **8 LoRA layers**: Reduced from default 16

See [FINETUNE_README.md](FINETUNE_README.md) for detailed memory optimization tips.

## Usage Examples

### Generate Poetry

```bash
mlx_lm.generate \
    --model microsoft/Phi-3-mini-4k-instruct \
    --adapter-path ./models/poetry_adapter \
    --prompt "Write a poem about technology and human connection" \
    --max-tokens 200 \
    --temp 0.7
```

### Continue Training

```bash
mlx_lm.lora \
    --config poetry_config.yaml \
    --resume-adapter-file ./models/poetry_adapter/adapters.safetensors \
    --iters 200
```

### Use Fused Model

```bash
mlx_lm.generate \
    --model ./models/poetry_model_fused \
    --prompt "Write a haiku about winter" \
    --max-tokens 100
```

## Data Format

Training data uses the chat format:

```json
{
  "messages": [
    {"role": "system", "content": "You are a helpful poetry assistant..."},
    {"role": "user", "content": "Write a poem about..."},
    {"role": "assistant", "content": "The actual poem..."}
  ]
}
```

## Performance

On M-series Mac with 24GB RAM:
- **Training speed**: ~200-300 tokens/second
- **Memory usage**: ~18-22GB during training
- **Training time**: ~2-4 hours for 600 iterations

## Alternative Models

Try different models by changing the `model` field in `poetry_config.yaml`:

```yaml
# Ultra-light (fits in 16GB)
model: "microsoft/Phi-3-mini-4k-instruct"

# More capacity (needs ~24GB)
model: "microsoft/Phi-3.5-mini-instruct"

# Alternative architecture
model: "meta-llama/Llama-3.2-3B-Instruct"
```

## Tips for Best Results

1. **Quality over quantity**: Focus on high-quality training examples
2. **Consistent format**: Keep system messages and formatting consistent
3. **Diverse prompts**: Use varied user prompts for better generalization
4. **Temperature tuning**: Adjust `--temp` (0.7-0.9) for creativity vs coherence
5. **Monitor checkpoints**: Test intermediate checkpoints to find optimal stopping point

## Troubleshooting

### Out of Memory Errors

1. Reduce `batch_size` to 1
2. Set `num_layers: 4` (or lower) in config
3. Reduce `max_seq_length`
4. Ensure `grad_checkpoint: true`
5. Close other applications

### Poor Generation Quality

1. Check training loss curve (should decrease)
2. Try more training iterations
3. Adjust LoRA `rank` and `alpha`
4. Review training data quality
5. Tune generation `temperature`

## Documentation

- [FINETUNE_README.md](FINETUNE_README.md) - Detailed fine-tuning guide
- [data_cleaning/README.md](data_cleaning/README.md) - Data processing guide

## Requirements

- Python 3.11+
- macOS with Apple Silicon (M1/M2/M3)
- 16GB+ RAM (24GB recommended)
- MLX and MLX-LM

## License

This project is for educational and experimental purposes.

## Contributing

This is a personal learning project, but feel free to fork and experiment!

## Acknowledgments

- Built with [MLX](https://github.com/ml-explore/mlx) by Apple
- Uses [MLX-LM](https://github.com/ml-explore/mlx-examples/tree/main/llms) for language model training
- Evaluation powered by [lm-evaluation-harness](https://github.com/EleutherAI/lm-evaluation-harness)