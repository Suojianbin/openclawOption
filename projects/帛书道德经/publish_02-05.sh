#!/bin/bash
# 发布帛书道德经第 2-5 篇

IMAGE='["/Users/suojianbin/.openclaw/workspace/projects/帛书道德经/帛书道德经封面 1.jpg"]'
TAGS='["道德经","帛书版","国学经典","智慧"]'

# 第二篇
CONTENT2='【原文】天下皆知美之为美，斯恶已。皆知善之为善，斯不善已。故有无相生，难易相成，长短相形，高下相盈，音声相和，前后相随。

【译文】天下人都知道美之所以为美，丑的观念就产生了。都知道善之所以为善，不善的观念就产生了。所以有无相互依存，难易相互成就，长短相互比较，高下相互补充，声音相互调和，前后相互跟随。

【心得】美丑、善恶、有无、难易，都是相对的概念。圣人懂得顺应自然，不强制干预，不居功自傲。

#道德经 #帛书版 #国学经典 #相对论 #辩证思维'
python3 /Users/suojianbin/.openclaw/workspace/tools/xiaohongshu/xhs_api_client.py publish --title "第二章节 天下皆知美之为美 - 相对论" --content "$CONTENT2" --images "$IMAGE" --tags "$TAGS"

sleep 10

# 第三篇
CONTENT3='【原文】不尚贤，使民不争。不贵难得之货，使民不为盗。不见可欲，使民心不乱。是以圣人之治也，虚其心，实其腹，弱其志，强其骨。恒使民无知无欲也。

【译文】不推崇贤能，使人民不争竞。不珍视难得的财物，使人民不做盗贼。不展示引起欲望的东西，使人民的心思不混乱。因此圣人治理天下，净化人民的心灵，满足人民的生活，减弱人民的野心，增强人民的体魄。

【心得】真正的治理不是靠推崇、奖惩，而是让人民回归本真，少争竞、少欲望。满足基本需求，保持内心的平静。

#道德经 #帛书版 #国学经典 #无为而治 #社会治理'
python3 /Users/suojianbin/.openclaw/workspace/tools/xiaohongshu/xhs_api_client.py publish --title "第三章节 不尚贤 - 无为而治" --content "$CONTENT3" --images "$IMAGE" --tags "$TAGS"

sleep 10

# 第四篇
CONTENT4='【原文】道冲而用之或不盈，渊兮似万物之宗。锉其锐，解其纷，和其光，同其尘，湛兮似或存。吾不知谁之子，象帝之先。

【译文】道是虚空而作用却无穷尽，像深渊一样，似乎是万物的本源。它消磨锐气，消解纷扰，含敛光芒，混同尘世，深奥玄妙而存在。我不知道它是谁产生的，好像在上帝之前就存在了。

【心得】道的特点是虚而不盈，不张扬、不争执，却有着无穷的力量。它包容万物，消融对立，与世俗融合却不失本质。

#道德经 #帛书版 #国学经典 #道的本质 #不盈之德'
python3 /Users/suojianbin/.openclaw/workspace/tools/xiaohongshu/xhs_api_client.py publish --title "第四章节 道冲而用之 - 不盈之德" --content "$CONTENT4" --images "$IMAGE" --tags "$TAGS"

sleep 10

# 第五篇
CONTENT5='【原文】天地不仁，以万物为刍狗。圣人不仁，以百姓为刍狗。天地之间，其犹橐籥乎？虚而不屈，动而愈出。多闻数穷，不若守于中。

【译文】天地不偏心，把万物都看作刍狗一样平等。圣人不偏心，把百姓都看作刍狗一样平等。天地之间，就像风箱一样吗？空虚却不会穷尽，越鼓动风越多。话说多了很快会陷入困境，不如保持虚静。

【心得】"刍狗"是古代祭祀用的草扎狗，用完即弃。天地对万物一视同仁，没有偏爱，这是最大的公平。人也应该效法天地，少说多做，守持内心的虚静。

#道德经 #帛书版 #国学经典 #天地不仁 #自然之道'
python3 /Users/suojianbin/.openclaw/workspace/tools/xiaohongshu/xhs_api_client.py publish --title "第五章节 天地不仁 - 自然之道" --content "$CONTENT5" --images "$IMAGE" --tags "$TAGS"

echo "完成 5 篇发布！"
