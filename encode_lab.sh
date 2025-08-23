# A script to automate FFmpeg encoding experiments and generate a JSON report.
# Usage: ./encode_lab.sh input.mov

# --- Setup ---
INPUT_FILE="$1"
# Get the base name of the file without the extension for reporting naming
BASENAME=$(basename "${INPUT_FILE%.*}")
REPORT_FILE="${BASENAME}_report.json"
OUTPUT_DIR="${BASENAME}_encodes"

# Check if an input file was provided
if [[ -z "$INPUT_FILE" ]]; then
    echo "Error: No input file specified."
    echo "Usage: ./encode_lab.sh your_video_file.mov"
    exit 1
fi

mkdir -p "$OUTPUT_DIR"
echo "✅ Output files will be saved in: ${OUTPUT_DIR}/"

# --- Main Logic ---

echo "[" > "$REPORT_FILE"

# A functino to run an ffmpeg encode, time it, measure the size and log to JSON.
# Arguments: 1:CodecName 2:Container 3:FFmpegOptions
run_experiment() {
    local codec_name="$1"
    local container_ext="$2"
    local ffmpeg_options="$3"
    local resolution="$4"
    local output_file="${OUTPUT_DIR}/${BASENAME}_${codec_name}_${resolution}.${container_ext}"

    echo "🧪 Running: ${codec_name} at ${resolution}..."

    # Time the encoding process
    start_time=$(date +%s)
    ffmpeg -y -i "$INPUT_FILE" -vf scale=-2:${resolution} ${ffmpeg_options} "$output_file" >/dev/null 2>&1
    end_time=$(date +%s)
    encode_time=$((end_time - start_time))

    # Get the file size
    file_size=$(stat -f%z "$output_file")

    # Append the results as a JSON object to the report
    echo " {" >> "$REPORT_FILE"
    echo "  \"codecName\": \"${codec_name}\"," >> "$REPORT_FILE"
    echo "  \"container\": \"${container_ext}\"," >> "$REPORT_FILE"
    echo "  \"resolution\": \"${resolution}p\"," >> "$REPORT_FILE"
    echo "  \"outputFile\": \"${output_file}\"," >> "$REPORT_FILE"
    echo "  \"sizeBytes\": ${file_size}," >> "$REPORT_FILE"
    echo "  \"encodeTimeSeconds\": ${encode_time}" >> "$REPORT_FILE"
    echo "  }," >> "$REPORT_FILE"

    echo "✅ Done. Time: ${encode_time}s, Size: ${file_size} bytes."
}

# --- Resolutions to try ---
resolutions=("480" "720" "1080" "2160")

for res in "${resolutions[@]}"; do

    # --- Experiments ---
    # === Software (Using CPU) Encoders ===
    run_experiment "h264_software" "mp4" "-c:v libx264 -crf 23 -preset medium -c:a aac -movflags +faststart" "$res"
    run_experiment "h265_software" "mp4" "-c:v libx265 -crf 28 -preset medium -c:a aac -movflags +faststart" "$res"
    run_experiment "vp9_software" "webm" "-c:v libvpx-vp9 -crf 32 -b:v 0 -c:a libopus" "$res"
    run_experiment "av1_software" "mkv" "-c:v libaom-av1 -crf 35 -b:v 0 -cpu-used 4 -c:a libopus" "$res"

    # === Hardware (Mac M2 Media Engine) Encoders ===
    run_experiment "h264_hardware" "mp4" "-c:v h264_videotoolbox -b:v 8M -c:a aac -movflags +faststart" "$res"
    run_experiment "h265_hardware" "mp4" "-c:v hevc_videotoolbox -b:v 5M -c:a aac -movflags +faststart" "$res"

done

# --- Finalize Report ---

# Clean up the trailing comma from the last JSON object
sed -i '' '$ s/},/}/' "$REPORT_FILE"
# Close the JSON array
echo "]" >> "$REPORT_FILE"

echo "🎉 All experiments complete. Results saved to ${REPORT_FILE}"