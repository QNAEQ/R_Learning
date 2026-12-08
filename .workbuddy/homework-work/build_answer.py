# -*- coding: utf-8 -*-
"""第11讲学生版 -> 已完成作答稿（逐行保留原稿，仅改动作答位置）"""
from pathlib import Path

SRC = Path(r"D:/UserFiles/Desktop/Computer/R_Learning/第11讲_数据清洗下_汇总宽长转换与表连接/第11讲_数据清洗下_汇总宽长转换与表连接_学生版.R")
DST = SRC.with_name(SRC.stem.replace("_学生版", "_学生版_已完成") + ".R")

text = SRC.read_bytes().decode("utf-8-sig")
EOL = "\r\n" if "\r\n" in text else "\n"
lines = [l.rstrip("\r\n") for l in text.splitlines()]

# ---------- 作答内容 ----------
REPL_UNIQUE = {
"# 我猜：margin = 1 时，行合计还是列合计为 1？ ____": [
"# 我猜：margin = 1 时，行合计还是列合计为 1？ 行合计为 1（本机实跑：经统2401 那一行",
"# 0.143 + 0.476 + 0.286 + 0.095 = 1；margin = 2 才是列合计为 1，见下一行）。",
],
"# 我猜：重复值第一次出现时会被标成 TRUE 吗？ ____": [
"# 我猜：重复值第一次出现时会被标成 TRUE 吗？ 不会——第一次出现标 FALSE，第二次（及以后）",
"# 再出现才标 TRUE（本机实跑：37 条里只有第 16、31 位是 TRUE，正是赵敏、宋佳各自第二次的签到）。",
],
"# ____（按本知识点的讲解独立写出代码）  # ★ 只有 35 个不同的学号！": [
"unique(签到$学号)",
"length(unique(签到$学号))      # 35 —— 只有 35 个不同的学号！",
],
"# ____（按本知识点的讲解独立写出代码）  # 重复了 2 条": [
"sum(duplicated(签到$学号))     # 2 —— 重复了 2 条",
],
"# ____（按本知识点的讲解独立写出代码）  # 整行完全相同才算重复": [
"nrow(unique(签到))                     # 写法 1：unique() 整表去重 -> 37（一条都没去掉）",
"签到[!duplicated(签到), ]              # 写法 2：!duplicated() 筛行 -> 还是 37 行",
"签到 %>% distinct() %>% nrow()         # 写法 3：distinct() 整表去重 -> 还是 37",
"# 三种整行去重全都「无效」：赵敏、宋佳的两次签到整行内容不同（签到时间不同），",
"# 整行完全相同才算重复的规则抓不到「同人重复」，所以必须按学号去重（见下方 distinct(学号, ...)）。",
],
"# ____（按本知识点的讲解独立写出代码；完成后保留对象 位置）": [
"位置 <- match(全班$学号, 签到_去重$学号)      # 完成后保留对象 位置（下面要用）",
],
"# ____（按本知识点的讲解独立写出代码）  # 第二个匹配不上，返回 NA": [
'match(c("王五", "王五 "), b)    # 3 NA —— 第二个带了个看不见的空格，匹配不上，返回 NA',
"#（本机实跑；本讲名单 / 签到 / 成绩三张表的真实姓名都没有空格，这里按讲解用 a、b 构造演示）",
],
"# ____（按本知识点的讲解独立写出代码）  # 41 行：赵一鸣、钱多多的成绩是 NA": [
"名单 %>% left_join(成绩 %>% select(-姓名, -性别), by = \"学号\") %>%",
"  filter(is.na(数学)) %>% select(学号, 姓名, 班级)    # 41 行里数学是 NA 的：赵一鸣、钱多多",
],
"# ____（按本知识点的讲解独立写出代码；完成后保留对象 长表）": [
"长表 <- 成绩 %>%",
"  pivot_longer(cols = c(语文, 数学, 英语),",
"               names_to  = \"科目\",",
"               values_to = \"分数\")",
],
"# ____（按本知识点的讲解独立写出代码；完成后保留对象 宽表）": [
"宽表 <- 长表 %>%",
"  pivot_wider(names_from  = 科目,",
"              values_from = 分数)",
],
"# 我猜：两张表都有姓名列，连接后的列名会怎样？ ____": [
"# 我猜：两张表都有姓名列，连接后的列名会怎样？ dplyr 自动加后缀：左表变 姓名.x、右表变 姓名.y",
"#（本机实跑 names 为：学号 姓名.x 性别 语文 数学 英语 姓名.y 生源地 班级 宿舍楼 辅导员）。",
],
}

