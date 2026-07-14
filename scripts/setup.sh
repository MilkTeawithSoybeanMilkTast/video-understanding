#!/usr/bin/env bash
# Check prerequisites for the video-understanding skill. Non-interactive:
# prints a PASS/FAIL report with exact fix commands. Run via: bash setup.sh
set -u
KEY_FILE="$HOME/.config/zhipu-asr/key"
fail=0
echo "=== video-understanding 依赖检查 ==="

if command -v yt-dlp >/dev/null 2>&1; then
  echo "  [OK] yt-dlp  $(yt-dlp --version 2>/dev/null | head -1)  -> $(command -v yt-dlp)"
else
  echo "  [MISSING] yt-dlp"
  echo "      fix: python3 -m pip install --user yt-dlp"
  echo "      (or: python3 -m venv ~/.local/venvs/media && ~/.local/venvs/media/bin/pip install yt-dlp && ln -sf ~/.local/venvs/media/bin/yt-dlp ~/.local/bin/yt-dlp)"
  fail=$((fail+1))
fi

if command -v ffmpeg >/dev/null 2>&1; then
  echo "  [OK] ffmpeg $(ffmpeg -version 2>/dev/null | head -1 | awk '{print $3}')"
else
  echo "  [MISSING] ffmpeg"
  echo "      fix: brew install ffmpeg"
  fail=$((fail+1))
fi

if [[ -s "$KEY_FILE" ]]; then
  echo "  [OK] Zhipu ASR key  $KEY_FILE ($(wc -c < "$KEY_FILE" | tr -d ' ') bytes)"
else
  echo "  [MISSING] Zhipu ASR key (empty or absent): $KEY_FILE"
  echo "      fix: mkdir -p ~/.config/zhipu-asr && printf '%s' 'YOUR_ZHIPU_API_KEY' > \"$KEY_FILE\" && chmod 600 \"$KEY_FILE\""
  echo "      note: GLM-ASR is billed SEPARATELY from the coding-plan; recharge at https://bigmodel.cn (subtitle path needs no key)."
  fail=$((fail+1))
fi

echo ""
if [[ $fail -eq 0 ]]; then
  echo "ALL READY — the skill can be used now."
else
  echo "$fail item(s) not ready. Fix with the commands above, then re-run this check."
fi
