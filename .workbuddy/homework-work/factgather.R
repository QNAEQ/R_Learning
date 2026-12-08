# 第11讲 答案事实收集（本机 R 4.6.1 实跑；答案写法仍按教材口径）
setwd("D:/UserFiles/Desktop/Computer/R_Learning/第11讲_数据清洗下_汇总宽长转换与表连接")
suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(readxl); library(ggplot2); library(openxlsx)
})
cat("R:", R.version.string,
    "| tidyr", as.character(packageVersion("tidyr")),
    "| dplyr", as.character(packageVersion("dplyr")),
    "| readxl", as.character(packageVersion("readxl")),
    "| openxlsx", as.character(packageVersion("openxlsx")), "\n\n")

sep <- function(t) cat("\n##########", t, "##########\n")

## ============ 文件结构总览 ============
sep("文件结构")
for (f in c("roster.xlsx", "谁没来.xlsx", "students.xlsx", "dirty_data.xlsx", "实习情况汇总.xlsx")) {
  cat("=====", f, "=====\n")
  for (s in excel_sheets(f)) {
    d <- read_excel(f, sheet = s)
    cat("sheet:", s, "| dim:", nrow(d), "x", ncol(d),
        "| cols:", paste(names(d), collapse = ", "), "\n")
    print(as.data.frame(head(d, 3)))
  }
  cat("\n")
}

## ============ 回合 1 ============
sep("回合1 名单")
名单 <- read_excel("roster.xlsx")
cat("dim(名单):", dim(名单), "\n")
print(table(名单$生源地))
print(sort(table(名单$生源地), decreasing = TRUE))
比例 <- prop.table(table(名单$生源地))
print(round(比例, 3))
print(round(sort(比例, decreasing = TRUE) * 100, 1))
if ("上海" %in% names(比例)) cat("上海生源占比 %:", round(比例["上海"] * 100, 2), "\n")
t <- table(名单$班级, 名单$宿舍楼); print(t)
cat("不写 margin（占总人数）：\n"); print(round(prop.table(t), 3))
cat("margin=1：\n"); print(round(prop.table(t, 1), 3))
cat("margin=2：\n"); print(round(prop.table(t, 2), 3))
print(名单 %>% count(生源地, sort = TRUE))
print(table(名单$班级, 名单$生源地))          # 练习 1-5 交叉表
print(table(名单$宿舍楼))
cat("名单 姓名/学号 unique:", nrow(distinct(名单, 学号)), nrow(distinct(名单, 姓名)), "\n")

## 回合 1 的报错演示（练习 1-2 行 88）
sep("prop.table 作用于向量")
e <- tryCatch(prop.table(名单$生源地), error = function(e) conditionMessage(e))
cat("报错原文：", e, "\n")

## ============ 回合 2 ============
sep("回合2 签到")
签到 <- read_excel("谁没来.xlsx", sheet = "今日签到")
全班 <- read_excel("谁没来.xlsx", sheet = "全班名单")
cat("dim(签到):", dim(签到), "| dim(全班):", dim(全班), "\n")
print(duplicated(签到$学号))
cat("sum(duplicated):", sum(duplicated(签到$学号)), "\n")
cat("length(unique(签到$学号)):", length(unique(签到$学号)), "\n")
cat("unique(签到$姓名):", paste(unique(签到$姓名), collapse = ", "), "\n")
print(as.data.frame(签到[duplicated(签到$学号), ]))
重复学号 <- 签到$学号[duplicated(签到$学号)]
print(as.data.frame(签到 %>% filter(学号 %in% 重复学号) %>% arrange(学号)))
cat("整行重复条数 sum(duplicated(签到)):", sum(duplicated(as.data.frame(签到))), "\n")
cat("distinct() 整表 nrow:", 签到 %>% distinct() %>% nrow(), "\n")
签到_去重 <- 签到 %>% distinct(学号, .keep_all = TRUE)
cat("nrow(签到_去重):", nrow(签到_去重), "\n")
cat("保留最早(重复者的两条)：\n")
print(as.data.frame(签到 %>% arrange(签到时间) %>% distinct(学号, .keep_all = TRUE) %>%
                      filter(学号 %in% 重复学号)))
