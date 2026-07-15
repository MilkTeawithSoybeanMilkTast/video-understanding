---
name: video-understanding
description: Summarize, transcribe, and understand video/audio content from any link (YouTube, Bilibili/B站, Douyin/抖音, Xiaohongshu/小红书, or any site) or local media file, and save the result as a digestible Markdown note. Use this skill whenever the user shares a video/audio URL or file and wants to know what's in it — summarize it, extract the transcript/text/文案, take notes, make a mind map / 思维导图, translate, or pull out key points and action items. Trigger on phrases like 总结视频 / 视频讲了什么 / 整理这个视频 / 帮我看下这个视频 / transcribe this video / what does this video say, or any time a video or audio link/file appears alongside a request to process it — even if the word "video" is not used.
---

# Video Understanding

Turn any video link or local media file into a transcript, then **write a digestible, visual Markdown note** the user can read later to actually absorb the content. Built for talking-head / explainer content (lectures, tutorials, podcasts, talks).

The user reads these notes to learn — so optimize for human absorption, not for completeness. Distill, visualize, and explain the *why*.

## How it works (two paths)

The bundled `scripts/video2text` picks the cheaper path automatically:

1. **Subtitle path (free, instant)** — if the source has captions (most YouTube, many B站), it grabs the subtitle text directly. No audio download, no transcription cost.
2. **ASR path (cheap, handles anything)** — otherwise it downloads the **audio only** (not the video), splits it into ≤28s chunks, transcribes each via Zhipu GLM-ASR-2512 in parallel, and stitches them back together. The API's per-call 30s limit is never a problem, no matter the video length.

## Prerequisites — check on first use

```bash
bash ~/.claude/skills/video-understanding/scripts/setup.sh
```

Reports yt-dlp, ffmpeg, and the Zhipu ASR key (`~/.config/zhipu-asr/key`). If missing:
- **yt-dlp**: `python3 -m pip install --user yt-dlp`
- **ffmpeg**: `brew install ffmpeg`
- **Zhipu key**: `mkdir -p ~/.config/zhipu-asr && printf '%s' 'YOUR_KEY' > ~/.config/zhipu-asr/key && chmod 600 ~/.config/zhipu-asr/key`
  - GLM-ASR is **billed separately** from any coding-plan. If ASR returns `{"error":{"code":"1113",...余额不足}}`, the account needs ASR credit at bigmodel.cn. (Subtitle path never needs this.)

## Core workflow

1. **Get the transcript.**
   ```bash
   ~/.claude/skills/video-understanding/scripts/video2text "<url-or-path>" -o /tmp/vt.txt
   ```
   Add `--asr` to skip subtitles and force transcription (when auto-captions are garbage). For long videos this takes a bit — tell the user what's happening.
2. **Get the title** (URL only): `yt-dlp --print "%(title)s" "<url>"`. For a local file, use the filename without extension. Also grab duration/uploader if you want them in the header.
3. **Ask user if they want to save as a markdown document** — Before writing the note, ALWAYS ask: "是否需要将这个视频解析沉淀成 Markdown 文档保存？(y/n)"
   - If user answers "y" or "yes": proceed to step 4
   - If user answers "n" or "no": just summarize the content in chat without creating a file
   - If user wants a temporary look only, this is the exit point — no file created
4. **If user confirmed saving, ask for category** — Ask: "请选择文档分类：
   - 1: 知识类（需要学习的知识点、技术内容）
   - 2: 其他/通用类（演讲、趋势、杂项等）
   (直接输入数字或类别名称)"
5. **Write the note** per the Output spec below, using the category folder. The file is the deliverable — give the user the path when done. A short confirmation in chat is fine; don't dump the whole doc into chat.

## Output — write a digestible Markdown note

**Location:** a `视频解析/` folder in the current working directory (in Claudian this is the Obsidian vault root), with **two subdirectories by category**:
- `视频解析/知识/` — for technical knowledge, concepts, interview prep, tutorials
- `视频解析/其他/` — for talks, trends, general content, misc

**Create the category folder if it doesn't exist.**

**Filename:** the video title, sanitized (strip `/ \ : * ? " < > |`), + `.md`. So: `视频解析/<category>/<safe-title>.md`.

