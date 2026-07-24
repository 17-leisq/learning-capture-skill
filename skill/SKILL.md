---
name: learning-capture
description: >-
  Capture daily learning (screenshots, source links, personal notes) into a local
  Markdown knowledge base and produce personalized, evolving Chinese summaries.
  Use when the user says /learn, /digest, "整理今天的 learning / 学习截图", "记到学习库",
  drops screenshots or links to review, or wants a weekly/monthly learning review.
  Reads screenshots via the image tool, maintains an evolving learner profile for
  personalization, and can mirror results to Feishu (飞书) docs via lark-cli
  (Notion as fallback).
---

# Learning Capture

把每天的学习输入（截图 / 原文链接 / 我的 note）录入本地知识库，产出「单次 learning 整理」和「不断进化的个人学习库」。核心是一个随 note 逐渐更新的 `profile.md`——它既指导本次整理的详略与措辞，又被本次 note 更新，形成个性化闭环。

## 关键路径

- 知识库根目录：`~/learning-kb/`（唯一真源，可 git 版本化）
- 个人模型：`~/learning-kb/profile.md`
- 投放区：`~/learning-kb/inbox/`
- 批次：`~/learning-kb/entries/YYYY-MM-DD/`（`raw/` + `digest.md`）
- 主题库：`~/learning-kb/library/<主题>.md`
- 索引：`~/learning-kb/index.md`
- 模板：本 skill 的 [templates.md](templates.md)
- iPhone 快捷指令安装/排错：[ios-shortcut-setup.md](ios-shortcut-setup.md)
- 归档脚本：本 skill 的 `scripts/new_batch.sh`
- 初始化脚本：本 skill 的 `scripts/init_kb.sh`
- 飞书镜像配置：`~/learning-kb/.feishu.json`（用户本地私有；见 `examples/.feishu.example.json`）

若 `~/learning-kb/` 不存在，先运行：

```bash
bash <skill-dir>/scripts/init_kb.sh
```

## 通用原则

- **语言中文**，保留英文术语（long-horizon、scaling law、context 等）。
- **忠实转述**截图内容，不编造；截断处标注"（截断）"并加入"待补"。
- 所有生成结构严格参照 [templates.md](templates.md)。
- 编辑带 `<!-- xxx-start/end -->` 标记的文件时，只改标记区块内内容，保留标记。
- 本地永远是真源；飞书/Notion 仅镜像，失败不阻塞本地流程。
- 运行时数据与 Skill 包必须解耦；飞书配置、知识库内容和个人笔记只写入用户配置的知识库目录。

## Note 规则（重要）

- note **永远可选**，不阻塞 `/learn`。
- **有 note**：可更新 takes / signals / 主题权重，并在 digest 写「我的 note 高亮」。
- **只有截图、无 note**：只弱更新主题权重（关注信号），**不把截图内容写成用户立场**；推断标记「待确认」。
- 对话中直接给出的 note（如 `/learn\nnote: ...`）与 `raw/notes.md` / `links.md` 同等有效。
- iPhone 侧推荐两个快捷指令：快速截图无弹窗；需要启发时用「+ Note」版本。详见 [ios-shortcut-setup.md](ios-shortcut-setup.md)。

---

## 命令 1：`/learn` — 录入 + 单次整理（主入口）

触发：用户说 `/learn`、"整理今天的 learning/截图"、或直接贴来截图/链接/note。

### 步骤

1. **建批次 + 归档**：运行
   ```bash
   bash <skill-dir>/scripts/new_batch.sh
   ```
   `<skill-dir>` 指当前 `SKILL.md` 所在目录；不要假设特定 Agent 的安装路径。
   脚本会先请求下载 `iCloud 云盘/LearningInbox` 的云端占位文件，再归档。解析输出拿到 `BATCH_DIR` / `RAW_DIR` / 图片清单 / notes 路径 / digest 是否已存在（存在则追加）。
   若用户是直接在对话里贴的图片/链接，也一并纳入本批次。

2. **读输入**（入口通吃：图片 / 文件 / 链接 / note）：
   - **图片**（IMAGES）：用 Read 逐张读，提取核心信息（谁说的、要点、时间点/出处）。
   - **文件**（FILES，pdf/docx/csv…）：PDF 用 Read 直接读；其它文本类文件用 Read；无法解析的二进制文件登记文件名 + 用户说明并加入"待补"。
   - **链接**（`raw/links.md`）：抓标题/要点（有网络工具则取，否则据用户描述记录并加入"待补"）。
   - **note**（`raw/notes.md` + `links.md` 内 note + 用户在对话中的话）：识别"哪些重要 / 什么启发"。若 `notes.md` 含 `source: <文件名>`，与同批次图片/文件关联。
   - 用户直接在对话里贴的图片/文件/链接/note 一并纳入本批次。