cat("保留最晚(重复者的两条)：\n")
print(as.data.frame(签到 %>% arrange(desc(签到时间)) %>% distinct(学号, .keep_all = TRUE) %>%
                      filter(学号 %in% 重复学号)))

## ============ 回合 3 ============
sep("回合3 谁没来")
位置 <- match(全班$学号, 签到_去重$学号)
print(位置)
缺勤 <- 全班[is.na(位置), ]
print(as.data.frame(缺勤)); cat("nrow(缺勤):", nrow(缺勤), "\n")
cat("出勤率 %:", round(nrow(签到_去重) / nrow(全班) * 100, 1), "\n")
print(as.data.frame(全班[!(全班$学号 %in% 签到_去重$学号), ]))
a <- c("王五", "赵六", "老大"); b <- c("张三", "李四", "王五", "赵六")
cat("match(a,b):", match(a, b), "\n")
cat("match(a,b,nomatch=0):", match(a, b, nomatch = 0), "\n")
cat("match(c('王五','王五 '),b):", match(c("王五", "王五 "), b), "\n")
## 查各表姓名是否带空格（练习 3-3 取证）
for (nm in list(全班 = 全班$姓名, 签到 = 签到$姓名)) {
  bad <- nm[grepl("\\s", nm)]
  cat("带空格姓名:", if (length(bad)) paste0(bad, collapse = " | ") else "(无)", "\n")
}
全班 %>% anti_join(签到_去重, by = "学号") %>% select(学号, 姓名) %>% print()

## ============ 回合 4 ============
sep("回合4 连接")
成绩 <- read_excel("students.xlsx")
cat("dim(成绩):", dim(成绩), "| cols:", paste(names(成绩), collapse = ", "), "\n")
cat("成绩缺失：\n"); print(colSums(is.na(as.data.frame(成绩))))
print(as.data.frame(成绩 %>% filter(is.na(语文) | is.na(数学) | is.na(英语)) %>%
                      select(学号, 姓名, 性别, 语文, 数学, 英语)))
cat("成绩姓名带空格:", paste(成绩$姓名[grepl("\\s", 成绩$姓名)], collapse = " | "), "\n")
合并1 <- left_join(成绩, 名单, by = "学号")
cat("dim(合并1):", dim(合并1), "\n")
cat("names(合并1):", paste(names(合并1), collapse = ", "), "\n")
print(as.data.frame(合并1 %>% select(学号, 姓名.x, 姓名.y, 语文, 生源地, 班级) %>% head(3)))
合并2 <- left_join(成绩, 名单, by = "学号", suffix = c("_成绩", "_名单"))
cat("names(合并2):", paste(names(合并2), collapse = ", "), "\n")
合并 <- left_join(成绩, 名单 %>% select(-姓名), by = "学号")
cat("dim(合并):", dim(合并), "| 生源地NA:", sum(is.na(合并$生源地)), "\n")
print(as.data.frame(合并 %>% filter(is.na(生源地)) %>% select(学号, 姓名, 语文, 生源地)))
cat("left_join(名单,成绩无姓名性别) 行数:",
    left_join(名单, 成绩 %>% select(-姓名, -性别), by = "学号") %>% nrow(), "\n")
print(left_join(名单, 成绩 %>% select(-姓名, -性别), by = "学号") %>%
        filter(is.na(数学)) %>% select(学号, 姓名, 班级))
cat("inner:", inner_join(成绩, 名单, by = "学号") %>% nrow(),
    "| full:", full_join(成绩, 名单, by = "学号") %>% nrow(), "\n")
