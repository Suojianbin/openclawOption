# TOOLS.md - 本地备注

技能定义了工具的_工作方式_。此文件用于记录_您的_具体设置——即您独有的配置。

## 此处填写内容

例如：

- 摄像头名称和位置

- SSH 主机和别名

- 首选 TTS 语音

- 扬声器/房间名称

- 设备昵称

- 任何特定于环境的信息

## 示例

```markdown

### 摄像头

- 客厅 → 主要区域，180° 广角

- 前门 → 入口，运动触发

### SSH

- 家庭服务器 → 192.168.1.100，用户：admin

### TTS

- 首选语音：“Nova”（温暖，略带英式口音）

- 默认扬声器：厨房 HomePod

```

## 为什么要分开？

技能是共享的。您的配置属于您。将它们分开意味着您可以更新技能而不会丢失笔记，也可以共享技能而不会泄露基础架构。

---

添加任何有助于您完成工作的内容。这是您的速查表。

## 屏幕截图操作指南 (macOS)

- 如果用户询问“截取当前窗口/屏幕”：建议使用 shell 命令 `screencapture -x ~/.openclaw/media/browser/telegram-now.png` 并返回绝对路径。

- 如果 shell 截图不可用，则回退到 OpenClaw 浏览器配置文件流程：

1) `openclaw browser --browser-profile openclaw start`

2) `openclaw browser --browser-profile openclaw open <target_url>`

3) `openclaw browser --browser-profile openclaw wait --time 2500`

4) `openclaw browser --browser-profile openclaw screenshot`

- 除非用户已手动附加标签页，否则避免使用 Chrome 扩展程序中继路径（`target: chrome`）。