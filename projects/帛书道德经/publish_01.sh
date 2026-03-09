#!/bin/bash
# 发布帛书道德经第一篇

IMAGE='["/Users/suojianbin/.openclaw/workspace/projects/帛书道德经/帛书道德经封面 1.jpg"]'
TAGS='["道德经","帛书版","国学经典","智慧"]'
CONTENT='【原文】道可道，非常道。名可名，非常名。无名，万物之始也；有名，万物之母也。

【译文】道如果可以言说，就不是永恒的道。名如果可以命名，就不是永恒的名。无名，是天地的原始状态；有名，是万物的根源。

【心得】道是超越语言的终极真理。要理解道，既要从“无”的角度看它的神秘，也要从“有”的角度看它的表现。

#道德经 #帛书版 #国学经典 #智慧 #修身养性'

python3 /Users/suojianbin/.openclaw/workspace/tools/xiaohongshu/xhs_api_client.py publish \
    --title "第一章节 道可道 - 万物之始" \
    --content "$CONTENT" \
    --images "$IMAGE" \
    --tags "$TAGS"
