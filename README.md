# mac-ptt-dictation

Local push-to-talk dictation on macOS using:

- `whisper.cpp` for speech-to-text
- `sox` for mic recording
- `Hammerspoon` for global hotkey automation

Default hotkey: hold `Right Option` to record, release to transcribe and paste.

## Files

- `scripts/01-install-deps.sh` installs Homebrew dependencies.
- `scripts/02-download-model.sh [model]` downloads a Whisper model.
- `scripts/03-set-model.sh <model>` sets model in template config.
- `scripts/04-set-latency-profile.sh <fast|balanced|accurate>` applies latency profile.
- `scripts/05-install-hammerspoon-config.sh` installs `~/.hammerspoon/init.lua`.
- `scripts/06-verify-setup.sh` verifies binaries, config, and active model file.
- `scripts/setup.sh` runs the full setup flow in one command.
- `hammerspoon/init.lua` hotkey + transcription config template.

## Requirements

- macOS
- Homebrew
- Microphone access

## New machine setup

```bash
cd /path/to/mac-ptt-dictation
chmod +x scripts/*.sh
./scripts/setup.sh
```

Optional overrides:

```bash
./scripts/setup.sh --model ggml-large-v3.bin --profile balanced
```

Open Hammerspoon and grant:

- `Accessibility`
- `Input Monitoring`
- `Microphone`

Then reload Hammerspoon config and test in any text field.

## Recommended presets

Latency-first (recommended for realtime):

```bash
./scripts/02-download-model.sh ggml-medium.bin
./scripts/03-set-model.sh ggml-medium.bin
./scripts/04-set-latency-profile.sh fast
./scripts/05-install-hammerspoon-config.sh
```

Accuracy-first:

```bash
./scripts/02-download-model.sh ggml-large-v3.bin
./scripts/03-set-model.sh ggml-large-v3.bin
./scripts/04-set-latency-profile.sh balanced
./scripts/05-install-hammerspoon-config.sh
```

## Profiles

- `fast`: lowest latency, lowest accuracy
- `balanced`: good default balance
- `accurate`: highest accuracy, slowest

## Daily operation

1. Hold `Right Option`.
2. Speak.
3. Release key.
4. Transcript pastes into active app.

## Troubleshooting

- Hotkey not firing: verify `Input Monitoring` permission.
- No paste: verify `Accessibility` permission.
- No recording: verify `Microphone` permission.
- Bad output: switch model/profile and retest.
- General check: run `./scripts/06-verify-setup.sh`.

## Notes

- This repo uses Apple Silicon Homebrew paths (`/opt/homebrew/bin`).
- If your Homebrew prefix differs, update binary paths in `hammerspoon/init.lua`.
