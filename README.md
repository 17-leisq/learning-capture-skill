# learning-capture

一个可移植的 Agent Skill：把每天的学习截图、链接、文件与可选 note 整理成持续演化的个人知识库，并支持 iCloud 收集与飞书镜像。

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

- **入口**：截图、文件、链接、可选 note（iPhone 快捷指令或 Agent 对话）
- **出口**：单次 `digest.md` + 主题库 `library/` + 进化中的 `profile.md`
- **个性化**：有 note 才强化观点；只有截图时只弱更新关注主题
- **飞书镜像**：同一篇文档、最新在上、同日合并、跨日 `---` 分隔（可选）

## 项目结构

```text
learning-capture-skill/
├── skill/                      # 可分发的 Agent Skill
│   ├── SKILL.md
│   ├── templates.md
│   ├── ios-shortcut-setup.md
│   └── scripts/
│       ├── init_kb.sh
│       └── new_batch.sh
├── examples/                   # 知识库 / 飞书配置示例（无个人 token）
└── README.md
```

运行时数据与 Skill 包解耦：知识库默认位于 `~/learning-kb/`，也可通过参数或环境变量配置。Skill 只维护工作流与模板，不绑定具体用户的数据和云端目标。

## 安装

### 1. 获取项目

```bash
git clone https://github.com/17-leisq/learning-capture-skill.git
cd learning-capture-skill
```

### 2. 初始化知识库

```bash
bash skill/scripts/init_kb.sh
```

会创建 `~/learning-kb/` 骨架，并尝试创建 `iCloud 云盘/LearningInbox`。

### 3. 注册 Skill

将 `skill/` 复制或软链接到所用 Agent 的 skills 目录，并命名为 `learning-capture`。不同 Agent 的技能目录不同，请按宿主环境的约定安装。

注册完成后，对 Agent 说 `/learn` 或「整理今天的 learning」即可。

### 4.（可选）飞书镜像

1. 安装并登录 `lark-cli`（配合飞书 lark-* skills）。
2. 复制并编辑：

```bash
cp examples/.feishu.example.json ~/learning-kb/.feishu.json
```

填入你的 wiki 文档 `doc_url` / `page_id` 等。  
配置文件属于运行时状态，应由部署环境独立管理。

### 5.（可选）iPhone 快捷指令

见 [skill/ios-shortcut-setup.md](skill/ios-shortcut-setup.md)。

推荐两个入口：

- **分享给 learning**：只截图，不弹 note
- **分享给 Learning + Note**：需要启发时再用

## 日常用法

1. 白天：手机分享到 `LearningInbox`，或拖文件到 `~/learning-kb/inbox/`
2. 晚上：对 Agent 说 `/learn`
3. 周/月回顾：说 `/digest`

对话里临时加 note：

```text
/learn
note: 我觉得这里重要的是……
```

## 设计取舍

| 项 | 选择 |
|----|------|
| 形态 | 可移植 Agent Skill |
| 真源 | 本地 Markdown + git |
| 手机桥 | iCloud Drive `LearningInbox` |
| note | 可选；默认快捷指令不打断截图 |
| 云端 | 飞书单文档前向插入（可选） |

## 开发 / 贡献

建议在开发环境中将 Agent 的技能目录软链接到本项目 `skill/`，以便实时验证修改。提交前请确认：

- [ ] 不包含部署环境的飞书凭证、目标文档或个人学习内容
- [ ] `SKILL.md` < 500 行
- [ ] 脚本可执行：`chmod +x skill/scripts/*.sh`

## License

MIT