# 独立书写占位（不带后缀）按出现顺序作答
BARE_QUEUE = [
# 1) 练习 3-1
(["match(a, b)     # 3 4 NA —— 返回结果长度与 a 相同；老大在 b 里找不到，返回 NA"], None, 0),
# 2) 练习 4-1
([
"合并_sfx <- left_join(成绩, 名单, by = \"学号\", suffix = c(\"_成绩\", \"_名单\"))",
"names(合并_sfx)    # 同名列变为：姓名_成绩（左表）、姓名_名单（右表），不再是 .x / .y",
], None, 0),
# 3) 练习 6-2（其后 3 行单独 # 一并填写）
([
"长表 %>%",
"  group_by(性别, 科目) %>%",
"  summarise(均分 = round(mean(分数, na.rm = TRUE), 1), .groups = \"drop\") %>%",
"  pivot_wider(names_from = 科目, values_from = 均分)",
], [
"#（本机实跑结果：2 行 4 列 —— 女 81.3 / 80.7 / 83.6，男 69.7 / 68.4 / 70.6）",
"# 三科横着比、男女两行竖着比，能直接贴进汇报",
], 3),
# 4) 练习 6-3（其后 5 行单独 # 一并填写）
([
"# ① 直接转：每个「班级 × 生源地」格子里有多名学生，格子装不下",
"合并 %>%",
"  filter(!is.na(班级)) %>%",
"  pivot_wider(id_cols = 班级, names_from = 生源地, values_from = 姓名)",
"# ② 标准顺序：先 group_by + summarise 把每个格子压成一个值，再 pivot_wider",
"合并 %>%",
"  filter(!is.na(班级)) %>%",
"  count(班级, 生源地) %>%",
"  pivot_wider(names_from = 生源地, values_from = n)",
], [
"#（本机实跑 tidyr 1.3.2：① 警告 Values from `姓名` are not uniquely identified，",
"#  同名格子塞成 <list>，姓名挤成一长串没法直接看）",
"#（② 得到 2 行 11 列的人数交叉表；「班级 × 生源地」有些组合没有学生，格子是 NA，",
"#  例如 经统2401 的新疆 / 河南 / 湖南）",
], 5),
]