3. **读 profile 决定侧重**：读 `~/learning-kb/profile.md`，按 `themes` 权重决定每条展开程度、按 `signals`/`style` 决定高亮取舍与措辞。

4. **写 digest**：按 [templates.md](templates.md) §1 生成/追加 `entries/<DATE>/digest.md`。每条含：原文要点 → 为什么值得记 → 与过去关联 → 我的 note 高亮（仅有 note 时）→ 待办。

5. **更新 library**：按 [templates.md](templates.md) §2 把各条并入对应 `library/<主题>.md`，语义去重（重复则合并 + 加"又见"）。

6. **更新 index**：按 [templates.md](templates.md) §3 追加时间线一行、并入待办清单、刷新 last-updated。

7. **更新 profile（个性化回路）**：按 [templates.md](templates.md) §4 + 上面「Note 规则」。有 note 才强化 takes/signals；无 note 只弱调 themes。

8. **提交 + 镜像**：`cd ~/learning-kb && git add -A && git commit`（用 `-c user.name/-c user.email` 若未配置）。若存在有效 `~/learning-kb/.feishu.json`，自动镜像到飞书（见「飞书镜像」）；飞书不可用再询问 Notion。

9. **回话**：向用户简报本次整理（主线 + 待办 + profile 有何变化），并附 `digest.md` 路径。

---

## 命令 2：`/digest` — 回顾 / 重建学习库（出口）

触发：用户说 `/digest`、"给我做周/月综述"、"回顾一下学习库"。

### 步骤

1. 明确周期/主题（默认本周）。读该范围内 `entries/*/digest.md` + `profile.md`。
2. 生成综述：主线、金句卡、跨条目洞察、以及"你在变化的关注点"（基于 profile 的 evolution / themes 权重变化）。
3. 刷新 `library/` 聚合与 `index.md`。
4. 可选镜像到飞书 hub 文档或 Notion。
5. git 提交并向用户简报。

---

## 飞书镜像（可选，默认自动若已配置）

用 `lark-cli`（飞书 lark-* skill，身份 `--as user`）把整理结果同步进**一篇固定的飞书知识库文档**，**最新的放最前面（前向插入）**。失败只提示、不影响本地。命令加：

```bash
LARKSUITE_CLI_NO_UPDATE_NOTIFIER=1 LARKSUITE_CLI_NO_SKILLS_NOTIFIER=1
```

配置文件 `~/learning-kb/.feishu.json` 记录：`doc` / `page_id` / `doc_url` / `space_id` / `synced.<DATE>`。它属于部署环境的运行时状态，模板见项目 `examples/.feishu.example.json`。

### 前置
- `lark-cli auth status --json --verify`（`identities.user.available` 为 true 即可）。
- 未登录则按 lark-shared split-flow 引导 `lark-cli auth login --domain docs --domain drive`。
- 若 `.feishu.json` 仍是示例占位（含 `YOUR_`），跳过镜像并提示用户填写。

### 排版规则
一篇文档内：**每个日期一个区块**（`# 今天 Learning · <DATE>`）；**最新日期在最上**；**跨日期用 `---`**；**同一天多次 `/learn` 合并进当天区块**。

### 每次 `/learn`（在 `~/learning-kb` 下，用相对路径）
1. 读 `.feishu.json`；无效则跳过。
2. `docs +fetch --detail with-ids --scope outline`，找当天 h1。
3. 当天首次：
   ```bash
   { cat entries/<DATE>/digest.md; printf '\n\n---\n'; } | \
   lark-cli docs +update --as user --doc "<doc_url>" \
     --command block_insert_after --block-id "<page_id>" \
     --doc-format markdown --content -
   ```
4. 当天再次：`block_insert_after --block-id "<当天 h1 id>"`，只插入新增条目（无标题、无分隔线）。
5. 记 `synced.<DATE>.revision_id`，把 `doc_url` 告诉用户。

> 写入目标必须来自 `.feishu.json`；改目标前先与用户确认。不要新建 per-day 子文档，不要用 `append`。

---

## Notion 镜像（备选）

仅当飞书不可用、或用户明确要 Notion 时执行。使用 Notion MCP。首次定位/新建「Learning Log」database 与「个人学习库」hub，id 记到 `~/learning-kb/.notion.json`，作为部署环境的运行时状态。

---

## 首次使用引导

若这是第一次，在整理完第一批后告诉用户：

1. iPhone 用「分享给 learning」投放到 `iCloud 云盘/LearningInbox`，或把内容放进 `~/learning-kb/inbox/`。
2. 晚上一句 `/learn`。
3. 需要启发时用「分享给 Learning + Note」或在对话里写 `note: ...`。
4. 安装/排错快捷指令见 [ios-shortcut-setup.md](ios-shortcut-setup.md)。
