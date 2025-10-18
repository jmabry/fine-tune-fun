#!/usr/bin/env python3

"""
Token counter script for text files
Supports multiple tokenization methods for different use cases
"""

import argparse
import sys
import os
from pathlib import Path

def count_words(text):
    """Simple word-based token counting"""
    return len(text.split())

def count_characters(text):
    """Character count (including spaces)"""
    return len(text)

def count_characters_no_spaces(text):
    """Character count (excluding spaces)"""
    return len(text.replace(' ', '').replace('\n', '').replace('\t', ''))

def count_tiktoken_tokens(text, model="gpt-3.5-turbo"):
    """Count tokens using tiktoken (OpenAI's tokenizer)"""
    try:
        import tiktoken
        encoding = tiktoken.encoding_for_model(model)
        return len(encoding.encode(text))
    except ImportError:
        print("⚠️  tiktoken not installed. Install with: pip install tiktoken")
        return None
    except Exception as e:
        print(f"⚠️  Error with tiktoken: {e}")
        return None

def count_sentencepiece_tokens(text):
    """Count tokens using SentencePiece (used by many models like T5, BERT variants)"""
    try:
        import sentencepiece as spm
        # This is a rough approximation - you'd need the actual model file
        # For now, we'll estimate based on subword patterns
        # Rough estimate: average of 1.3 tokens per word for English
        words = len(text.split())
        return int(words * 1.3)
    except ImportError:
        print("⚠️  sentencepiece not installed. Install with: pip install sentencepiece")
        return None

def estimate_llama_tokens(text):
    """Rough estimation for LLaMA-style tokenization"""
    # LLaMA typically uses ~1.3-1.5 tokens per word for English text
    words = len(text.split())
    return int(words * 1.4)

def main():
    parser = argparse.ArgumentParser(description="Count tokens in text files")
    parser.add_argument("file_path", nargs="?", default="./data/my_poems.txt", 
                       help="Path to text file (default: ./data/my_poems.txt)")
    parser.add_argument("--method", choices=["all", "words", "chars", "tiktoken", "llama"], 
                       default="all", help="Tokenization method to use")
    parser.add_argument("--model", default="gpt-3.5-turbo", 
                       help="Model for tiktoken (default: gpt-3.5-turbo)")
    
    args = parser.parse_args()
    
    # Check if file exists
    if not os.path.exists(args.file_path):
        print(f"❌ Error: File not found: {args.file_path}")
        sys.exit(1)
    
    # Read the file
    try:
        with open(args.file_path, 'r', encoding='utf-8') as f:
            text = f.read()
    except Exception as e:
        print(f"❌ Error reading file: {e}")
        sys.exit(1)
    
    # Calculate different token counts
    print(f"📄 Analyzing: {args.file_path}")
    print(f"📊 File size: {len(text)} characters")
    print("=" * 50)
    
    if args.method in ["all", "words"]:
        word_count = count_words(text)
        print(f"📝 Words: {word_count:,}")
    
    if args.method in ["all", "chars"]:
        char_count = count_characters(text)
        char_no_spaces = count_characters_no_spaces(text)
        print(f"🔤 Characters (with spaces): {char_count:,}")
        print(f"🔤 Characters (no spaces): {char_no_spaces:,}")
    
    if args.method in ["all", "tiktoken"]:
        tiktoken_count = count_tiktoken_tokens(text, args.model)
        if tiktoken_count is not None:
            print(f"🤖 Tiktoken tokens ({args.model}): {tiktoken_count:,}")
    
    if args.method in ["all", "llama"]:
        llama_estimate = estimate_llama_tokens(text)
        print(f"🦙 LLaMA/Mistral estimate: {llama_estimate:,}")
    
    # Lines count
    lines = text.count('\n') + 1
    print(f"📏 Lines: {lines:,}")
    
    print("=" * 50)
    
    # Provide context for different models
    if args.method == "all":
        print("📋 Token Context:")
        print("   • GPT-3.5/4: ~4 chars per token")
        print("   • LLaMA/Mistral: ~4-6 chars per token")
        print("   • BERT: ~4-5 chars per token")
        print("   • Most models: 1 token ≈ 0.75 words (English)")

if __name__ == "__main__":
    main()