#!/usr/bin/env bash
# new_batch.sh — 为一次 /learn 建立当天批次目录，归档所有输入源，输出待处理清单。
# 输入源：① 本地 ~/learning-kb/inbox  ② iCloud 云盘/LearningInbox（iPhone 快捷指令投放）
# 入口通吃：图片 / 任意文件（pdf、docx…）/ 链接 / 纯文字 note。
# 用法: new_batch.sh [KB_DIR] [DATE]
#   KB_DIR 默认 ~/learning-kb
#   DATE   默认 今天 (YYYY-MM-DD)
#   额外投放区可用环境变量 LEARNING_EXTRA_INBOX 覆盖（默认 iCloud/LearningInbox）
set -euo pipefail

KB_DIR="${1:-$HOME/learning-kb}"
DATE="${2:-$(date +%F)}"

INBOX="$KB_DIR/inbox"
ICLOUD_DEFAULT="$HOME/Library/Mobile Documents/com~apple~CloudDocs/LearningInbox"
EXTRA_INBOX="${LEARNING_EXTRA_INBOX:-$ICLOUD_DEFAULT}"

BATCH="$KB_DIR/entries/$DATE"
RAW="$BATCH/raw"
mkdir -p "$RAW"

is_image() {
  case "$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')" in
    *.png|*.jpg|*.jpeg|*.webp|*.gif|*.heic|*.bmp|*.tiff) return 0 ;;
    *) return 1 ;;
  esac
}

# drain SRC_DIR：把普通文件搬进 RAW（跳过保留 md），links.md/notes.md 合并进 RAW 后清空
drain() {
  local SRC="$1"
  [ -d "$SRC" ] || return 0
  shopt -s nullglob dotglob
  for src in "$SRC"/*; do
    [ -f "$src" ] || continue
    local base; base="$(basename "$src")"
    case "$base" in
      README.md|notes.md|links.md|.DS_Store) continue ;;
    esac
    local dest="$RAW/$base"
    if [ -e "$dest" ]; then
      local ext="${base##*.}" stem="${base%.*}"
      dest="$RAW/${stem}-$(date +%s)-$RANDOM.${ext}"
    fi
    mv "$src" "$dest"
    files_moved=$((files_moved+1))
  done
  local name
  for name in notes.md links.md; do
    if [ -f "$SRC/$name" ] && [ -s "$SRC/$name" ]; then
      { echo; echo "<!-- from $(basename "$SRC") @ $(date +%FT%T) -->"; cat "$SRC/$name"; } >> "$RAW/$name"
      : > "$SRC/$name"
    fi
  done
}

files_moved=0
drain "$INBOX"

# iCloud 文件可能只有云端占位符。归档前请求 macOS 下载，避免手机有内容但 shell 暂时看不到。
if [ -d "$EXTRA_INBOX" ] && command -v brctl >/dev/null 2>&1; then
  brctl download "$EXTRA_INBOX" >/dev/null 2>&1 || true
fi
drain "$EXTRA_INBOX"

echo "BATCH_DIR=$BATCH"
echo "RAW_DIR=$RAW"
echo "FILES_MOVED=$files_moved"
echo "EXTRA_INBOX=$EXTRA_INBOX"
[ -d "$EXTRA_INBOX" ] && echo "EXTRA_INBOX_STATUS=ok" || echo "EXTRA_INBOX_STATUS=missing(跳过)"

echo "--- IMAGES ---"
found=0
for f in "$RAW"/*; do
  [ -f "$f" ] || continue
  if is_image "$f"; then echo "$f"; found=$((found+1)); fi
done
[ "$found" -eq 0 ] && echo "(none)"

echo "--- FILES (non-image) ---"
found=0
for f in "$RAW"/*; do
  [ -f "$f" ] || continue
  base="$(basename "$f")"
  case "$base" in notes.md|links.md) continue ;; esac
  if ! is_image "$f"; then echo "$f"; found=$((found+1)); fi
done
[ "$found" -eq 0 ] && echo "(none)"

echo "--- LINKS ---"
if [ -f "$RAW/links.md" ] && [ -s "$RAW/links.md" ]; then echo "$RAW/links.md"; else echo "(none)"; fi

echo "--- NOTES ---"
if [ -f "$RAW/notes.md" ] && [ -s "$RAW/notes.md" ]; then echo "$RAW/notes.md"; else echo "(none)"; fi

echo "--- INLINE ---"
echo "(用户也可能直接在对话里贴图/文件/链接/note —— 一并纳入本批次)"

echo "--- DIGEST_EXISTS ---"
if [ -f "$BATCH/digest.md" ]; then echo "yes ($BATCH/digest.md) — 追加模式"; else echo "no — 新建"; fi
