# Video Understanding · 视频理解 Skill

A Claude Code / Claudian skill that turns any video link or local media file into a digestible, visual Markdown note (summary + transcript + mind map). 一个把视频链接 / 本地视频变成「易于吸收、图文结合」的 Markdown 笔记的 Claude Code skill。

## 它能干嘛

发一个视频链接(或本地文件),自动产出一份结构化、带 Mermaid 图 + Obsidian callout 的 md 笔记,存到当前目录的 `视频解析/` 文件夹。

- **字幕优先**:有字幕(YouTube / 部分 B站)直接抓,免费、秒出
- **ASR 兜底**:没字幕的(抖音 / 小红书 / 本地)下载音频 → 智谱 GLM-ASR 转写(28s 自动分块,支持任意时长)
- **输出**:易于理解的 md 文档(一句话总结 + 全景图 + 逐要点 + TL;DR),用大白话 + 类比 + 真图,方便你真正吸收

## 支持平台

| 平台 | 状态 |
|------|------|
| YouTube | ✅ 字幕路径 |
| Bilibili / B站 | ✅ 实测可用 |
| Douyin / 抖音 | ✅ 通常可用(反爬猛,偶尔需 cookies) |
| Xiaohongshu / 小红书 | ⚠️ 有支持但反爬最狠,成功率较低 |
| 任意网站 / 本地文件 | ✅ 走 ASR |

## 安装

```bash
# 1. 克隆到 skills 目录
git clone https://github.com/MilkTeawithSoybeanMilkTast/video-understanding.git ~/.claude/skills/video-understanding

# 2. 检查依赖 + 配 key
bash ~/.claude/skills/video-understanding/scripts/setup.sh
```

**依赖**:yt-dlp(`python3 -m pip install --user yt-dlp`)、ffmpeg(`brew install ffmpeg`)、智谱 API key。

## 前置条件 & 成本

- **智谱 GLM-ASR 单独计费**(不在 coding-plan 内),需在 [bigmodel.cn](https://bigmodel.cn) 充值;**字幕路径不花钱**。
- 单次 API 限制 ≤25MB / ≤30s,脚本用 28s 自动分块处理,**任意时长都行**。
- 隐私:只把 28s 音频小块发给智谱,**完整视频不离开本地**;音频用完即删。

## 局限

- ASR 可能产生同音错字(专有名词),skill 在总结时会尽量校正。
- 固定 28s 分块偶尔切在句中(总结时平滑掉)。
- 小红书反爬,可能失败;失败可加 cookies / 用解析站拿直链兜底。

## License

MIT