# 动手题占位（在下方完成本题）按出现顺序作答
GENERIC_QUEUE = [
# 1) 练习 1-5
[
"sort(table(名单$生源地), decreasing = TRUE)              # 频数表：上海 12 人最多，湖南、新疆各 1 人",
"round(prop.table(table(名单$生源地)) * 100, 1)           # 百分比表：上海 29.3%、江苏 17.1%、浙江 14.6%……",
'round(prop.table(table(名单$生源地))["上海"] * 100, 1)    # 上海生源占比：29.3%（12 / 41 人）',
"table(名单$班级, 名单$生源地)                             # 「班级 × 生源地」交叉表：两个班上海各有 7 人、5 人",
],
# 2) 练习 2-4
[
"重复学号 <- 签到$学号[duplicated(签到$学号)]",
"签到 %>% filter(学号 %in% 重复学号) %>% arrange(学号)",
"# 签了两次的是：赵敏（2024030107，08:15 和 08:46 两次）、宋佳（2024030124，08:19 和 08:23 两次）",
"签到_最早 <- 签到 %>% arrange(签到时间) %>% distinct(学号, .keep_all = TRUE)        # 规则一：保留最早",
"签到_最晚 <- 签到 %>% arrange(desc(签到时间)) %>% distinct(学号, .keep_all = TRUE)  # 规则二：保留最晚",
"filter(签到_最早, 学号 %in% 重复学号)",
"filter(签到_最晚, 学号 %in% 重复学号)",
"# 两种规则只影响这两人：最早留 08:15 / 08:19，最晚留 08:46 / 08:23，其余 33 人不受影响。",
],
# 3) 练习 3-4
[
"sum(is.na(match(全班$学号, 签到_去重$学号)))          # 缺勤 5 人（与 nrow(缺勤) 一致）",
"缺勤                                                  # 刘洋、马超、罗敏、冯雪、于洋",
"round(nrow(签到_去重) / nrow(全班) * 100, 1)          # 出勤率 87.5（35 人实到 / 40 人全班）",
],
# 4) 练习 4-3（区域已有完整作答，占位换成核对结论）
[
"#（下方为本题完整作答；本机实跑核对：合并后 40 行；生源地 NA 1 人即杜鹃，与行内注释一致）",
],
# 5) 练习 5-2
[
"长表2 <- 成绩 %>%",
"  pivot_longer(cols = -c(学号, 姓名, 性别),    # 排除法：剩下的三列就是要竖起来的分数",
"               names_to = \"科目\", values_to = \"分数\")",
'长表2$科目 <- factor(长表2$科目, levels = c("语文", "数学", "英语"))',
"ggplot(长表2, aes(x = 科目, y = 分数, fill = 科目)) +",
"  geom_boxplot() +",
"  facet_wrap(~ 性别) +",
'  labs(title = "男女三科成绩分布", caption = "n = 118（吴倩缺语文、唐磊缺英语）") +',
"  theme_bw()",
"# 与回合 5.3 的图一致：120 个格子里有 2 格 NA（2 人缺考），箱线图自动剔除后 n = 118。",
],
# 6) 练习 6-4
[
"宽表2 <- 长表 %>% pivot_wider(names_from = 科目, values_from = 分数)",
"dim(宽表2)    # 40 行 6 列，和成绩表形状相同（转回去是可逆的）",
"# 「班级 × 科目」平均分交叉表：班级在名单表里，所以从合并表出发",
"合并 %>%",
"  filter(!is.na(班级)) %>%",
'  pivot_longer(cols = c(语文, 数学, 英语), names_to = "科目", values_to = "分数") %>%',
'  mutate(科目 = factor(科目, levels = c("语文", "数学", "英语"))) %>%   # 固定顺序（否则按拼音排）',
"  group_by(班级, 科目) %>%",
'  summarise(平均分 = round(mean(分数, na.rm = TRUE), 1), .groups = "drop") %>%',
"  pivot_wider(names_from = 科目, values_from = 平均分)",
"# 本机实跑：经统2401 语文 76 / 数学 75.3 / 英语 77.6；经统2402 语文 74.8 / 数学 73.1 / 英语 76.6",
],
]