**Example paths:**
- `视频解析/知识/React性能优化原理.md`
- `视频解析/知识/常见排序算法详解.md`
- `视频解析/其他/TED-演讲-人工智能的未来.md`
- `视频解析/其他/2024前端技术趋势.md`

### Required document structure

```
# <video title>

> 🔗 视频链接:<the url>
> 📺 <平台 / UP主 / 时长>   ← 只写你确实知道的字段

## 一句话先看懂
<1–2 句,用大白话讲这视频最核心的一句话。让读者 10 秒抓到要点>

## 这视频在讲什么
<2–4 句背景,然后一张 Mermaid 全景图(整体结构/流程),让读者先有框架>

## 逐个要点
### <要点标题>
<大白话解释;需要时配小表格 / 小图 / callout>
…(每个要点一个小节)

## 记住这几条就够了
- <3 条 TL;DR,最强提炼>
```

Adapt the middle to the content type: how-to 加流程图、对比内容用表格、有坑就加 `> [!warning]`。

### 写作原则 — 易于理解 + 图文结合

读者是要把内容**吸收进脑子里**的人,不是来读报告的。一切为"好懂"服务:

- **先大局后细节。** 永远先给"一句话先看懂" + 全景图,再展开。先搭框架,再挂细节。
- **大白话 + 类比。** 每个新概念第一次出现时,用生活化的比喻解释。讲清"为什么",而不只是"是什么"。
- **图文结合——优先用 Mermaid。** Obsidian 原生渲染 Mermaid,用真正的图替代文字墙:
  - 流程 / 步骤 → `flowchart`
  - 结构 / 分类 / 脑图 → `mindmap`
  - 对话 / 时序 → `sequenceDiagram`
  - 对比 → Markdown 表格 + callout
- **视觉分层。** 用 Obsidian callout(`> [!note]` `> [!tip]` `> [!important]` `> [!warning]` `> [!example]`)让重点和坑跳出来。每段**加粗**那句承重的话。段落保持 2–4 行。
- **控制密度。** 不要把转写稿搬进去——要**蒸馏**。某节不能帮读者理解就砍掉。好笔记比转写稿短。
- **语言匹配。** 视频什么语言,笔记就什么语言(中文进→中文出),除非用户另要求。
- **纠专有名词。** 默默修正 ASR 的同音错字(通义听悟,不是"通义听物";栗氪聊AI,不是"立克聊爱")。

### Mermaid 示例(可直接抄)

全景结构图:
```mermaid
flowchart LR
  A[输入] --> B[处理] --> C[输出]
```

要点脑图:
```mermaid
mindmap
  root((主题))
    要点A
      细节1
      细节2
    要点B
```

## Optional enhancements — offer when useful

Beyond the standard note, you can also produce on request:
- **独立思维导图文件** — a standalone `.md` with a full Mermaid `mindmap` (the note already has a big-picture diagram; this is a deeper one).
- **双语版** — side-by-side / interleaved translation note.
- **纯行动项** — decisions + to-dos only (good for meetings/talks).
- **完整原文** — the cleaned transcript saved alongside (`视频解析/<title>-原文.md`), for when they want the raw text too.

> 关于"图":目前"图文结合"的"图"= Mermaid 图 + 表格 + callout(纯文本渲染)。若要嵌入视频真实画面/截图(网课 PPT 等),需要视觉层升级(ffmpeg 抽关键帧 + 视觉模型),目前未实现——可向用户提及这是可选升级。

## Quality, cost & privacy notes

- **Cost**: subtitle path free; ASR ~¥0.0x/minute (very cheap). No daily cap.
- **Privacy**: only ≤28s audio chunks go to Zhipu; full video never leaves the machine; audio is temp-deleted after transcription.
- **ASR limits**: ≤25MB & ≤30s per call — handled by 28s auto-chunking.
- **Mid-sentence cuts**: fixed 28s chunking occasionally splits a sentence; smooth over when summarizing.
- **Local files**: `video2text /path/to/file.mp4` (or `.mp3`, `.m4a`, …) transcribes directly.

## Script reference

- `scripts/video2text <url|file> [-o out] [--asr]` — orchestrator (subtitle-first, ASR fallback).
- `scripts/zhipu-asr <file>` — transcribe one media file via GLM-ASR (auto-chunked, parallel). Usable standalone.
- `scripts/setup.sh` — dependency + key checker.
