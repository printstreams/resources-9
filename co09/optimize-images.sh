#!/bin/bash

# Define the maximum number of parallel jobs (adjust based on your CPU cores)
MAX_PARALLEL_JOBS=4 

echo "Starting parallel PNG to WebP conversion (using $MAX_PARALLEL_JOBS parallel jobs)..."
echo "--------------------------------------------------------------------------------------"

# 1. FIND all PNG files recursively, and use xargs to run ffmpeg on them in parallel.
find . -type f -name "*.png" -print0 | xargs -0 -P "$MAX_PARALLEL_JOBS" -I {} bash -c '
    # {} is the path to the PNG file (e.g., ./subdir/image.png)
    file="$1"
    
    # Extract the directory and base name for the output file
    dir_name=$(dirname -- "$file")
    base_name=$(basename -- "$file" .png)
    output_file="${dir_name}/${base_name}.webp"

    echo "Converting: $file -> $output_file"

    # Run the conversion (suppressing output to keep terminal cleaner)
    # -y: automatically overwrite existing files
    # -lossless 1: ensures high-quality, lossless compression (recommended for PNG replacement)
    # -compression_level 6: sets a high compression level (0-6, 6 is best compression/slowest)
    ffmpeg -y -i "$file" -c:v libwebp -lossless 1 -compression_level 6 "$output_file" > /dev/null 2>&1

' _ {}

echo "--------------------------------------------------------------------------------------"
echo "All conversions finished."

# 2. DELETE the original PNG files (The Replacement Step)

echo "Deleting original PNG files..."
find . -type f -name "*.png" -delete

echo "Conversion and replacement complete."
