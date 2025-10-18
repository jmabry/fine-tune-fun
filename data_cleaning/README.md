# Data Cleaning Utilities

This directory contains utility scripts for processing and converting the LLM-generated poem analysis data.

## Scripts

### `extract_poems.sh`
**Purpose**: Prompts Ollama's LLM model with poems as input in chunks and generates JSON analysis

**Usage**: `./extract_poems.sh [custom_prompt]`

**Features**:
- Chunks large poem files into manageable pieces
- Uses Ollama with deepseek-r1 model for analysis
- Generates JSON output with poem prompts and content
- Automatic error handling and progress tracking

**Default**: Uses built-in prompt for poem analysis if no custom prompt provided

### `create_jsonl_robust.sh`
**Purpose**: Converts chunked LLM output to JSONL format for model finetuning

**Usage**: `./create_jsonl_robust.sh [chunked_output_directory]`

**Features**:
- Handles both single JSON objects and arrays
- Multiple regex patterns for flexible JSON extraction
- Robust error handling and fallback mechanisms
- Outputs JSONL in the format required for model finetuning

**Default**: Uses `../data/chunked_output_20251017_190354/` if no directory specified

### `count_tokens.sh`
**Purpose**: Counts tokens in the poems file using different tokenization methods

**Usage**: `./count_tokens.sh [method]`

**Methods**: 
- `all` (default) - Shows counts from all available tokenizers
- `tiktoken` - Uses OpenAI's tiktoken
- `transformers` - Uses HuggingFace transformers
- `simple` - Simple whitespace-based counting

### `count_tokens.py`
**Purpose**: Python backend for token counting with multiple tokenization methods

**Usage**: `python3 count_tokens.py <file_path> --method <method>`

## Workflow

1. Generate chunked data using `./extract_poems.sh`
2. Convert to JSONL using `./create_jsonl_robust.sh`
3. Count tokens for analysis using `./count_tokens.sh`

## Output

- Chunked analysis files are saved to `../data/chunked_output_<timestamp>/`
- JSONL files are saved to `../data/training_data_robust_<timestamp>.jsonl`
- Each JSONL entry follows the format:
  ```json
  {
    "messages": [
      {"role": "system", "content": "You are a helpful poetry assistant..."},
      {"role": "user", "content": "Write a poem about..."},
      {"role": "assistant", "content": "The actual poem content..."}
    ]
  }
  ```