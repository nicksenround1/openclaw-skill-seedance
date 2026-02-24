#!/bin/bash
# Seedance Video Generation via Replicate API
# Usage: seedance.sh --prompt "..." [--image path] [--model 1.5-pro] [--duration 5] [--resolution 1080] [--seed N] [--output path]

set -euo pipefail

# Defaults
MODEL="1.5-pro"
DURATION=5
RESOLUTION="1080p"
SEED=""
OUTPUT=""
PROMPT=""
IMAGE=""
TOKEN_FILE="$HOME/.config/replicate/token"

# Parse args
while [[ $# -gt 0 ]]; do
  case $1 in
    --prompt) PROMPT="$2"; shift 2;;
    --image) IMAGE="$2"; shift 2;;
    --model) MODEL="$2"; shift 2;;
    --duration) DURATION="$2"; shift 2;;
    --resolution) RESOLUTION="${2}"; shift 2;;
    --seed) SEED="$2"; shift 2;;
    --output) OUTPUT="$2"; shift 2;;
    *) echo "Unknown arg: $1"; exit 1;;
  esac
done

# Validate
if [[ -z "$PROMPT" ]]; then
  echo "Error: --prompt is required"
  exit 1
fi

# Read token
if [[ ! -f "$TOKEN_FILE" ]]; then
  echo "Error: Replicate API token not found at $TOKEN_FILE"
  echo "Get one from https://replicate.com/account/api-tokens"
  echo "Then: mkdir -p ~/.config/replicate && echo 'r8_...' > $TOKEN_FILE"
  exit 1
fi
TOKEN=$(cat "$TOKEN_FILE" | tr -d '[:space:]')

# Map model name to Replicate ID
case "$MODEL" in
  1.5-pro|1.5pro|seedance-1.5-pro)
    MODEL_ID="bytedance/seedance-1.5-pro";;
  1-pro|1pro|seedance-1-pro)
    MODEL_ID="bytedance/seedance-1-pro";;
  1-pro-fast|1pro-fast|seedance-1-pro-fast|fast)
    MODEL_ID="bytedance/seedance-1-pro-fast";;
  1-lite|1lite|seedance-1-lite|lite)
    MODEL_ID="bytedance/seedance-1-lite";;
  *)
    echo "Unknown model: $MODEL"
    echo "Options: 1.5-pro, 1-pro, 1-pro-fast, 1-lite"
    exit 1;;
esac

# Normalize resolution
case "$RESOLUTION" in
  480|480p) RESOLUTION="480p";;
  720|720p) RESOLUTION="720p";;
  1080|1080p) RESOLUTION="1080p";;
  *) RESOLUTION="${RESOLUTION}p";;
esac

# Build input JSON
INPUT=$(node -e "
const input = { prompt: process.argv[1], duration: parseInt(process.argv[2]) };
const res = process.argv[3];
const seed = process.argv[4];
const image = process.argv[5];
if (res) input.resolution = res;
if (seed) input.seed = parseInt(seed);
if (image) {
  // If image is a URL, use directly; if local file, need to upload
  if (image.startsWith('http')) {
    input.image = image;
  } else {
    // For local files, we'll upload to Replicate files API
    // This is handled separately below
    input._local_image = image;
  }
}
console.log(JSON.stringify(input));
" "$PROMPT" "$DURATION" "$RESOLUTION" "$SEED" "$IMAGE")

# Handle local image upload if needed
LOCAL_IMAGE=$(echo "$INPUT" | node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{const j=JSON.parse(d);console.log(j._local_image||'')})")

if [[ -n "$LOCAL_IMAGE" ]]; then
  echo "Uploading image to Replicate..."
  MIME=$(file -b --mime-type "$LOCAL_IMAGE")
  FILENAME=$(basename "$LOCAL_IMAGE")
  
  UPLOAD_RESP=$(curl -s -X POST "https://api.replicate.com/v1/files" \
    -H "Authorization: Bearer $TOKEN" \
    -F "content=@${LOCAL_IMAGE};type=${MIME}" \
    -F "filename=${FILENAME}")
  
  IMAGE_URL=$(echo "$UPLOAD_RESP" | node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{const j=JSON.parse(d);console.log(j.urls?.get||j.serving_url||'')})")
  
  if [[ -z "$IMAGE_URL" ]]; then
    echo "Error uploading image: $UPLOAD_RESP"
    exit 1
  fi
  
  # Replace local path with URL in input
  INPUT=$(echo "$INPUT" | node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{const j=JSON.parse(d);delete j._local_image;j.image='$IMAGE_URL';console.log(JSON.stringify(j))})")
  echo "Image uploaded: $IMAGE_URL"
fi

# Clean up internal fields
INPUT=$(echo "$INPUT" | node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{const j=JSON.parse(d);delete j._local_image;console.log(JSON.stringify(j))})")

echo "Model: $MODEL_ID"
echo "Input: $INPUT"
echo ""

# Create prediction
echo "Submitting prediction..."
RESP=$(curl -s -X POST "https://api.replicate.com/v1/models/${MODEL_ID}/predictions" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"input\": $INPUT}")

PRED_ID=$(echo "$RESP" | node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{const j=JSON.parse(d);console.log(j.id||'')})")
STATUS=$(echo "$RESP" | node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{console.log(j.status||'')})" 2>/dev/null || echo "")

if [[ -z "$PRED_ID" ]]; then
  echo "Error creating prediction: $RESP"
  exit 1
fi

echo "Prediction ID: $PRED_ID"
echo "Polling for completion..."

# Poll until done (max 10 minutes)
MAX_POLLS=120
POLL_INTERVAL=5
for i in $(seq 1 $MAX_POLLS); do
  sleep $POLL_INTERVAL
  
  POLL=$(curl -s "https://api.replicate.com/v1/predictions/$PRED_ID" \
    -H "Authorization: Bearer $TOKEN")
  
  STATUS=$(echo "$POLL" | node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{const j=JSON.parse(d);console.log(j.status||'unknown')})")
  
  case "$STATUS" in
    succeeded)
      echo "✅ Video generated!"
      OUTPUT_URL=$(echo "$POLL" | node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{const j=JSON.parse(d);const o=j.output;if(typeof o==='string')console.log(o);else if(Array.isArray(o))console.log(o[0]||'');else console.log(JSON.stringify(o))})")
      
      # Determine output path
      if [[ -z "$OUTPUT" ]]; then
        TIMESTAMP=$(date +%Y%m%d_%H%M%S)
        mkdir -p media
        OUTPUT="media/seedance_${TIMESTAMP}.mp4"
      fi
      
      # Download
      echo "Downloading to $OUTPUT..."
      curl -sL "$OUTPUT_URL" -o "$OUTPUT"
      
      FILE_SIZE=$(ls -lh "$OUTPUT" | awk '{print $5}')
      echo "Saved: $OUTPUT ($FILE_SIZE)"
      echo ""
      echo "OUTPUT_PATH=$OUTPUT"
      echo "OUTPUT_URL=$OUTPUT_URL"
      exit 0
      ;;
    failed|canceled)
      ERROR=$(echo "$POLL" | node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{const j=JSON.parse(d);console.log(j.error||'Unknown error')})")
      echo "❌ Generation failed: $ERROR"
      exit 1
      ;;
    *)
      ELAPSED=$((i * POLL_INTERVAL))
      echo "  [$ELAPSED s] Status: $STATUS..."
      ;;
  esac
done

echo "❌ Timeout after $((MAX_POLLS * POLL_INTERVAL)) seconds"
exit 1
