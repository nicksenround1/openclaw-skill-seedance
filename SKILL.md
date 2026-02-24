---
name: seedance
description: Generate AI videos using ByteDance's Seedance models via Replicate API. Use when the user wants to create videos from text prompts (text-to-video) or animate images (image-to-video). Supports cinema-quality video with synchronized audio, lip-syncing, cinematic camera control, and multilingual speech. Models available: Seedance 1.5 Pro (audio+video, best quality), Seedance 1 Pro (video only, 1080p), Seedance 1 Pro Fast (cheaper/faster), Seedance 1 Lite (cheapest, 720p). Requires a Replicate API token.
---

# Seedance Video Generation

Generate AI videos via ByteDance's Seedance models on Replicate.

## Prerequisites

- Replicate API token stored at `~/.config/replicate/token` (plain text, one line)
- If missing, ask the user to get one from https://replicate.com/account/api-tokens

## Models

| Model | ID | Audio | Max Res | Duration | Cost |
|-------|----|-------|---------|----------|------|
| 1.5 Pro | `bytedance/seedance-1.5-pro` | ✅ Audio+Video | 1080p | 5s/10s | ~$1.50/run |
| 1 Pro | `bytedance/seedance-1-pro` | ❌ | 1080p | 5s/10s | ~$0.80/run |
| 1 Pro Fast | `bytedance/seedance-1-pro-fast` | ❌ | 1080p | 5s/10s | ~$0.40/run |
| 1 Lite | `bytedance/seedance-1-lite` | ❌ | 720p | 5s/10s | ~$0.20/run |

**Default**: Use `seedance-1.5-pro` unless user specifies otherwise or wants to save cost.

## Generation Workflow

1. Read token from `~/.config/replicate/token`
2. Determine mode: **text-to-video** or **image-to-video**
3. Select model based on user preference (default: 1.5 Pro)
4. Submit prediction via Replicate API
5. Poll until complete
6. Download video to workspace and send to user

### Submit Prediction

Use `scripts/seedance.sh` to handle the full workflow:

```bash
scripts/seedance.sh --prompt "your prompt" [--image /path/to/image] [--model 1.5-pro|1-pro|1-pro-fast|1-lite] [--duration 5|10] [--resolution 480|720|1080] [--seed 42] [--output /path/to/output.mp4]
```

### Manual API Flow (if script fails)

```bash
# Create prediction
curl -s -X POST "https://api.replicate.com/v1/models/bytedance/seedance-1.5-pro/predictions" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"input": {"prompt": "...", "duration": 5, "resolution": "1080p"}}'

# Poll status
curl -s "https://api.replicate.com/v1/predictions/$ID" \
  -H "Authorization: Bearer $TOKEN"

# Download output URL when status = "succeeded"
```

## Prompt Tips

For comprehensive prompt patterns and 200+ examples, see `references/prompt-cookbook.md`.

Key principles:
- **Simple concepts can be powerful** — one-sentence meme ideas work great
- **Multi-shot with timing** — "Shot 1 (0-3s): [action]. Shot 2 (3-6s): [action]."
- **Sensory details sell it** — "raindrops hit the lens", "heat haze off thrusters"
- **Camera keywords** — tracking, push-in, dolly, slingshot, continuous shot
- **Audio (1.5 Pro)** — add "Audio: [sounds]" at end, or write dialogue in quotes
- **Constraints prevent artifacts** — "no text, no watermarks, realistic physics"
- **End with a reveal** — pull back to show full scope for cinematic impact

## Output

- Video files saved to workspace `media/` directory
- Send video to user via message tool: `message(action=send, media=/path/to/video.mp4)`
- For Telegram: videos under 50MB can be sent directly

## Advanced: Image-to-Video

Animate a still image:
```bash
scripts/seedance.sh --prompt "the woman smiles and waves" --image ./photo.jpg --model 1.5-pro
```

The image must be accessible as a URL for the API. The script handles uploading to Replicate's file API if given a local path.

## Troubleshooting

- **NSFW rejected**: Replicate applies safety filters. Rephrase the prompt.
- **Timeout**: 1.5 Pro can take 3-5 minutes. Use `--model 1-pro-fast` for speed.
- **No token**: Run `mkdir -p ~/.config/replicate && echo "r8_YOUR_TOKEN" > ~/.config/replicate/token`
