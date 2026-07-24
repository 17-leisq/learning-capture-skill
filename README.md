# learning-capture

Cursor Agent Skill：把每天的学习截图 / 链接 / note 整理成个性化学习库，并可镜像到飞书文档。

```text
iPhone 分享 / 本地 inbox
        ↓
  ~/learning-kb/   ← 本地真源
        ↓
   /learn 整理
        ↓
 digest + library + profile
        ↓
 飞书 Always Day 1（可选）
```

## 功能

- **入口**：截图、文件、链接、可选 note（iPhone 快捷指令或 Cursor 对话）
- **出口**：单次 `digest.md` + 主题库 `library/` + 进化中的 `profile.md`
- **个性化**：有 note 才强化观点；只有截图时只弱更新关注主题
- **飞书镜像**：同一篇文档、最新在上、同日合并、跨日 `---` 分隔（可选）

## 仓库结构

```text
learning-capture-skill/
├── skill/                      # 安装到 Cursor 的 skill
│   ├── SKILL.md
│   ├── templates.md
│   ├── ios-shortcut-setup.md
│   └── scripts/
│       ├── init_kb.sh
│       └── new_batch.sh
├── examples/                   # 知识库 / 飞书配置示例（无个人 token）
└── README.md
```

用户的学习数据在 **`~/learning-kb/`**（不在本仓库），避免把私人笔记推上 GitHub。

## 安装

### 1. Clone

```bash
git clone https://github.com/<you>/learning-capture-skill.git
cd learning-capture-skill
```

### 2. 初始化知识库

```bash
bash skill/scripts/init_kb.sh
```

会创建 `~/learning-kb/` 骨架，并尝试创建 `iCloud 云盘/LearningInbox`。

### 3. 安装为 Cursor 个人 Skill

```bash
mkdir -p ~/.cursor/skills
ln -sfn "$(pwd)/skill" ~/.cursor/skills/learning-capture
```

之后在 Cursor 里说 `/learn` 或「整理今天的 learning」即可。

### 4.（可选）飞书镜像

1. 安装并登录 `lark-cli`（配合飞书 lark-* skills）。
2. 复制并编辑：

```bash
cp examples/.feishu.example.json ~/learning-kb/.feishu.json
```

填入你的 wiki 文档 `doc_url` / `page_id` 等。  
**不要**把填好的 `.feishu.json` 提交进本仓库。

### 5.（可选）iPhone 快捷指令

见 [skill/ios-shortcut-setup.md](skill/ios-shortcut-setup.md)。

推荐两个入口：

- **分享给 learning**：只截图，不弹 note
- **分享给 Learning + Note**：需要启发时再用

## 日常用法

1. 白天：手机分享到 `LearningInbox`，或拖文件到 `~/learning-kb/inbox/`
2. 晚上：在 Cursor 说 `/learn`
3. 周/月回顾：说 `/digest`

对话里临时加 note：

```text
/learn
note: 我觉得这里重要的是……
```

## 设计取舍

| 项 | 选择 |
|----|------|
| 形态 | Cursor Skill（非独立 App） |
| 真源 | 本地 Markdown + git |
| 手机桥 | iCloud Drive `LearningInbox` |
| note | 可选；默认快捷指令不打断截图 |
| 云端 | 飞书单文档前向插入（可选） |

## 开发 / 贡献

改 `skill/` 后，已 symlink 的本机 Cursor 会立刻用到新版本。  
提交前请确认：

- [ ] 无个人飞书 token / 私人 digest
- [ ] `SKILL.md` < 500 行
- [ ] 脚本可执行：`chmod +x skill/scripts/*.sh`

## License

MIT