print(as.data.frame(anti_join(成绩, 名单, by = "学号") %>% select(学号, 姓名)))
print(as.data.frame(anti_join(名单, 成绩, by = "学号") %>% select(学号, 姓名)))
cat("生源地汇总(人数>=3)：\n")
print(合并 %>% group_by(生源地) %>%
        summarise(人数 = n(), 数学均分 = round(mean(数学, na.rm = TRUE), 1), .groups = "drop") %>%
        filter(人数 >= 3) %>% arrange(-数学均分))
cat("班级三科均分：\n")
print(合并 %>% filter(!is.na(班级)) %>% group_by(班级) %>%
        summarise(人数 = n(),
                  语文 = round(mean(语文, na.rm = TRUE), 1),
                  数学 = round(mean(数学, na.rm = TRUE), 1),
                  英语 = round(mean(英语, na.rm = TRUE), 1), .groups = "drop"))
cat("生源地三科均分(作业3-3, 人数>=3)：\n")
print(合并 %>% group_by(生源地) %>%
        summarise(人数 = n(),
                  语文 = round(mean(语文, na.rm = TRUE), 1),
                  数学 = round(mean(数学, na.rm = TRUE), 1),
                  英语 = round(mean(英语, na.rm = TRUE), 1), .groups = "drop") %>%
        filter(人数 >= 3))

## ============ 回合 5 ============
sep("回合5 宽转长")
长表 <- 成绩 %>% pivot_longer(cols = c(语文, 数学, 英语), names_to = "科目", values_to = "分数")
cat("dim:", dim(成绩), "->", dim(长表), "\n")
print(as.data.frame(head(长表, 8)))
cat("分数NA个数:", sum(is.na(长表$分数)), "\n")
长表$科目 <- factor(长表$科目, levels = c("语文", "数学", "英语"))
print(长表 %>% group_by(科目) %>%
        summarise(人数 = sum(!is.na(分数)),
                  均分 = round(mean(分数, na.rm = TRUE), 1),
                  及格率 = round(mean(分数 >= 60, na.rm = TRUE) * 100, 1), .groups = "drop"))

## ============ 回合 6 ============
sep("回合6 长转宽")
宽表 <- 长表 %>% pivot_wider(names_from = 科目, values_from = 分数)
cat("dim(宽表):", dim(宽表), "\n"); print(as.data.frame(head(宽表, 3)))
cat("6-2 性别×科目均分 转宽后：\n")
print(长表 %>% group_by(性别, 科目) %>%
        summarise(均分 = round(mean(分数, na.rm = TRUE), 1), .groups = "drop") %>%
        pivot_wider(names_from = 科目, values_from = 均分))
cat("6-3 直接宽转（同名格子多值）:\n")
w <- withCallingHandlers(
  合并 %>% pivot_wider(names_from = 生源地, values_from = 姓名),
  warning = function(w) { cat("  警告:", conditionMessage(w), "\n"); invokeRestart("muffleWarning") })
cat("  结果 dim:", dim(w), "| 列类型是否 list:", vapply(w, is.list, logical(1)), "\n")
cat("6-3 标准顺序 班级×生源地 人数交叉：\n")
print(合并 %>% filter(!is.na(班级)) %>% count(班级, 生源地) %>%
        pivot_wider(names_from = 生源地, values_from = n))
cat("6-4 班级×科目平均分：\n")
print(合并 %>% filter(!is.na(班级)) %>%
        pivot_longer(cols = c(语文, 数学, 英语), names_to = "科目", values_to = "分数") %>%
        group_by(班级, 科目) %>%
        summarise(平均分 = round(mean(分数, na.rm = TRUE), 1), .groups = "drop") %>%
        pivot_wider(names_from = 科目, values_from = 平均分))

