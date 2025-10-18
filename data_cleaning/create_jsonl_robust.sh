#!/bin/bash

# Robust script to convert chunked LLM output to JSONL format for model finetuning
# Usage: ./create_jsonl_robust.sh [chunked_output_directory]

# Default chunked output directory (use latest if none provided)
# Change this to point to your latest chunked_output directory, or pass as argument
DEFAULT_CHUNKED_DIR="../data/chunked_output_20251017_190354"
CHUNKED_DIR="${1:-$DEFAULT_CHUNKED_DIR}"

# Check if chunked directory exists
if [[ ! -d "$CHUNKED_DIR" ]]; then
    echo "Error: Chunked output directory not found at $CHUNKED_DIR"
    echo "Please ensure the directory exists."
    exit 1
fi

# Generate output filename with timestamp
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
OUTPUT_FILE="../data/training_data_robust_${TIMESTAMP}.jsonl"

echo "🎭 Converting chunked LLM output to JSONL for finetuning (robust version)..."
echo "📁 Reading from: $CHUNKED_DIR"
echo "📄 Output file: $OUTPUT_FILE"
echo ""

# Initialize output file
> "$OUTPUT_FILE"

# Count total chunk files
TOTAL_CHUNKS=$(ls -1 "$CHUNKED_DIR"/chunk_*.txt 2>/dev/null | wc -l)
echo "📊 Found $TOTAL_CHUNKS chunk files to process"
echo ""

# Counter for processed entries
PROCESSED_COUNT=0

# Create a Python script for JSON extraction
cat > /tmp/extract_json.py << 'EOF'
import json
import re
import sys

def extract_poems_from_file(file_path):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        # Multiple patterns to try
        patterns = [
            # JSON code blocks
            r'```json\s*\n(.*?)\n```',
            r'```\s*\n(\[.*?\])\s*\n```',
            r'```\s*\n(\{.*?\})\s*\n```',
            # Direct JSON arrays and objects
            r'(\[(?:[^[\]]*\{[^{}]*"prompt"[^{}]*"poem_content"[^{}]*\}[^[\]]*)+\])',
            r'(\{[^{}]*"prompt"[^{}]*"poem_content"[^{}]*\})',
        ]
        
        for pattern in patterns:
            matches = re.finditer(pattern, content, re.DOTALL)
            for match in matches:
                json_str = match.group(1).strip()
                try:
                    json_obj = json.loads(json_str)
                    
                    # Normalize to list format
                    if isinstance(json_obj, dict):
                        if 'prompt' in json_obj and 'poem_content' in json_obj:
                            return [json_obj]
                    elif isinstance(json_obj, list):
                        valid_poems = []
                        for item in json_obj:
                            if isinstance(item, dict) and 'prompt' in item and 'poem_content' in item:
                                valid_poems.append(item)
                        if valid_poems:
                            return valid_poems
                except json.JSONDecodeError:
                    continue
        
        return []
    
    except Exception as e:
        return []

if __name__ == "__main__":
    file_path = sys.argv[1]
    poems = extract_poems_from_file(file_path)
    print(json.dumps(poems))
EOF

# Process each chunk file
for chunk_file in "$CHUNKED_DIR"/chunk_*.txt; do
    if [[ ! -f "$chunk_file" ]]; then
        continue
    fi
    
    chunk_name=$(basename "$chunk_file")
    echo "🔄 Processing $chunk_name..."
    
    # Extract poems using the Python script
    poems_json=$(python3 /tmp/extract_json.py "$chunk_file")
    
    if [[ "$poems_json" == "[]" || -z "$poems_json" ]]; then
        echo "⚠️  Skipping $chunk_name - no valid poems found"
    else
        # Count poems found
        poem_count=$(echo "$poems_json" | python3 -c "import json, sys; print(len(json.load(sys.stdin)))" 2>/dev/null)
        
        if [[ "$poem_count" -gt 0 ]]; then
            echo "  📖 Found $poem_count poem(s) in this chunk"
            
            # Process each poem
            for ((i=0; i<poem_count; i++)); do
                # Extract individual poem and create JSONL entry
                jsonl_entry=$(echo "$poems_json" | python3 -c "
import json
import sys

poems = json.load(sys.stdin)
poem = poems[$i]
prompt = poem['prompt']
poem_content = poem['poem_content']

entry = {
    'messages': [
        {'role': 'system', 'content': 'You are a helpful poetry assistant that can analyze and create poems.'},
        {'role': 'user', 'content': prompt},
        {'role': 'assistant', 'content': poem_content}
    ]
}
print(json.dumps(entry, ensure_ascii=False))
")
                
                if [[ -n "$jsonl_entry" ]]; then
                    echo "$jsonl_entry" >> "$OUTPUT_FILE"
                    ((PROCESSED_COUNT++))
                    echo "    ✅ Processed poem $((i+1))/$poem_count"
                else
                    echo "    ⚠️  Failed to create JSONL entry for poem $((i+1))/$poem_count"
                fi
            done
            echo "✅ Successfully processed $poem_count entries from $chunk_name"
        else
            echo "⚠️  Skipping $chunk_name - failed to count poems"
        fi
    fi
    
    echo ""
done

# Clean up
rm -f /tmp/extract_json.py

echo "=" | tr '=' '=' | head -c 50; echo ""
echo "🎉 Processing complete!"
echo "📊 Summary:"
echo "   - Total chunk files found: $TOTAL_CHUNKS"
echo "   - Successfully processed entries: $PROCESSED_COUNT"
echo "   - Output file: $OUTPUT_FILE"
echo ""
echo "🔍 To view the JSONL output:"
echo "   head -n 3 $OUTPUT_FILE"
echo "   wc -l $OUTPUT_FILE"