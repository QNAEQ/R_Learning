# 第11讲 补充事实（tidyr 警告原文 / anti_join 去重 / 姓名空格 / 图行为）
setwd("D:/UserFiles/Desktop/Computer/R_Learning/第11讲_数据清洗下_汇总宽长转换与表连接")
suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(readxl); library(ggplot2); library(openxlsx)
})
cat("tidyr:", as.character(packageVersion("tidyr")), "\n\n")

名单 <- read_excel("roster.xlsx")
签到 <- read_excel("谁没来.xlsx", sheet = "今日签到")
全班 <- read_excel("谁没来.xlsx", sheet = "全班名单")
成绩 <- read_excel("students.xlsx")
合并 <- left_join(成绩, 名单 %>% select(-姓名), by = "学号")

## 1. 练习 6-3：直接宽转的警告原文与结果形态
cat("== 6-3 直接宽转 id_cols ==\n")
w <- withCallingHandlers(
  合并 %>% filter(!is.na(班级)) %>%
    pivot_wider(id_cols = 班级, names_from = 生源地, values_from = 姓名),
  warning = function(wc) { cat("警告原文:", conditionMessage(wc), "\n"); invokeRestart("muffleWarning") })
cat("dim:", dim(w), "\n")
cat("list 列:", paste(names(w)[vapply(w, is.list, logical(1))], collapse = ", "), "\n")
print(as.data.frame(head(w, 2)))

## 2. 作业2(3)：anti_join 版「保留最早一次」去重
cat("\n== anti_join 去重 ==\n")
dups <- 签到 %>% filter(duplicated(学号)) %>% arrange(签到时间)
print(as.data.frame(dups))
签到_最早_aj <- 签到 %>% arrange(签到时间) %>% anti_join(dups, by = c("学号", "签到时间"))
cat("nrow:", nrow(签到_最早_aj), "\n")
签到_最早 <- 签到 %>% arrange(签到时间) %>% distinct(学号, .keep_all = TRUE)
cat("与 distinct 版完全一致:",
    identical(as.data.frame(签到_最早_aj), as.data.frame(签到_最早)), "\n")
全班 %>% anti_join(签到_最早_aj, by = "学号") %>% select(学号, 姓名) %>% print()

## 3. dirty_data 姓名空格细查（含全角空格 U+3000）
cat("\n== dirty 姓名细查 ==\n")
dirty <- read_excel("dirty_data.xlsx")
cat("全角空格 \\u3000:", sum(grepl("\u3000", dirty$姓名)),
    "| 尾空格:", sum(grepl(" $", dirty$姓名)),
    "| 首空格:", sum(grepl("^ ", dirty$姓名)), "\n")
cat("nchar 分布:", paste(sort(unique(nchar(dirty$姓名))), collapse = ","), "\n")
print(encodeString(as.character(dirty$姓名)), quote = FALSE)

## 4. 综合练习：补贴实报人数核对
cat("\n== 补贴实报人数 ==\n")
d2 <- dirty %>%
  mutate(姓名 = trimws(姓名),
         年龄 = as.numeric(sub("岁", "", 年龄)),
         月补贴 = as.numeric(gsub(",", "", 月补贴)),
         性别 = ifelse(性别 %in% c("F", "f"), "女",
                ifelse(性别 %in% c("M", "m"), "男", 性别)))
综 <- d2 %>% left_join(成绩 %>% select(-姓名, -性别), by = "学号")
综_汇总 <- 综 %>% group_by(实习单位) %>%
  summarise(人数 = n(),
            平均月补贴 = round(mean(月补贴, na.rm = TRUE), 0),
            补贴实报人数 = sum(!is.na(月补贴)),
            平均数学 = round(mean(数学, na.rm = TRUE), 1),
            .groups = "drop") %>% arrange(-人数, 实习单位)
print(as.data.frame(综_汇总))

## 5. 作业 3 分组柱状图 & 作业 4 分面箱线图 渲染检查
cat("\n== 作业图渲染 ==\n")
生源地均分 <- 合并 %>% group_by(生源地) %>%
  summarise(语文 = round(mean(语文, na.rm = TRUE), 1),
            数学 = round(mean(数学, na.rm = TRUE), 1),
            英语 = round(mean(英语, na.rm = TRUE), 1),
            人数 = n(), .groups = "drop") %>% filter(人数 >= 3)
p3 <- 生源地均分 %>%
  pivot_longer(cols = c(语文, 数学, 英语), names_to = "科目", values_to = "均分") %>%
  ggplot(aes(x = 生源地, y = 均分, fill = 科目)) +
  geom_col(position = "dodge") +
  labs(title = "各生源地三科平均分（人数 >= 3）", y = "平均分") + theme_bw()
ggsave(file.path(tempdir(), "hw3.png"), p3, width = 7, height = 4.5, dpi = 100)
cat("作业3 图渲染 OK:", file.exists(file.path(tempdir(), "hw3.png")), "\n")

合并4 <- left_join(成绩, 名单 %>% select(-姓名), by = "学号")
合并4_长 <- 合并4 %>%
  select(学号, 姓名, 生源地, 语文, 数学, 英语) %>%
  pivot_longer(cols = c(语文, 数学, 英语), names_to = "科目", values_to = "分数") %>%
  mutate(科目 = factor(科目, levels = c("语文", "数学", "英语")))
p4 <- ggplot(合并4_长, aes(x = 科目, y = 分数, fill = 科目)) +
  geom_boxplot() + facet_wrap(~ 生源地) + theme_bw()
ggsave(file.path(tempdir(), "hw4.png"), p4, width = 8, height = 5, dpi = 100)
cat("作业4 图渲染 OK:", file.exists(file.path(tempdir(), "hw4.png")), "\n")
lb <- ggplot_build(p4)
cat("分面面板:", nrow(lb$layout$panel_layout), "个；含 NA 面板:",
    any(is.na(lb$layout$panel_layout$生源地)), "\n")
cat("panel 列表:", paste(lb$layout$panel_layout$生源地, collapse = ", "), "\n")