INSERT_AFTER = {
"prop.table(名单$生源地) #试试这一行代码？说明什么问题？只能处理表格数据！": [
"#（本机实跑报错：invalid 'type' (character) of argument —— prop.table 只接受",
"#  table / 矩阵这类「表格」，不能直接喂向量；要先 table() 再 prop.table()，就像上面那行）",
],
"#   第 6 步　导出：把汇总结果存成 Excel": [
"# 本题完整作答（本机 R 4.6.1 实跑核对；答案写法按教材口径）",
"# 第 1 步　读入 + 体检",
'实习 <- read_xlsx("dirty_data.xlsx")        # 实习登记表：30 行 9 列',
"dim(实习)",
"str(实习)",
"colSums(is.na(实习))      # 真缺失 8 个：年龄 2、月补贴 2、满意度 4",
"# 假缺失：年龄带「岁」（20岁 / 21岁 / 23岁）、月补贴带逗号（3,000 / 4,200 / 6,500）与「面议」、",
"# 性别写成 F / M、联系电话有三种写法 —— 都是字符串混进数值列，必须清洗。",
"# 第 2 步　清洗",
"实习$姓名 <- trimws(实习$姓名)                                # 去空格（本机实跑：本表姓名本无空格，执行后无变化）",
'实习$年龄 <- as.numeric(sub("岁", "", 实习$年龄))             # 「20岁」变 20；真正的 NA 保持 NA（仍是 2 个）',
'实习$月补贴 <- as.numeric(gsub(",", "", 实习$月补贴))         # 「3,000」变 3000；「面议」变 NA（2 + 1 = 3 个）',
'实习$性别 <- ifelse(实习$性别 %in% c("F", "f"), "女",          # F / M 统一为 女 / 男',
'             ifelse(实习$性别 %in% c("M", "m"), "男", 实习$性别))',
"table(实习$性别)           # 男 16、女 14",
"sum(complete.cases(实习))  # 30 行里 23 行完全干净，其余含年龄 / 补贴 / 满意度的 NA",
"# 第 3 步　与成绩表按学号连接（右表去掉重复的姓名、性别列）",
"实习_合并 <- left_join(实习, 成绩 %>% select(-姓名, -性别), by = \"学号\")",
"dim(实习_合并)             # 30 行 12 列；sum(is.na(实习_合并$数学)) 为 0，30 人全部对上",
"# 第 4 步　汇总",
"实习_汇总 <- 实习_合并 %>%",
"  group_by(实习单位) %>%",
"  summarise(人数 = n(),",
"            平均月补贴 = round(mean(月补贴, na.rm = TRUE), 0),",
"            补贴实报人数 = sum(!is.na(月补贴)),",
"            平均数学 = round(mean(数学, na.rm = TRUE), 1),",
'            .groups = "drop") %>%',
"  arrange(-人数)",
"实习_汇总",
"# 上海海关技术中心 6 人 4500 87.8；中远海运集运 6 人 3000 63.8；德勤咨询 5 人 6000 71.4；",
"# 顺丰速运 5 人 3800 63.0；京东物流 4 人 4200 69.5；普华永道 4 人 6500 81.5",
"# 与素材包自带的 实习情况汇总.xlsx 成品样例逐格一致。",
"# 第 5 步　出图（reorder 按人数排序，coord_flip 横过来更好读）",
"实习_合并 %>%",
"  count(实习单位) %>%",
"  ggplot(aes(x = reorder(实习单位, n), y = n)) +",
'  geom_col(fill = "steelblue") + coord_flip() +',
'  labs(title = "各实习单位人数分布", x = NULL, y = "人数") + theme_bw()',
"# 第 6 步　导出（openxlsx 脚本开头已加载；重跑会覆盖素材包里的同名样例文件）",
'openxlsx::write.xlsx(实习_汇总, "实习情况汇总.xlsx")',
],
"#    (3) 用一句话解释：按行算和按列算，分别在回答什么问题？": [
"# 作答：",
'名单 <- read_xlsx("roster.xlsx")',
"# (1) 生源地频数表 + 百分比表（按人数降序）",
"tab <- sort(table(名单$生源地), decreasing = TRUE)",
"tab            # 上海 12  江苏 7  浙江 6  安徽 4  河南 3  山东 3  广东 2  四川 2  新疆 1  湖南 1",
"round(prop.table(tab) * 100, 1)   # 29.3 17.1 14.6 9.8 7.3 7.3 4.9 4.9 2.4 2.4",
"# (2) 「班级 × 宿舍楼」交叉表 + 行百分比 + 列百分比",
"t <- table(名单$班级, 名单$宿舍楼)",
"t              # 经统2401：东1=3 东2=10 西1=6 西2=2；经统2402：东1=2 东2=7 西1=3 西2=8",
"round(prop.table(t, 1), 3)   # 按行：每一行加起来是 1",
"round(prop.table(t, 2), 3)   # 按列：每一列加起来是 1",
"# (3) 一句话解释：",
"# 按行算（margin = 1）回答的是「每个班内部，各宿舍楼占多大比重」，分母是行合计（本班人数）；",
"# 按列算（margin = 2）回答的是「每栋宿舍楼内部，各班占多大比重」，分母是列合计（本楼人数）。",
],
"#    (3) 用 anti_join 再做一遍第 (1) 问，对比 match 和 anti_join 两种写法": [
"# 作答：",
'签到 <- read_xlsx("谁没来.xlsx", sheet = "今日签到")',
'全班 <- read_xlsx("谁没来.xlsx", sheet = "全班名单")',
"# (1) 找出重复签到的同学，用「保留最早一次」的规则去重",
"签到$学号[duplicated(签到$学号)]          # 2024030107 赵敏、2024030124 宋佳 各签了两次",
"签到_最早 <- 签到 %>%",
"  arrange(签到时间) %>%                   # 先按时间排好，保证每个学号的第一条就是最早那次",
"  distinct(学号, .keep_all = TRUE)",
"nrow(签到_最早)                           # 35 人",
"# (2) 出勤率",
"round(nrow(签到_最早) / nrow(全班) * 100, 1)    # 87.5（35 人实到 / 40 人全班）",
"# (3) 用 anti_join 再做一遍第 (1) 问：把「重复出现的后一条」从签到表里剔掉",
"签到_最早_aj <- 签到 %>%",
"  arrange(签到时间) %>%",
'  anti_join(签到 %>% filter(duplicated(学号)), by = c("学号", "签到时间"))',
"nrow(签到_最早_aj)                        # 35 行，与 distinct 版逐行一致（本机实跑 identical = TRUE）",
"# 对比 match 和 anti_join 两种写法（都用来回答「谁没来」）：",
"#   match 写法：match(全班$学号, 签到_最早$学号) 返回位置，再 is.na() 加索引才得到人；",
"#   anti_join 写法：直接返回「在全班名单、却不在签到表」的整行，一步到位、更好读。",
'全班 %>% anti_join(签到_最早_aj, by = "学号") %>% select(学号, 姓名)',
"# 两种写法结果一致：刘洋、马超、罗敏、冯雪、于洋 5 人缺勤。",
],
"#    (3) 算出各生源地（人数 ≥ 3 的）的三科平均分，画成分组柱状图": [
"# 作答：",
'成绩 <- read_xlsx("students.xlsx")',
'名单 <- read_xlsx("roster.xlsx")',
"# (1) 三种 join 各做一次，记录行数",
'nrow(left_join(成绩, 名单, by = "学号"))      # 40',
'nrow(inner_join(成绩, 名单, by = "学号"))     # 39',
'nrow(full_join(成绩, 名单, by = "学号"))      # 42',
"# (2) 行数为什么不一样：",
"#   left_join 以成绩表为准 -> 40 行：成绩表独有的杜鹃保留（名单表漏登她，生源地、班级是 NA），",
"#     名单独有的赵一鸣、钱多多不进来；",
"#   inner_join 只留两边都有的 -> 39 行：悄悄丢掉了杜鹃（丢数据不报错，最危险）；",
"#   full_join 谁都不丢 -> 42 行：把赵一鸣、钱多多补进来，他们的三科成绩是 NA。",
'anti_join(成绩, 名单, by = "学号") %>% select(学号, 姓名)    # 只在成绩表：杜鹃',
'anti_join(名单, 成绩, by = "学号") %>% select(学号, 姓名)    # 只在名单表：赵一鸣、钱多多',
"# (3) 各生源地（人数 >= 3 的）的三科平均分 + 分组柱状图",
'合并3 <- left_join(成绩, 名单 %>% select(-姓名), by = "学号")',
"生源地均分 <- 合并3 %>%",
"  group_by(生源地) %>%",
"  summarise(人数 = n(),",
"            语文 = round(mean(语文, na.rm = TRUE), 1),",
"            数学 = round(mean(数学, na.rm = TRUE), 1),",
'            英语 = round(mean(英语, na.rm = TRUE), 1), .groups = "drop") %>%',
"  filter(人数 >= 3)",
"生源地均分",
"# 本机实跑：上海 76.2/73.5/77.6；安徽 69.5/62.8/75.5；山东 82/82.7/84.3；",
"#           江苏 80.4/79/86.2；河南 70.3/68/67.7；浙江 76.3/77.8/72.8",
"生源地均分 %>%",
'  pivot_longer(cols = c(语文, 数学, 英语), names_to = "科目", values_to = "均分") %>%',
"  ggplot(aes(x = 生源地, y = 均分, fill = 科目)) +",
'  geom_col(position = "dodge") +',
'  labs(title = "各生源地三科平均分（人数 >= 3）", y = "平均分") + theme_bw()',
],
"# 【作业 4】 把合并后的表转成长格式，画出「生源地 × 科目」的分面箱线图。": [
"# 作答：",
'合并4 <- left_join(成绩, 名单 %>% select(-姓名), by = "学号")',
"合并4_长 <- 合并4 %>%",
"  select(学号, 姓名, 生源地, 语文, 数学, 英语) %>%",
'  pivot_longer(cols = c(语文, 数学, 英语), names_to = "科目", values_to = "分数") %>%',
'  mutate(科目 = factor(科目, levels = c("语文", "数学", "英语")))',
"ggplot(合并4_长, aes(x = 科目, y = 分数, fill = 科目)) +",
"  geom_boxplot() +",
"  facet_wrap(~ 生源地) +",
'  labs(title = "各生源地三科成绩分布") +',
"  theme_bw()",
],
"#    跑一遍 left_join，看看会发生什么，并说明这类事故在实际工作中怎么预防。": [
"# 作答：",
"# 构造：让名单表里某个「在成绩表里也有」的学号出现两次，比如 2024030101 张伟",
"名单_坏 <- rbind(名单, 名单 %>% filter(学号 == 成绩$学号[1]))",
"sum(duplicated(名单_坏$学号))       # 1 —— join 前一查就能查出来",
"坏合并 <- left_join(成绩, 名单_坏, by = \"学号\")",
"nrow(坏合并)                        # 41：比左表 40 行多出 1 行，且不报任何错",
"坏合并 %>% filter(学号 == 成绩$学号[1]) %>% select(学号, 姓名.x, 生源地, 班级)",
"# 张伟的成绩被原样贴了两遍：一个人变两行，后面 group_by + summarise 的",
"# 人数、均分全部被重复计入。",
"# 预防：",
"#   1) join 前检查右表 key 是否唯一：sum(duplicated(名单_坏$学号)) 必须等于 0；",
"#   2) join 后立刻 nrow() 与左表行数对账，变多了就说明右表 key 有重复；",
"#   3) 发现重复先用 distinct(学号, .keep_all = TRUE) 按业务规则保留一条，再连接。",
],
"# 今天我最不确定的一个点是：": [
"# ⚠【待确认-UN-001】课堂小结主观项｜线索：原稿此处留空｜需：学生本人填写",
],
"# 我卡住过的地方（哪个练习编号）：": [
"# ⚠【待确认-UN-002】课堂小结主观项｜线索：原稿此处留空｜需：学生本人填写",
],
}

