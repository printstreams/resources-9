#!/bin/bash

# Define the maximum number of parallel jobs (adjust this based on your CPU cores)
# A good starting point is the number of CPU cores you have.
MAX_PARALLEL_JOBS=4 

echo "Starting parallel MP3 to OGG conversion at 64 kbps (using $MAX_PARALLEL_JOBS parallel jobs)..."
echo "--------------------------------------------------------------------------------------"

# 1. FIND all MP3 files recursively, and use xargs to run ffmpeg on them in parallel.
# -print0 and -0 ensure safe handling of file names with spaces or special characters.
find . -type f -name "*.ogg" -print0 | xargs -0 -P "$MAX_PARALLEL_JOBS" -I {} bash -c '
    # {} is the path to the MP3 file (e.g., ./subdir/song.ogg)
    file="$1"
    
    # Extract the directory and base name for the output file
    dir_name=$(dirname -- "$file")
    base_name=$(basename -- "$file" .ogg)
    output_file="${dir_name}/${base_name}.ogg"

    echo "Converting: $file -> $output_file"

    # Run the conversion (suppressing output to keep terminal cleaner)
    # -y: automatically overwrite existing files without asking
    # -b:a 64k: sets the audio bitrate to 64 kbps
    ffmpeg -y -i "$file" -b:a 64k "$output_file" > /dev/null 2>&1

' _ {}

echo "--------------------------------------------------------------------------------------"
echo "All conversions finished."

# 2. DELETE the original MP3 files (The Replacement Step)
# This step is performed only AFTER all parallel conversions are complete.

echo "Deleting original MP3 files..."
find . -type f -name "*.ogg" -delete

echo "Conversion and replacement complete."
