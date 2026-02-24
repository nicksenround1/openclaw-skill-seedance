# Seedance API Reference

## Replicate Predictions API

### Create Prediction

```
POST https://api.replicate.com/v1/models/{owner}/{model}/predictions
Authorization: Bearer {token}
Content-Type: application/json
```

### Input Schema — Seedance 1.5 Pro

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `prompt` | string | required | Text description of the video. Include scene, camera, audio, dialogue |
| `image` | string (URL) | optional | Reference image for image-to-video mode |
| `duration` | integer | 5 | Video duration: 5 or 10 seconds |
| `resolution` | string | "1080p" | Output resolution: "480p", "720p", "1080p" |
| `seed` | integer | random | Random seed for reproducibility |

### Input Schema — Seedance 1 Pro / Fast / Lite

Same as 1.5 Pro but without audio generation.

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `prompt` | string | required | Text description |
| `image` | string (URL) | optional | Reference image |
| `duration` | integer | 5 | 5 or 10 seconds |
| `resolution` | string | "1080p" | "480p", "720p", "1080p" (Lite max 720p) |
| `seed` | integer | random | Reproducibility seed |

### Response

```json
{
  "id": "abc123",
  "status": "starting",
  "urls": {
    "get": "https://api.replicate.com/v1/predictions/abc123",
    "cancel": "https://api.replicate.com/v1/predictions/abc123/cancel"
  }
}
```

### Poll Status

```
GET https://api.replicate.com/v1/predictions/{id}
Authorization: Bearer {token}
```

Status values: `starting` → `processing` → `succeeded` | `failed` | `canceled`

When `succeeded`, the `output` field contains the video URL.

### Upload Files (for local images)

```
POST https://api.replicate.com/v1/files
Authorization: Bearer {token}
Content-Type: multipart/form-data

content: (binary file)
filename: image.jpg
```

Response includes `urls.get` for the uploaded file URL.

## Other ByteDance Models on Replicate

- **dreamactor-m2.0**: Animate character from image + driving video
- **omni-human-1.5**: Film-grade digital human from image + audio
- **seedream-4.5**: Text-to-image generation
- **latentsync**: Lip sync animations
- **bagel**: Multimodal AI (generate + edit + understand images)
