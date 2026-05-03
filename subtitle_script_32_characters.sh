#!/bin/bash

# ==============================================
# HOW TO USE THIS SCRIPT (Simple Guide)
# ==============================================

# This script takes a subtitle file (.srt),
# checks each subtitle line, and splits lines
# that are longer than 32 characters.
# It then writes a new edited subtitle file.

# ----------------------------------------------
# STEP 1 — Save the script
# ----------------------------------------------
# Save this file as something like:
#   split_subtitles.sh

# ----------------------------------------------
# STEP 2 — Open Terminal
# ----------------------------------------------
# On Mac:
#   Press Cmd + Space → type "Terminal" → Enter

# ----------------------------------------------
# STEP 3 — Go to the folder where the script is
# ----------------------------------------------
# Example:
#   cd Desktop
# or:
#   cd /path/to/your/folder

# ----------------------------------------------
# STEP 4 — Make the script executable (only once)
# ----------------------------------------------
# Copy and paste this command:

#   chmod +x split_subtitles.sh

# ----------------------------------------------
# STEP 5 — Run the script
# ----------------------------------------------
# Use this command, replacing "file.srt" with your file:

#   ./split_subtitles.sh file.srt

# Example:
#   ./split_subtitles.sh subtitles.srt

# ----------------------------------------------
# STEP 6 — Find the result
# ----------------------------------------------
# The script will create a new file in the same folder:
#   subtitles_edited.srt

# Your original file is NOT changed.

# ----------------------------------------------
# OUTPUT MESSAGE
# ----------------------------------------------
# After running, you will see something like:

#   Modified 12 lines
#   Written file: subtitles_edited.srt

# ----------------------------------------------
# NOTES
# ----------------------------------------------
# - The script only changes lines longer than 32 characters
# - It tries to split lines at a space (not in the middle of a word)
# - If something looks wrong, your original file is still safe

# ==============================================

# Check if a file argument was provided
if [[ -z "$1" ]]; then
    echo "Usage: $0 file.srt"
    exit 1
fi

input_file="$1"

# Check if the input file exists
if [[ ! -f "$input_file" ]]; then
    echo "Error: File not found: $input_file"
    exit 1
fi

# Create output filename
output_file="${input_file%.srt}_edited.srt"

# Create/empty output file
> "$output_file"

block=()
count=0
modified_lines=0

process_block() {
    # Only process non-empty blocks
    if [[ ${#block[@]} -eq 0 ]]; then
        return
    fi

    ((count++))

    # Loop through subtitle text lines
    # block[0] = subtitle number
    # block[1] = timestamp
    # block[2...] = subtitle text lines
    for ((i=2; i<${#block[@]}; i++)); do
        # Keep splitting this line until it is 32 chars or less
        while (( ${#block[i]} > 32 )); do
            line_text="${block[i]}"
            split_pos=32

            # Find the last space before character 32
            for ((j=32; j>0; j--)); do
                if [[ "${line_text:j:1}" == " " ]]; then
                    split_pos=$j
                    break
                fi
            done

            # If no space was found, split hard at 32
            first_part="${line_text:0:split_pos}"
            second_part="${line_text:split_pos}"

            # If we split at a space, remove that leading space from second part
            if [[ "${second_part:0:1}" == " " ]]; then
                second_part="${second_part:1}"
            fi

            # Replace current line with first part
            block[i]="$first_part"

            # Insert second part after current line
            block=( "${block[@]:0:i+1}" "$second_part" "${block[@]:i+1}" )

            ((modified_lines++))

            # Do not increment i here
            # The next loop iteration checks the newly inserted second part
        done
    done

    # Write processed block to output file
    # printf → formatted print
    # %s → print each argument as a string
    # \n → newline after each string
    # ${block[@]} → all elements of the array as separate arguments
    printf "%s\n" "${block[@]}" >> "$output_file"
    echo "" >> "$output_file"

    # Clear block for next subtitle
    block=()
}

# Read file line by line into variable "line"
# IFS= preserves spaces exactly; -r prevents backslash escaping
# The '||' part ensures the last line is processed even without a newline
while IFS= read -r line || [[ -n "$line" ]]; do
    # Remove Windows carriage return if present
    line="${line//$'\r'/}"

    # Empty line = end of one subtitle block
    if [[ -z "$line" ]]; then
        process_block
    else
        # Add the current line as a new element to the array "block"
        # Quotes ensure the whole line stays one element
        block+=("$line")
    fi
done < "$input_file"

# Process the last block properly too
process_block

echo "Total blocks: $count"
echo "Modified $modified_lines lines"
echo "Written file: $output_file"