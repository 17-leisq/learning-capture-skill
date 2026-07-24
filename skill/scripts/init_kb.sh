#!/usr/bin/env bash
# init_kb.sh — 初始化本地知识库骨架。
# 用法:
#   bash skill/scripts/init_kb.sh [KB_DIR] [REPO_ROOT]
#   KB_DIR 默认 ~/learning-kb
#   REPO_ROOT 默认本脚本所在项目根目录
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="${2:-$(cd "$SCRIPT_DIR/../.." && pwd)}"
KB_DIR="${1:-$HOME/learning-kb}"
EXAMPLES="$REPO_ROOT/examples"

mkdir -p "$KB_DIR/inbox" "$KB_DIR/entries" "$KB_DIR/library"

copy_if_missing() {
  local src="$1" dest="$2"
  if [ -e "$dest" ]; then
    echo "skip existing: $dest"
  else
    cp "$src" "$dest"
    echo "created: $dest"
  fi
}

copy_if_missing "$EXAMPLES/profile.example.md" "$KB_DIR/profile.md"
copy_if_missing "$EXAMPLES/index.example.md" "$KB_DIR/index.md"
copy_if_missing "$EXAMPLES/.feishu.example.json" "$KB_DIR/.feishu.json"
copy_if_missing "$EXAMPLES/library/theme.example.md" "$KB_DIR/library/ai-agent.md"
copy_if_missing "$EXAMPLES/library/theme.example.md" "$KB_DIR/library/tools-oss.md"

if [ ! -f "$KB_DIR/inbox/README.md" ]; then
  cat > "$KB_DIR/inbox/README.md" <<'EOF'
# Inbox · 快速投放区

白天把截图 / 文件 / 链接 / note 丢到这里，晚上一句 `/learn`。

也可通过 iPhone「分享给 learning」存到 `iCloud 云盘/LearningInbox`，`/learn` 会自动抽取。
EOF
  echo "created: $KB_DIR/inbox/README.md"
fi

if [ ! -d "$KB_DIR/.git" ]; then
  git -C "$KB_DIR" init -q
  printf '%s\n' 'inbox/*' '!inbox/README.md' '.feishu.json' > "$KB_DIR/.gitignore"
  git -C "$KB_DIR" add -A
  git -C "$KB_DIR" -c user.name='learning-kb' -c user.email='kb@local' commit -qm 'init: learning-kb scaffold' || true
  echo "initialized git in $KB_DIR"
fi

ICLOUD="$HOME/Library/Mobile Documents/com~apple~CloudDocs"
if [ -d "$ICLOUD" ]; then
  mkdir -p "$ICLOUD/LearningInbox"
  echo "iCloud LearningInbox ready: $ICLOUD/LearningInbox"
else
  echo "warn: iCloud Drive not found; enable it if you want iPhone sync"
fi

echo "KB ready: $KB_DIR"
echo "Next: edit $KB_DIR/.feishu.json if you want Feishu mirroring"
echo "Then: register $REPO_ROOT/skill as 'learning-capture' in your Agent's skills directory"
