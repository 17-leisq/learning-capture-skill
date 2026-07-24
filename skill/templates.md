# Templates

learning-capture 用到的所有模板。skill 生成内容时严格参照这里的结构。

---

## 1. `entries/YYYY-MM-DD/digest.md` — 单次 learning 整理

```markdown
# 今天 Learning · {DATE}

来源：{一句话概述这批内容的来源，如"张小珺访谈#140 + X 若干帖"}

## 一、{主题分组名}

### 1. {条目标题}（{可选：时间点/出处}）

**原文要点：** {截图/链接里的核心信息，忠实转述}

**为什么值得记：** {对你的意义；与 profile 关注点的关联}

**与过去的关联：** {链接到 library 或此前 entry；没有则省略}

**我的 note 高亮：** {你标为重要/有启发的原话或提炼；没有 note 则整段省略}

**待办：** {待读/待试/待补，可省略}

---

## 主线（方便复习）
1. {跨条目主线一}
2. {跨条目主线二}

## 本次待办
- 待读：{...}
- 待试：{...}
- 待补：{...}
```

规则：
- 每条按 profile 里主题权重决定展开程度：高权重展开，低权重一两句带过。
- "我的 note 高亮" **只在用户提供了 note 时出现**，且尽量保留用户原话。
- 忠实转述截图内容，不编造；截图截断处标注"（截断）"并加入"待补"。
- 无 note 时不要把截图内容写成用户立场；需要推断时标「待确认」。

---

## 2. `library/<主题>.md` 追加条目

插入到 `<!-- entries-start -->` 与 `<!-- entries-end -->` 之间，最新在上。

```markdown
- **{要点/工具名}** — {一句话}
  - 来源：[{DATE}](../entries/{DATE}/digest.md){；原链接}
  - note：{我的高亮，可省略}
```

去重规则：若已有语义重复条目，合并而非新增，并在该条补一行 `- 又见 [{DATE}](...)`。

---

## 3. `index.md` 维护

- **时间线**：在 `<!-- timeline-start -->` 后插入最新一行：
  ```markdown
  - {DATE} — [{一句话主题}](entries/{DATE}/digest.md)
  ```
- **待办清单**：把本次 digest 的待读/待试/待补分别并入 `read/try/fill` 区块；完成项删除。
- 更新顶部 `<!-- last-updated: ... -->`。

---

## 4. `profile.md` 更新

只改标记区块内内容，保留注释标记：
- `themes`：根据本次内容与 note 微调权重（±1）。**无 note 时只允许弱调（最多 ±1，且要有明显主题聚集）**。
- `takes`：**仅当用户有明确 note/认可**时追加或强化。
- `signals`：从用户 note 里观察到的"什么算重要" → 提炼补充；无 note 不改。
- `style`：仅当用户表达了风格偏好时更新。
- `evolution`：有实质变化时追加一行 `- {DATE}：{一句话变化说明}`。
- 更新 `<!-- last-updated -->`，`profile-version` 有结构性变化时 +1。

个性化原则：`/learn` 开始先读 profile，用它决定**详略、措辞、高亮取舍**；结束再据本次 note 更新 profile，形成闭环。

---

## 5. 云端镜像

### 5-feishu. 飞书镜像（可选）
- 全部写进**同一篇**飞书知识库文档（目标由用户本地 `.feishu.json` 指定）。
- 排版：每个日期一个区块（`# 今天 Learning · {DATE}`）；最新日期在最上；跨日期之间 `---` 分隔线；同一天多次 `/learn` 合并进当天区块。
- 首次当天：`block_insert_after --block-id <page_id>`，content = digest 全文 + 末尾 `---`。
- 同天再次：`block_insert_after --block-id <当天 h1 id>`，content = 本次新增（无标题、无分隔线）。
- 详见 SKILL.md「飞书镜像」。

### 5-notion. Notion 镜像（备选）

### 5a. Learning Log database 一条记录
- 属性：`标题`={DATE 一句话主题}；`日期`={DATE}；`主题`={multi-select 命中的主题}；`来源`={来源概述}；`状态`=已整理。
- 页面正文：粘贴 `digest.md` 的主体（去掉 HTML 注释标记）。

### 5b. 「个人学习库」hub 页（/digest 综述推送）
```markdown
# 个人学习库 · {周期，如 2026-W30 / 2026-07}

## 主线
...
## 金句卡
...
## 我在变化的关注点
{基于 profile evolution 的观察}
```