BARE_MARK = "# ____（按本知识点的讲解独立写出代码）"
GENERIC_MARK = "# ____（在下方完成本题，并记录观察）"

out, i = [], 0
bare_i = generic_i = 0
unique_used = set()
insert_used = set()
while i < len(lines):
    line = lines[i]
    s = line.strip()
    # 插入锚点
    if s in INSERT_AFTER:
        out.append(line)
        out.extend(INSERT_AFTER[s])
        insert_used.add(s)
        i += 1
        continue
    # 前缀匹配的插入锚点（练习 1-2 报错演示）
    if s.startswith("prop.table(名单$生源地) #试试这一行代码"):
        out.append(line)
        out.extend(INSERT_AFTER["prop.table(名单$生源地) #试试这一行代码？说明什么问题？只能处理表格数据！"])
        insert_used.add(s)
        i += 1
        continue
    # 唯一内容替换
    if s in REPL_UNIQUE:
        out.extend(REPL_UNIQUE[s])
        unique_used.add(s)
        i += 1
        continue
    # 独立书写占位（按序）
    if s == BARE_MARK:
        code, fill, max_take = BARE_QUEUE[bare_i]
        bare_i += 1
        out.extend(code)
        i += 1
        if fill is not None:
            taken = 0
            while i < len(lines) and lines[i].strip() == "#" and taken < max_take:
                out.append(fill[taken] if taken < len(fill) else lines[i])
                taken += 1
                i += 1
        continue
    # 动手题占位（按序）
    if s == GENERIC_MARK:
        out.extend(GENERIC_QUEUE[generic_i])
        generic_i += 1
        i += 1
        continue
    out.append(line)
    i += 1

# ---------- 断言：所有操作都已命中 ----------
assert bare_i == len(BARE_QUEUE), f"bare 占位只消费了 {bare_i}/{len(BARE_QUEUE)}"
assert generic_i == len(GENERIC_QUEUE), f"generic 占位只消费了 {generic_i}/{len(GENERIC_QUEUE)}"
missing_u = set(REPL_UNIQUE) - unique_used
assert not missing_u, f"未命中的唯一替换：{missing_u}"
missing_i = set(INSERT_AFTER) - insert_used
assert not missing_i, f"未命中的插入锚点：{missing_i}"

with open(DST, "w", encoding="utf-8", newline="") as fh:
    fh.write(EOL.join(out) + EOL)
print(f"OK 已写出 {DST}")
print(f"原稿 {len(lines)} 行 -> 作答稿 {len(out)} 行")
