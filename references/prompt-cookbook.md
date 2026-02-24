# Seedance Prompt Cookbook

Source: https://github.com/YouMind-OpenLab/awesome-seedance-2-prompts
Gallery: https://youmind.com/en-US/seedance-2-0-prompts

## Key Findings from 178+ Community Prompts

### Seedance 2.0 vs 1.5 Pro
- Seedance **2.0** is the native model on 即梦/Dreamina (ByteDance's platform) — supports quad-modal input (image + video + audio + text)
- Seedance **1.5 Pro** is the latest version on Replicate — audio+video joint generation
- Both share similar prompt patterns; 2.0 prompts work well with 1.5 Pro

### Prompt Structure Patterns

**1. Simple Concept (works surprisingly well)**
```
god's hand grabs a random lady off the street and makes her the pinball in god's pinball machine. When he scores, she gets up and high fives the god hand.
```

**2. Cinematic Multi-Shot (best for narrative)**
```
[Scene description]. Shot 1 (0-3s): [action + camera]. Shot 2 (3-6s): [action + camera]. Shot 3 (6-9s): [climax]. Shot 4 (9-12s): [reveal/resolution].
```

**3. Single Continuous Shot (best for immersion)**
```
[Environment], the camera [movement verb] toward [subject]. Lock-on: [detail]. The camera [movement] then [movement]: [sensory details]. [Climax action]. The camera [final movement] into [reveal].
```

**4. Specific Era/Style (nostalgia/aesthetic)**
```
Single camcorder shot of [scene], in [year], inside [location].
```

**5. Storyboard-to-Video**
```
"[Action 1]. [cut] [Action 2]. [cut] [Action 3]. No music."
```

### Camera Movement Keywords
- `tracking shot` / `side tracking` / `rear tracking`
- `push-in` / `pull-back` / `dolly zoom`
- `low-angle` / `high-angle` / `close-up`
- `slingshot ahead` / `whips back` / `drops tight`
- `single continuous shot` (no cuts)
- `slow motion` (for impact moments)
- `handheld` (for realism/urgency)

### Audio Keywords (1.5 Pro / 2.0)
- `Audio: [specific sounds]` at end of prompt
- `rain ambience, distant thunder, blade hum, metallic impact`
- `muffled screams, wet paint sounds, gallery echo`
- `No music.` (for raw/realistic feel)
- Dialogue: just write the words in quotes

### Lighting & Mood Keywords
- `volumetric fog/rain` / `volumetric shafts`
- `neon reflections wobble in puddles`
- `rim light` / `key light` / `backlit`
- `golden hour` / `blue hour`
- `HDR contrast` / `natural motion blur`
- `heat haze` / `floating particles`

### Constraint Keywords (reduce artifacts)
- `no on-screen text, no logos/watermarks`
- `avoid flicker/jitter, warped anatomy`
- `keep [character] design identical across all cuts`
- `realistic physics` / `film-real lighting`
- `24fps, 180° shutter`

### Top Performing Categories
1. **Meme/Humor** — Short, punchy concepts work great
2. **Cinematic Sci-Fi** — Detailed multi-shot prompts with timing
3. **Continuous Chase/Action** — Single-shot with dynamic camera
4. **Anime/Stylized** — Match art style of reference image
5. **Horror/Surreal** — Gallery, portraits coming alive
6. **Era Recreation** — "In 1995, inside a barn in Kentucky"

### Image-to-Video Tips
- `Video generated from reference image [style description]`
- `Match the art style of the reference image`
- Use clear, well-lit reference images
- Describe the motion you want, not just the scene

### Pro Tips
1. **Be specific about timing**: "0-3s: sprint, 3-6s: draw weapon, 6-9s: slow-mo clash"
2. **Sensory details sell it**: "raindrops hit the lens", "grit snapping off the ledge"
3. **End with a reveal**: Camera pulls back to show the full scope
4. **Simple > Complex for memes**: One sentence concepts can be incredibly effective
5. **Constraints prevent artifacts**: Always add "no text, no watermarks" for clean output
6. **Character consistency**: Describe outfit/features in detail if using multiple cuts
