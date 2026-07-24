# iPhone 快捷指令：分享给 Learning

目标：通过系统分享面板把图片、文件、链接投放到：

`iCloud 云盘/LearningInbox`

Mac 上 `/learn` 会自动下载并归档。

**推荐两个快捷指令**（而不是强制每次写 note）：

| 快捷指令 | 场景 | 会不会弹 note |
|----------|------|----------------|
| **分享给 learning** | 只想快速截图收藏 | 否 |
| **分享给 Learning + Note** | 想记启发/重点 | 是（可留空） |

---

## 一、前置检查

1. iPhone 和 Mac 登录同一个 Apple ID。
2. 开启“iCloud 云盘/同步此 iPhone”。不要求开启“iCloud 云备份”。
3. 在“文件”App 的 `iCloud 云盘` 根目录创建文件夹 `LearningInbox`。
4. 免费 5 GB 即可；“无法备份 iPhone”通常只是整机备份空间不足，不代表云盘不可用。

---

## 二、快捷指令 A：分享给 learning（无 note，推荐默认）

1. 新建快捷指令，命名为「分享给 learning」。
2. 打开详情「在共享表单中显示」。接收类型保持「任何内容」。
3. 添加「从快捷指令输入获取 URL」。
4. 添加「如果」，条件：「URL 有任何值」。

结构：

```text
从共享表单接收输入
从快捷指令输入获取 URL
如果 URL 有任何值
  文本
  存储文件 → LearningInbox/link.txt
否则
  存储文件 → LearningInbox/（原文件名）
结束如果
显示通知：已存入 Learning
```

### 链接分支（如果）

**文本**内容（蓝色为变量，冒号用英文 `:`）：

```text
## [当前日期]
link: [URL]
note:
```

**存储文件**：

- 保存内容：文本
- 保存到：`iCloud 云盘/LearningInbox`
- 询问保存位置：关
- 子路径：`link.txt`
- 覆盖：关

> 已选中 `LearningInbox` 后，子路径不要再写 `LearningInbox/link.txt`（会套娃）。

### 图片/文件分支（否则）

- 保存内容：`输入快捷指令的信息`（不是 URL）
- 保存到：`iCloud 云盘/LearningInbox`
- 子路径：留空
- 询问/覆盖：关

### 通知

手打固定文字：`已存入 Learning`（不要选变量）。

---

## 三、快捷指令 B：分享给 Learning + Note（可选）

1. 复制「分享给 learning」。
2. 改名为「分享给 Learning + Note」。
3. 在最前面（获取 URL 之前）增加「请求输入」：
   - 提示：`一句话 note（可留空）`
   - 类型：文本

### 链接分支

文本改为：

```text
## [当前日期]
link: [URL]
note: [请求输入]
```

仍保存到 `LearningInbox/link.txt`（追加；若「存储文件」不支持追加，可改用「追加到文件」指向 `links.md`）。

### 图片/文件分支

1. 先「存储文件」保存 `输入快捷指令的信息` 到 `LearningInbox/`（子路径留空）。
2. 再「文本」：

```text
## [当前日期]
source: [输入快捷指令的信息 → 名称]
note: [请求输入]
```

3. 「追加到文件」→ `iCloud 云盘/LearningInbox/notes.md`（不存在则创建）。

这样 `/learn` 可用 `source` 文件名把 note 和图片关联起来。

**留空 note 时**：请求输入直接点完成即可，不阻塞流程；但会多一次弹窗——所以日常截图仍建议用快捷指令 A。

---

## 四、正确测试

不要在快捷指令编辑器里点播放（没有共享输入）。

- 图片：照片 → 分享 → 分享给 learning
- 带启发：照片 → 分享 → 分享给 Learning + Note
- 链接：Safari → 分享 → 对应快捷指令

成功标准：

1. 出现「已存入 Learning」。
2. `文件 → iCloud 云盘 → LearningInbox` 出现 `IMG_*` 或 `link.txt` / `notes.md`。
3. 不应出现套娃文件夹 `LearningInbox/LearningInbox`。

---

## 五、常见坑与修复

- **把 iCloud 云备份当成 iCloud 云盘**：本流程只依赖云盘。
- **保存到「我的 iPhone」**：Mac 收不到；必须 `iCloud 云盘`。
- **误选 Shortcuts 目录**：不是必需；标准路径是 `iCloud 云盘/LearningInbox`。
- **重复写文件夹名**：子路径套娃。
- **否则分支选了 URL**：应选「输入快捷指令的信息」。
- **变量选择模式卡死**：点右上角 `×`。
- **通知显示快捷指令名**：多半是点了播放，或通知内容绑了变量。
- **「可在设置中允许」**：从真实分享面板运行并允许；确认位置是 iCloud 云盘。
- **手机有、Mac 看不到**：云端占位未下载；`/learn` 会 `brctl download`。
- **强制 note 打断截图流**：拆成两个快捷指令，默认用不带 note 的。

---

## 六、给别人部署时的最短验收

1. 分享 1 张图片（无 note），确认 `LearningInbox` 出现图片。
2. 用 + Note 版本分享 1 张图并填写 note，确认 `notes.md` 有 `source` + `note`。
3. 分享 1 个网页，确认 `link.txt` / `links.md`。
4. Mac 执行 `/learn`，确认归档到 `entries/YYYY-MM-DD/raw/`，digest 更新。