## ============ 综合练习（回合 7） ============
sep("综合练习 dirty_data")
dirty <- read_excel("dirty_data.xlsx")
cat("dim:", dim(dirty), "| cols:", paste(names(dirty), collapse = ", "), "\n")
cat("缺失分布：\n"); print(colSums(is.na(as.data.frame(dirty))))
for (cn in names(dirty)) {
  v <- dirty[[cn]]
  if (is.character(v)) cat(cn, ":", paste(head(unique(v), 12), collapse = " | "), "\n")
}
cat("\n-- 逐步清洗 --\n")
d2 <- dirty %>% mutate(姓名 = trimws(姓名))
cat("姓名带空格原值:", paste(dirty$姓名[grepl("\\s", dirty$姓名)], collapse = " | "),
    "-> 清洗后:", paste(d2$姓名[dirty$姓名 != d2$姓名], collapse = " | "), "\n")
cat("年龄原值:", paste(unique(dirty$年龄), collapse = " | "), "\n")
d2 <- d2 %>% mutate(年龄 = as.numeric(sub("岁", "", 年龄)))
cat("年龄 NA 数:", sum(is.na(d2$年龄)), "\n")
cat("月补贴原值:", paste(unique(dirty$月补贴), collapse = " | "), "\n")
d2 <- d2 %>% mutate(月补贴 = as.numeric(gsub(",", "", 月补贴)))
cat("月补贴 NA 数:", sum(is.na(d2$月补贴)), "\n")
cat("性别原值:", paste(unique(dirty$性别), collapse = " | "), "\n")
d2 <- d2 %>% mutate(性别 = ifelse(性别 %in% c("男", "M", "m"), "男", "女"))
print(table(d2$性别))
cat("清洗后 dim:", dim(d2), "| 完全干净行数:", sum(complete.cases(d2)), "\n")
## 第 3 步 连接
dirty2 <- d2 %>% select(-姓名, -性别)
综 <- d2 %>% left_join(成绩 %>% select(-姓名, -性别), by = "学号")
cat("连接后 dim:", dim(综), "| 学号没对上(数学NA):", sum(is.na(综$数学)), "\n")
## 第 4 步 汇总
cat("各实习单位汇总：\n")
综_汇总 <- 综 %>% group_by(实习单位) %>%
  summarise(人数 = n(),
            平均月补贴 = round(mean(月补贴, na.rm = TRUE), 0),
            平均数学成绩 = round(mean(数学, na.rm = TRUE), 1),
            .groups = "drop") %>%
  arrange(-人数)
print(综_汇总)
## 第 5 步 出图（渲染到临时文件确认可运行）
p <- 综 %>% count(实习单位) %>%
  ggplot(aes(x = reorder(实习单位, n), y = n)) +
  geom_col(fill = "steelblue") + coord_flip() +
  labs(title = "各实习单位人数分布", x = NULL, y = "人数") + theme_bw()
ggsave(file.path(tempdir(), "l11_test.png"), p, width = 6, height = 4, dpi = 100)
cat("ggplot 渲染 OK:", file.exists(file.path(tempdir(), "l11_test.png")), "\n")
## 第 6 步 导出（写到临时目录验证 openxlsx 可写）
tf <- file.path(tempdir(), "l11_test_out.xlsx")
openxlsx::write.xlsx(综_汇总, tf)
cat("openxlsx::write.xlsx OK:", file.exists(tf), "size:", file.size(tf), "\n")
cat("已有 实习情况汇总.xlsx 内容（判断是否为成品样例）：\n")
print(as.data.frame(read_excel("实习情况汇总.xlsx")))

## 作业5 构造 key 重复事故
sep("作业5 演示")
名单_坏 <- rbind(名单, 名单 %>% filter(学号 == 成绩$学号[1]))
cat("名单_坏 dim:", dim(名单_坏), "\n")
坏合并 <- left_join(成绩, 名单_坏, by = "学号")
cat("left_join 后行数:", nrow(坏合并), "（原 40）\n")
print(as.data.frame(坏合并 %>% filter(学号 == 成绩$学号[1]) %>%
                      select(学号, 姓名.x, 生源地, 班级)))
cat("join 前检查右表 key 唯一性 sum(duplicated(名单_坏$学号)):", sum(duplicated(名单_坏$学号)), "\n")
