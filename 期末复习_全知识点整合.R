# ==============================================================================
# R 语言期末复习 · 全知识点整合脚本（15 讲去重整合版）
# ------------------------------------------------------------------------------
# 配套数据：./复习示例数据/    ｜    运行产物：./复习输出/
# 使用方法：在 RStudio 中打开本文件直接 Source，或在终端运行：
#   Rscript "期末复习_全知识点整合.R"
# 设计原则：
#   1) 每个知识块只讲一次，同一函数不在后面重复演示；
#   2) 几乎每一行可执行代码只承担一个知识点，行尾注释写明“作用 + 要点”；
#   3) 所有代码均基于配套示例数据，从头到尾可直接运行。
# 版本提示：本机 R 4.6.1 / ggplot2 4.0.3，线宽参数用 linewidth；若在旧机房 ggplot2 3.3 运行，
#           把 linewidth 改回 size 即可，其余写法不变；R 4.0+ 管道统一用 %>%
# ------------------------------------------------------------------------------
# 考前复习顺序（先保必会，再攻难点，最后查漏补缺）：
#   第一遍  必会主线：向量索引/NA → 数据框增删改查排序 → dplyr 六动词 → 清洗 → 连接/宽长 → 回归读表 → 决策树流程 → 聚类标准化
#   第二遍  高频易错：类型污染、NA 幽灵行、因子转数值、NA 分组汇总、join 丢行、predict 默认概率、pivot 一格多值、基线/过拟合
#   第三遍  拉开差距：残差诊断、预测区间/外推、cp 与 minsplit、肘部法则局限、RMarkdown 行内代码与干净会话
# 配套文档：`期末复习_核心考点与易错清单.md`（速背版）；本脚本 = 可运行代码版。
# ==============================================================================

# ── 0. 环境、路径与示例数据（基础设施，不计知识点）────────────────────────────
suppressPackageStartupMessages({
  library(openxlsx)     # 读写 Excel
  library(readxl)       # 另一种读 Excel 的方式
  library(dplyr)        # 数据框操作
  library(tidyr)        # 宽长转换
  library(ggplot2)      # 绘图
  library(rpart)        # 决策树
  library(rpart.plot)   # 决策树可视化
  library(knitr)        # kable / knitr
})

# 定位脚本所在目录：直接 Rscript、RStudio Source、被其他脚本 source() 三种方式都兼容
# 判断标准：候选目录下是否存在“复习示例数据”文件夹
候选目录 <- character()
脚本参数 <- commandArgs(trailingOnly = FALSE)
文件参数 <- grep("^--file=", 脚本参数, value = TRUE)
if (length(文件参数) > 0) {
  候选目录 <- c(候选目录, dirname(normalizePath(sub("^--file=", "", 文件参数[1]), winslash = "/")))
}
if (requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable()) {
  候选目录 <- c(候选目录, dirname(normalizePath(rstudioapi::getSourceEditorContext()$path, winslash = "/")))
}
候选目录 <- unique(c(候选目录, normalizePath(getwd(), winslash = "/")))
命中目录 <- 候选目录[file.exists(file.path(候选目录, "复习示例数据"))]
项目目录 <- if (length(命中目录) > 0) 命中目录[1] else 候选目录[1]
数据目录 <- file.path(项目目录, "复习示例数据")
输出目录 <- file.path(项目目录, "复习输出")
图形目录 <- file.path(输出目录, "图形")
dir.create(输出目录, showWarnings = FALSE, recursive = TRUE)
dir.create(图形目录, showWarnings = FALSE, recursive = TRUE)
setwd(项目目录)

# 统一读 CSV 的封装：固定 UTF-8、不改列名、不转因子，避免每次重复写参数
读CSV <- function(文件名, 子目录 = "") {
  read.csv(file.path(数据目录, 子目录, 文件名),
           fileEncoding = "UTF-8", check.names = FALSE, stringsAsFactors = FALSE)
}

# 一次性读入全部示例数据；后续各部分直接使用这些对象
students <- 读CSV("students.csv")          # 40 人成绩 + 学习行为
roster <- 读CSV("roster.csv")              # 41 人名册（缺杜鹃，多赵一鸣、钱多多）
signin <- 读CSV("signin.csv")              # 37 条签到（35 人，2 人重复）
packages <- 读CSV("packages.csv")          # 600 个包裹 + 是否重点查验标签
customers <- 读CSV("customers.csv")        # 150 名客户 + 真实客群（聚类时不用）
dirty_intern <- 读CSV("dirty_intern.csv")  # 30 行 9 列脏数据
staff <- 读CSV("staff.csv")                # 8 名员工工资项
gdp_region <- 读CSV("gdp_region.csv")      # 4 区域 × 15 年 GDP（折线/分面）


# ══════════════════════════════════════════════════════════════════════════════
# 第 1 部分　向量、索引与向量化（第 1 讲）【必会｜易错：负索引、NA 逻辑索引】
# ══════════════════════════════════════════════════════════════════════════════
# 本讲主线：向量是「同类型的一串值」；索引定位；向量化一次处理一整批。
# 命名规则：不能以数字开头；区分大小写；引号必须英文成对；TRUE/FALSE 必须大写。

# ── 1.1 创建向量 ──────────────────────────────────────────────────────────────
x <- c(92, 85, 78, 60, 55, 43)                 # c()：把同类型元素拼成向量（最基本的一维容器）
x_int <- 1:10                                   # : 生成连续整数序列，步长固定为 1
x_seq_by <- seq(1, 10, by = 2)                  # seq(by=)：按指定步长生成等差数列
x_seq_len <- seq(1, 10, length.out = 5)         # seq(length.out=)：只规定要几个数，自动算步长
x_rep_times <- rep(1:3, times = 2)              # rep(times=)：整个向量重复 2 遍
x_rep_each <- rep(1:3, each = 2)                # rep(each=)：每个元素各重复 2 次
x_rep_vec <- rep(c("男", "女"), c(2, 3))  # rep() 向量化次数：男 2 次、女 3 次  "男" "男" "女" "女" "女"
x_chr <- c("A", "B", "C")                       # 字符向量：元素必须加引号
x_lgl <- c(TRUE, FALSE, TRUE)                   # 逻辑向量：TRUE/FALSE 必须全大写
x_rnorm <- rnorm(5, mean = 75, sd = 10)         # rnorm()：生成正态分布随机数（均值 mean、标准差 sd）
x_num <- c(1, 2, 3); x_num = 4                  # 赋值可用 <-（推荐）或 =（少用）
class(x_chr)                                    # class()：查看对象的类型（character）
typeof(x_int)                                   # typeof()：查看底层存储类型（integer）
mixed_vec <- c(1, "a", TRUE)                    # 类型不一致时自动“就低”：全部变成 character
class(mixed_vec)                                # 验证混合向量已被强制转成 character

# ── 1.2 类型转换与特殊值 ──────────────────────────────────────────────────────
num_ok <- as.numeric(c("10", "20", "30"))       # as.numeric()：纯数字字符串可安全转数值
num_bad <- suppressWarnings(as.numeric(c("20岁", "22")))# 转不动的位置变 NA 并警告（这里先抑制警告）
num_bad
na_vec <- c(88, NA, 76)                         # NA：缺失值，表示“这里本该有值但没有”
mean(na_vec)                                    # NA 会传染：不处理缺失时 mean() 直接返回 NA
mean(na_vec, na.rm = TRUE)                      # na.rm=TRUE：计算前先剔除 NA（不是填补）
is.na(na_vec)                                   # is.na()：逐元素判断是否缺失，返回逻辑向量
sum(is.na(na_vec))                              # sum(逻辑向量)：TRUE 当 1 求和，即缺失个数
na_vec[!is.na(na_vec)]                          # ! 表示取反；用逻辑索引保留非缺失元素
inf_val <- 1 / 0       # Inf：正无穷（分母为 0）
inf_val
nan_val <- 0 / 0                                # NaN：Not a Number（0/0）
nan_val
null_val <- NULL                                # NULL：对象为空，不是缺失值；与 NA 不是一回事
is.null(null_val)                               # is.null()：判断对象是否为 NULL

# ── 1.3 命名与索引 ────────────────────────────────────────────────────────────
names(x) <- c("张伟", "王芳", "李娜", "刘洋", "陈静", "杨帆")  # names()：给向量元素起名字
x["李娜"]                                       # 有名字后可按名字取值，结果仍带名字
x[1]                                            # 正索引：R 的位置从 1 开始，不是 0
x[1:3]                                          # 连续位置：取第 1 到第 3 个
x[c(2, 4, 6)]                                   # 指定多个位置
x[-2]                                           # 负索引：剔除第 2 个，其余全要
x[-(1:3)]                                       # 剔除前 3 个（注意括号不能少）
x[x >= 80]                                      # 逻辑索引：把 TRUE 的位置留下
which(x >= 80)                                  # which()：返回满足条件的位置，不是值
which.max(x)                                    # which.max()：最大值所在位置
which.min(x)                                    # which.min()：最小值所在位置
names(x)[which.max(x)]                          # 位置套名字：查出最高分是谁
x[which.max(x)]                                 # 位置套值：取出最高分本身
c(最小 = min(x), 最大 = max(x))                 # min()/max()：直接取最小、最大值（不是位置）
all(x >= 40)                                    # all()：所有元素都满足才为 TRUE（全称判断）
any(x > 90)                                     # any()：至少一个满足就为 TRUE（存在判断）

# ── 1.4 向量化运算与统计 ──────────────────────────────────────────────────────
x_plus <- x + 5                                 # 向量化：一个运算符同时作用到每个元素,所有元素加5
x_recycle <- c(1, 2, 3, 4) + c(10, 20)          # 短向量自动循环补齐：得到 11,22,13,24
x_cmp <- x >= 60                                # 比较运算返回等长逻辑向量
x_cmp
sum(x_cmp)                                      # 及格人数：TRUE 当 1、FALSE 当 0 求和
mean(x_cmp)                                     # 及格率：对逻辑向量求均值，不需要写循环
mean(x>=60)
x_multi <- x >= 80 & x < 90                     # &：且；两个条件都为 TRUE 才为 TRUE
x_or <- x < 60 | x >= 90                        # |：或；满足任意一个即为 TRUE
x_in <- x %in% c(60, 78, 100)     # %in%：判断每个元素是否属于某个集合
x_in
sum(x)                                          # 总和
mean(x)                                         # 均值
median(x)                                       # 中位数
var(x)                                          # 方差（分母 n-1）
sd(x)                                           # 标准差
range(x)                                        # 最小值与最大值
summary(x)                                      # 一键汇总：最小值、四分位数、均值、最大值
length(x)                                       # 元素个数
pmin(x + 5, 100)                                # pmin()：逐元素取较小值，常用于“加分后不超过 100”

# ── 1.5 修改、删除、追加与排序 ────────────────────────────────────────────────
x_mod <- x                                      # 先复制再改，别破坏原始向量（好习惯）
x_mod[1] <- 99                                  # 按位置修改
x_mod[x_mod < 60] <- 60                         # 按条件批量修改：所有不及格的抬到 60
x_mod <- c(x_mod, 88)                           # c() 追加：把新元素接到末尾
x_mod <- x_mod[-1]                              # 负索引删除：删掉第 1 个，位置会重新排
x_mod <- append(x_mod, 77, after = 2)           # append()：在指定位置后插入元素（在第2元素后加入77）
sort(x)                                         # sort()：返回排好序的“值”
sort(x, decreasing = TRUE)                      # decreasing=TRUE：降序
order(x)                                        # order()：返回“排好序的位置”
x[order(x)]                                     # 用 order() 的结果去索引，等价于 sort(x)
x[order(x, decreasing = TRUE)]                  # order(降序)：按位置取降序结果
rev(x)                                          # rev()：把顺序倒过来（不是排序）
identical(sort(x), x[order(x)])                 # identical()：判断两个对象是否完全相同；sort 与 order 取值结果一致

# ── 1.6 随机数与向量化蒙特卡洛 ────────────────────────────────────────────────
set.seed(2026)                                  # set.seed()：固定随机种子，保证结果可复现
n_mc <- 100000                                  # 抽样次数
px <- runif(n_mc)                               # runif(n, min, max)：一次生成 n 个 [0,1] 均匀随机数
py <- runif(n_mc)                               # 同时生成 y 坐标，整批处理而非逐个循环
pi_est <- mean(px^2 + py^2 <= 1) * 4            # 落在 1/4 圆内的比例 × 4 ≈ π（向量化写法）

pi_est
# ══════════════════════════════════════════════════════════════════════════════
# 第 2 部分　数据结构全景与数据读写（第 2 讲）【必会｜难点：[[ ]] vs $、降维陷阱】
# ══════════════════════════════════════════════════════════════════════════════

# ── 2.1 矩阵 matrix：二维、同类型 ─────────────────────────────────────────────
mat <- matrix(1:12, nrow = 3, byrow = TRUE)     # matrix()：默认按列填充，byrow=TRUE 改为按行
dim(mat)                                        # dim()：返回“行数、列数”
nrow(mat); ncol(mat)                            # nrow()/ncol()：单独取行数 / 列数
mat[2, 3]                                       # 矩阵索引 [行, 列]：第 2 行第 3 列
mat[2, ]                                        # 逗号前有值、逗号后空：取一整行
mat[, 3]                                        # 逗号前空、逗号后有值：取一整列
mat[-1, ]                                       # 负号剔除第 1 行
rownames(mat) <- c("r1", "r2", "r3")            # rownames()：设置行名
colnames(mat) <- c("c1", "c2", "c3", "c4")      # colnames()：设置列名
mat["r2", "c3"]   # 有行列名后可按名字取单元格
students
mat_students <- as.matrix(students[, c("语文", "数学", "英语")])  # as.matrix()：强制转矩阵
mat_students
rownames(mat_students) <- students$姓名         # 把姓名装成行名，便于按人取三科成绩
mat_students["张伟", "数学"]                    # 矩阵支持“姓名 + 科目”双名索引
mat_with_name <- as.matrix(students[, c("姓名", "数学")])  # 混入字符列后，整张矩阵都变 character
mat_with_name
# ── 2.2 列表 list：万能容器 ───────────────────────────────────────────────────
my_list <- list(姓名 = "张三", 成绩 = c(88, 90), 信息 = list(城市 = "上海", 年龄 = 20))  # list() 可装任意类型
length(my_list)                                 # 列表长度 = 顶层分量个数（这里是 3）
names(my_list)                                  # names()：查看分量名
my_list[1]                                      # 单中括号 [ ]：取出来仍是列表（带壳）
class(my_list[1])                               # 验证：class 为 list
my_list[[1]]                                    # 双中括号 [[ ]]：剥开壳，取出分量内容
class(my_list[[1]])                             # 验证：取出的内容是 character
my_list$成绩                                    # $：按名字取分量内容，等价于 [[ ]]，最常用
my_list[["信息"]]$城市                           # 列表可以套娃：先剥外层，再按名字取内层

# ── 2.3 数据框 data.frame：本课程主角 ─────────────────────────────────────────
df_demo <- data.frame(姓名 = c("李明", "王芳", "张伟"), 成绩 = c(66, 57, 29),
                      籍贯 = c("上海", "北京", "江苏"), stringsAsFactors = FALSE)  # data.frame()：等长向量按列拼表
typeof(df_demo)                                 # 数据框底层本质是 list
length(df_demo)                                 # 数据框的 length 是列数（3），不是行数
str(df_demo)                                    # str()：一眼看清每列类型与前几个值
df_demo[2, 3]                                   # [行, 列] 定位单个单元格
df_demo[1, ]                                    # 取一整行（仍为数据框）
df_demo[, "成绩"]                               # 取一整列：默认降维成向量
df_demo[, "成绩", drop = FALSE]                 # drop=FALSE：阻止降维，结果仍是数据框（函数中很常用）
df_demo[["成绩"]]                               # [[ ]]：直接取出列向量
df_demo$成绩                                    # $：最常用的取列写法，返回向量

# ── 2.4 读写数据：Excel / CSV / RDS / RData ───────────────────────────────────
students_xlsx <- read.xlsx(file.path(数据目录, "students.xlsx"))  # openxlsx::read.xlsx() 读 Excel 为数据框
students_readxl <- as.data.frame(readxl::read_xlsx(file.path(数据目录, "students.xlsx")))  # readxl::read_xlsx()：读 xlsx，先转 data.frame
students_excel <- as.data.frame(readxl::read_excel(file.path(数据目录, "students.xlsx")))  # read_excel()：readxl 的通用读表函数（新版教材常用）
students_readxl$学号 <- as.character(students_readxl$学号)  # readxl 可能把纯数字学号读成数值，统一转字符再比对
all.equal(students_readxl, students)            # 核对两种读法结果是否一致（应为 TRUE）
head(students); tail(students)                  # head()/tail()：看前/后 6 行，快速确认读入是否正确
getwd()                                         # getwd()：查看当前工作目录，排查“找不到文件”
write.csv(students, file.path(输出目录, "students_copy.csv"), row.names = FALSE)  # 写 CSV：row.names=FALSE 防止多出序号列
write.xlsx(head(students, 5), file.path(输出目录, "前五名学生.xlsx"), overwrite = TRUE)  # 写 Excel
# 【考试爱考】saveRDS 只存对象内容，读回要自己赋值；save/load 连变量名一起存，load 后原名自动恢复
saveRDS(students, file.path(输出目录, "students.rds"))  # saveRDS()：保存单个对象内容（不保存变量名）
students_rds <- readRDS(file.path(输出目录, "students.rds"))  # readRDS()：读回时必须自己赋值命名
tmp_a <- 1:5; tmp_b <- c("x", "y")              # 造两个临时对象做多对象保存演示
save(tmp_a, tmp_b, file = file.path(输出目录, "demo.RData"))  # save()：连对象名一起保存多个对象
rm(tmp_a, tmp_b)                                # rm()：从内存删除对象
load(file.path(输出目录, "demo.RData"))         # load()：变量名自动恢复，不需要赋值
exists("tmp_a")                                 # exists()：检查对象是否在工作区
file.exists(file.path(数据目录, "students.csv")) # file.exists()：检查文件是否存在（排查路径问题）
list.files(数据目录)                            # list.files()：列出目录下文件
list.files(数据目录, pattern = "\\.csv$")       # pattern 正则过滤：只列出 .csv 文件


# ══════════════════════════════════════════════════════════════════════════════
# 第 3 部分　数据框的增删改查与排序（第 3 讲）【必会｜易错：类型污染、NA 幽灵行】
# ══════════════════════════════════════════════════════════════════════════════

# ── 3.1 增加行与列 ────────────────────────────────────────────────────────────
new_student <- data.frame(学号 = "2024030141", 姓名 = "赵一鸣", 性别 = "男",
                          语文 = 88, 数学 = 91, 英语 = 79,
                          学习时长 = 9, 出勤率 = 0.95, 作业完成率 = 90,
                          stringsAsFactors = FALSE)  # 新增行必须先做成 data.frame，列名与顺序对齐
new_student
df_rbind <- rbind(students, new_student)        # rbind()：按行拼接，列名相同才能对齐
nrow(df_rbind)# 40 行变 41 行
df_rbind
df_cbind <- cbind(students, 行号 = seq_len(nrow(students)))  # cbind()：按列拼接，新向量长度必须等于行数
df_cbind
df_base <- students                             # 复制一份，后续操作不污染 students
df_base$总分 <- rowSums(df_base[, c("语文", "数学", "英语")])  # $新列 <- ：按行求和造新列（有 NA 则总分为 NA）
sum(is.na(df_base$总分))                        # NA 会传染：有缺考的同学总分变成 NA
df_base$总分_按0计 <- rowSums(df_base[, c("语文", "数学", "英语")], na.rm = TRUE)  # rowSums(na.rm=TRUE)：把缺考当 0 参与求和
df_base$班级 <- "经统2401"                      # 整列赋同一个常量：R 自动循环补齐到每一行

# ── 3.2 修改值与类型污染 ──────────────────────────────────────────────────────
# 【易错】缺考成绩要填 NA，不要填 "缺考"：往数值列塞任何字符都会把整列拉成 character
df_base[3, "数学"] <- 95                        # [行, 列] 精确定位修改单元格
df_base$数学[df_base$姓名 == "李娜"] <- 100     # 条件定位修改：找到李娜的数学成绩再赋值
df_clean_copy <- df_base                        # 修改前先复制一份
df_clean_copy$总分 <- NULL                      # 赋 NULL：直接删除一列
df_clean_copy$总分_按0计 <- NULL                # 再删一列，恢复原始结构
bad_df <- students                              # 另起一份，专门复现“类型污染”
bad_df$语文[1] <- "99"                          # 往数值列塞一个带引号的字符串：表面看不出来
class(bad_df$语文)                              # 整列被悄悄拉成 character（不报错，最危险）
mean_bad <- suppressWarnings(mean(bad_df$语文, na.rm = TRUE))  # 字符列求均值返回 NA 并警告
bad_df$语文 <- as.numeric(bad_df$语文)          # 修复：强制转回数值型
class(bad_df$语文)                              # 验证修复成功
bad_row <- c("2024030142", "测试同学", "男", 80, 90, 70, 8, 0.9, 85)  # c() 造一行：一旦混入字符，全行变字符
bad_rbind <- rbind(students[1:3, ], bad_row)    # rbind() 用字符向量会把整个数据框的列拉成 character；新增行应使用 data.frame

# ── 3.3 删除行与列 ────────────────────────────────────────────────────────────
df_del_row <- df_base[-3, ]                     # 删除行只能用负索引（或逻辑索引取反）
df_del_row2 <- df_base[-(1:2), ]                 # 删除前两行
df_del_col <- df_base[, setdiff(names(df_base), c("总分", "总分_按0计"))]  # 按列名保留：setdiff() 求差集

# ── 3.4 条件筛选与 NA 幽灵行 ──────────────────────────────────────────────────
filter_math <- df_base[df_base$数学 > 90, c("姓名", "数学")]  # 行条件 + 列名向量：筛选并只保留两列
filter_and <- df_base[df_base$性别 == "女" & df_base$数学 > 85, ]  # 多条件“且”
filter_or <- df_base[df_base$数学 > 95 | df_base$数学 < 50, ]  # 多条件“或”
filter_in <- df_base[df_base$姓名 %in% c("张伟", "赵敏", "孙丽"), ]  # %in%：属于集合之一，比长串 | 清晰
ghost <- df_base[df_base$语文 > 90, ]           # NA 陷阱：条件含 NA 时，方括号会还你一行“全 NA 幽灵行”
ghost
nrow(ghost)                                     # 行数比真实满足条件的人多（把 NA 行也算进来了）
filter_which <- df_base[which(df_base$语文 > 90), ]  # 解法一：which() 只返回 TRUE 的位置，自动丢掉 NA
filter_subset <- subset(df_base, 语文 > 90)    # 解法二：subset() 内部处理 NA，且列名不用写 df$
filter_subset
rownames(filter_subset) <- NULL                 # 筛选后行号会断：rownames <- NULL 重置为连续行号
filter_subset                                     #row.names才是重命名
# ── 3.5 排序：order() 给位置，整表随行一起动 ──────────────────────────────────
sorted_asc <- df_base[order(df_base$数学), ]   # 整表按数学升序：order() 返回行号，塞进方括号重排整行
sorted_desc <- df_base[order(df_base$数学, decreasing = TRUE), ]  # decreasing=TRUE 降序
sorted_desc2 <- df_base[order(-df_base$数学), ] # 负号降序：只适用于数值列，字符列不能加负号
sorted_multi <- df_base[order(df_base$性别, -df_base$数学), ]  # 多条件排序：先性别升序，再数学降序
sorted_na <- tail(df_base[order(df_base$语文), c("姓名", "语文")], 3)  # 排序时 NA 默认排最后（不会产生幽灵行）
sorted_na
# ── 3.6 真实数据质量校验：建模/连接前先“验身份证” ──────────────────────────────
stopifnot(nrow(students) == 40,                 # stopifnot()：条件不成立立即报错，用于脚本自检
          anyDuplicated(students$学号) == 0,    # anyDuplicated()：有重复返回首个重复位置，0 表示主键唯一
          is.numeric(students$数学))            # is.numeric()：确认数值列没被污染成字符
duplicated_ids <- anyDuplicated(packages$包裹编号)  # 包裹编号也应唯一（0）
format(object.size(packages), units = "auto")   # 数据体量体检：对象多大、后续操作心里有数


# ══════════════════════════════════════════════════════════════════════════════
# 第 4 部分　dplyr 六大动词与管道（第 4 讲）【必会｜易错：函数不改原数据、NA 整组变 NA】
# ══════════════════════════════════════════════════════════════════════════════
# 新旧写法速记：filter=df[条件, ]；select=df[, 列]；arrange=df[order(...), ]；
#               mutate=df$新列<-；rename=names(df)[i]<-；distinct=!duplicated(df)；
#               group_by+summarise ≈ tapply() 的分组统计（但返回数据框，可继续接管道/绘图）。

# ── 4.1 管道 %>% ──────────────────────────────────────────────────────────────
mean(c(10, 20, 30))                             # 传统嵌套写法：从里往外读
c(10, 20, 30) %>% mean()                        # %>% 管道：把左边结果当右边函数的第一个参数,快捷键

# ── 4.2 filter()：按行筛选 ────────────────────────────────────────────────────
pkg_digital <- packages %>% filter(商品类别 %in% c("数码电子", "美妆护肤"))  # filter()：列名直接写；%in% 判断集合
pkg_filter_and <- packages %>% filter(商品类别 == "数码电子", 申报价值 > 4000)  # 逗号 = “且”；NA 自动被丢弃，不产生幽灵行
pkg_filter_or <- packages %>% filter(申报价值 > 8000 | 通关时间 > 50)  # | = “或”

# ── 4.3 arrange()：排序（字符列也能用 desc）────────────────────────────────────
pkg_arr <- packages %>% arrange(申报价值) %>% head(10)        # arrange()：默认升序
pkg_desc <- packages %>% arrange(desc(申报价值)) %>% head(10) # desc()：降序，字符列也适用
pkg_multi_arr <- packages %>% arrange(入境口岸, desc(申报价值))  # 多关键字：先口岸升序，再价值降序

# ── 4.4 select() / rename() / relocate()：选列、改名、调序 ────────────────────
sel_range <- students %>% select(学号, 姓名, 语文:数学)        # 连续列可用“起点:终点”
sel_drop <- students %>% select(-c(学习时长, 出勤率, 作业完成率))  # 负号剔除不要的列
sel_helper <- students %>% select(starts_with("学"), ends_with("率"), contains("时长"))  # 辅助函数按列名模式选列
renamed <- students %>% rename(学生姓名 = 姓名, 周学习时长 = 学习时长)  # rename(新名 = 旧名)，方向别写反
relocated <- students %>% relocate(性别, .after = 姓名)         # relocate()：把某列挪到指定列之后

# ── 4.5 mutate()：造新列（不修改原数据，必须赋值保留）─────────────────────────
students_mut <- students %>% mutate(单位时长得分 = round(数学 / 学习时长, 2))  # mutate()：新增列，结果需赋值保存
students_mut2 <- students %>% mutate(单位时长得分 = round(数学 / 学习时长, 2),
                                     效率达标 = 单位时长得分 >= 8)  # 同一 mutate 中后面可引用前面刚造的列
pkg_level <- packages %>% mutate(价值等级 = ifelse(申报价值 >= 3000, "高", "普通"))  # mutate + ifelse：向量化二值转换（连续变量变分类变量）

# ── 4.6 group_by() + summarise()：分组汇总 ────────────────────────────────────
by_sex <- students %>% group_by(性别) %>% 
  summarise(人数 = n(), 数学均分 = round(mean(数学), 1), .groups = "drop")  # n() 数行数；.groups="drop" 解除分组
by_sex
score_na_by_sex <- students %>% group_by(性别) %>% 
  summarise(语文均分 = round(mean(语文, na.rm = TRUE), 1), 实考人数 = sum(!is.na(语文)),
            .groups = "drop")                   # 有 NA 时必须 na.rm；同时报实考人数才诚实
by_port_cat <- packages %>% group_by(入境口岸, 商品类别) %>% 
  summarise(包裹数 = n(), 平均价值 = round(mean(申报价值), 1),
            重点查验数 = sum(是否重点查验 == "是"), .groups = "drop")  # 多变量分组：先按口岸、再按类别；未写 .groups 时可用 ungroup() 解除分组
by_port_cat
pkg_count <- packages %>% count(商品类别, sort = TRUE)          # count()：group_by + summarise(n()) 的快捷写法，返回数据框
pkg_count
students %>% ggplot(aes(x = 学习时长, y = 数学)) + geom_point()

students_complete <- students %>% na.omit()     # na.omit()：删掉任意列含 NA 的整行（株连式，慎用）


# ══════════════════════════════════════════════════════════════════════════════
# 第 5 部分　ggplot2 基础：base 三件套 + 图形语法（第 5 讲）【必会｜易错：映射 vs 设定、%>% vs +】
# ══════════════════════════════════════════════════════════════════════════════
# 图形语法：数据 + aes 映射 + 几何对象 + 统计变换 + 坐标/分面/主题；
# 管道只负责把数据送进 ggplot()，进入图层后一律用 + 叠加。
warnings()                # 查看缓存的警告
geterrmessage()           # 最近一条错误
rlang::last_error()       # tidyverse/ggplot 常用的错误回溯（推荐）
traceback()               # 出错后调用，看调用栈

# ── 5.1 base R 三件套（探查型，快速看图）───────────────────────────────────────
png(file.path(图形目录, "01_base三件套.png"), width = 1500, height = 450, res = 110)  # png()：打开图片设备，避免 Rscript 生成 Rplots.pdf
par(mfrow = c(1, 3))                            # par(mfrow=)：把画布排成 1 行 3 列
hist(students$数学, breaks = 8, col = "steelblue", border = "white",
     main = "数学成绩分布", xlab = "分数", ylab = "人数")  # hist()：连续变量分布，breaks 控制分组数
boxplot(数学 ~ 性别, data = students, col = c("lightblue", "pink"),
        main = "男女数学成绩对比", ylab = "数学成绩")  # boxplot(y ~ 分组, data=)：一眼看组间差异与异常值
plot(students[, c("语文", "数学", "英语")], main = "三科成绩散点图矩阵")  # plot(数据框)：一次画出两两散点图矩阵
dev.off()                                       # dev.off()：关闭图片设备，文件才真正写完

# ── 5.2 ggplot2 三要素：数据 + 映射 + 几何对象 ────────────────────────────────
p_scatter <- students %>% ggplot(aes(x = 学习时长, y = 数学)) +  # 数据 %>% ggplot(aes(x,y))：管道把数据送入 ggplot，aes 设映射
  geom_point(color = "steelblue", size = 2.5, alpha = 0.8) +   # geom_point()：散点；color 写在 aes 外是“固定设定”
  labs(title = "学习时长与数学成绩", x = "周学习时长（小时）", y = "数学成绩") +  # labs()：标题与轴标签
  theme_bw()                                    # theme_bw()：白底黑框，报告常用；图层之间用 +，不要错写成 %>%
p_scatter
ggsave(file.path(图形目录, "02_散点图.png"), plot = p_scatter, width = 7, height = 5, dpi = 150)  # ggsave()：指定对象、尺寸、分辨率导出

# ── 5.3 映射 vs 设定，以及分组视觉通道 ────────────────────────────────────────
p_mapping <- students %>% ggplot(aes(x = 学习时长, y = 数学, color = 性别, shape = 性别)) +  # aes() 内：数据驱动映射，按性别自动分组（字符/因子→离散色）
  geom_point(size = 3) +
  labs(title = "颜色与形状映射分类变量", color = "性别", shape = "性别")
p_mapping

p_grad <- students %>% ggplot(aes(x = 学习时长, y = 数学, color = 出勤率)) +  # color 映射数值变量→连续渐变色带，想离散必须先 factor()
  geom_point(size = 2.5)
p_grad

p_setting <- students %>% ggplot(aes(x = 学习时长, y = 数学)) +  # 固定外观：所有点同色同形，不参与图例与分组
  geom_point(color = "darkgreen", shape = 17, size = 2.5) + 
  labs(title = "固定颜色与形状（设定）")
p_setting

p_size <- students %>% ggplot(aes(x = 学习时长, y = 数学, size = 出勤率)) +  # size 映射连续变量：气泡图
  geom_point(color = "darkblue", alpha = 0.6)
p_size
# ── 5.4 图层叠加：散点 + 回归平滑线 ───────────────────────────────────────────
p_layer <- students %>% ggplot(aes(x = 学习时长, y = 数学)) +
  geom_point(color = "grey45", size = 2) +      # 第一层：散点
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, color = "tomato", linewidth = 1) +  # 第二层：线性回归线，se=FALSE 不要置信带
  labs(title = "学习时长与数学成绩（线性拟合）", x = "周学习时长", y = "数学成绩")
p_layer
# ── 5.5 柱状图：geom_col 与 geom_bar 的区别 ───────────────────────────────────
port_summary <- packages %>% count(入境口岸, name = "包裹数") %>%  # 先汇总成“一类一行”
  mutate(占比 = round(包裹数 / sum(包裹数) * 100, 1))
port_summary

p_col <- port_summary %>% ggplot(aes(x = reorder(入境口岸, -包裹数), y = 包裹数)) +  # reorder()：按包裹数降序重排 x 轴
  geom_col(fill = "steelblue") +                # geom_col()：直接使用数据里的 y 值画柱高（需先汇总）
  geom_text(aes(label = 包裹数), vjust = -0.4, size = 3.5) +  # geom_text()：在柱顶标数值
  geom_hline(yintercept = mean(port_summary$包裹数), linetype = "dashed", color = "red") +  # geom_hline()：水平参考线
  labs(title = "各入境口岸包裹数", x = "入境口岸", y = "包裹数") + theme_bw()
p_col

p_bar <- packages %>% ggplot(aes(x = factor(商品类别))) +  # geom_bar()：只给 x，自动数频数画柱高，不需要 y
  geom_bar(fill = "lightblue") + 
  labs(title = "各商品类别包裹数（自动计数）", x = "商品类别", y = "包裹数")
p_bar

p_fill <- packages %>% ggplot(aes(x = 商品类别, fill = 是否重点查验)) +  # fill 映射分类变量：自动按组着色
  geom_bar(position = "dodge") +               # position="dodge"：并排柱，不堆叠
  labs(title = "各品类查验情况", x = "商品类别", y = "包裹数", fill = "重点查验")
p_fill
# ── 5.6 折线图与坐标轴刻度 ────────────────────────────────────────────────────
gdp_east <- gdp_region %>% filter(区域 == "东部")  # 单条线先筛出一个区域
p_line_one <- gdp_east %>% ggplot(aes(x = 年份, y = GDP)) +
  geom_line(color = "steelblue", linewidth = 1) +  # geom_line()：按 x 顺序连点成线
  geom_point(size = 2, color = "steelblue") +   # 叠加散点便于读单年数值
  scale_x_continuous(breaks = seq(2010, 2024, by = 2)) +  # scale_x_continuous()：自定义连续轴刻度
  labs(title = "东部地区 GDP 趋势", x = "年份", y = "GDP（亿元）")
p_line_one

p_line_multi <- gdp_region %>% ggplot(aes(x = 年份, y = GDP, color = 区域)) +  # color 映射区域：每个区域自动连一条线（分组）
  geom_line(linewidth = 0.9) +                  # 多条线必须靠 color/group 分组，否则所有点会被连成一条线
  scale_x_continuous(breaks = seq(2010, 2024, by = 2)) +
  labs(title = "四大区域 GDP 走势", x = "年份", y = "GDP（亿元）", color = "区域")
p_line_multi
# ── 5.7 横向条形图：coord_flip() ──────────────────────────────────────────────
p_flip <- port_summary %>% ggplot(aes(x = reorder(入境口岸, 包裹数), y = 包裹数)) +
  geom_col(fill = "tomato") +                   # 先按升序排，再翻转，画出来就是降序横条
  coord_flip() +                                # coord_flip()：x/y 轴互换，类别多的横向排更清楚
  labs(title = "各口岸包裹数（横向条形图）", x = "入境口岸", y = "包裹数")

p_flip
# ══════════════════════════════════════════════════════════════════════════════
# 第 6 部分　ggplot2 进阶：分布、分面、主题与导出（第 6 讲）【必会｜难点：宽转长、分面尺度】
# ══════════════════════════════════════════════════════════════════════════════

# ── 6.1 宽表转长表：把三科“竖”成两列（第 11 讲宽长转换的前置使用）───────────────
# 【难点】ggplot 的 fill/color 一次只能映射「一列」；宽表三科分占三列，必须先 pivot_longer() 竖成“科目 + 分数”两列
成绩长表 <- students %>% pivot_longer(cols = 语文:英语, names_to = "科目", values_to = "分数")  # pivot_longer()：宽表变长表，40×9 → 120×9
成绩长表$科目 <- factor(成绩长表$科目, levels = c("语文", "数学", "英语"))  # 固定因子水平，否则按拼音排序
成绩长表_完整 <- 成绩长表 %>% filter(!is.na(分数))  # 画图前去掉缺失分数，避免“Removed rows”警告

# ── 6.2 分布类图形：直方图、箱线图、抖动点 ────────────────────────────────────
p_hist_group <- 成绩长表_完整 %>% ggplot(aes(x = 分数, fill = 科目)) +  # fill 分组 + position="identity" 叠在同一坐标系比较
  geom_histogram(binwidth = 5, alpha = 0.55, position = "identity") +  # binwidth 指定组距；组距不同形状会变（单峰/双峰），要换组距复核
  labs(title = "三科成绩分布叠加直方图", x = "分数", y = "人数", fill = "科目")
p_hist_group

p_box_jitter <- students %>% ggplot(aes(x = 性别, y = 数学)) +
  geom_boxplot(outlier.shape = NA) +           # outlier.shape=NA：先隐藏箱线图异常点，避免与散点重复
  geom_jitter(width = 0.15, alpha = 0.6, color = "steelblue") +  # geom_jitter()：加随机水平抖动，减少点重叠
  labs(title = "男女数学成绩：箱线图 + 抖动点", x = "性别", y = "数学成绩")
p_box_jitter

p_box_subject <- 成绩长表_完整 %>% ggplot(aes(x = 科目, y = 分数, fill = 科目)) +
  geom_boxplot() + labs(title = "三科成绩箱线图", x = "科目", y = "分数", fill = "科目")
p_box_subject
# ── 6.3 分面：facet_wrap 与 facet_grid ────────────────────────────────────────
p_facet_wrap <- 成绩长表_完整 %>% ggplot(aes(x = 分数)) +
  geom_histogram(binwidth = 5, fill = "steelblue", color = "white") +
  facet_wrap(~ 科目, ncol = 3) +                # facet_wrap(~变量)：按一个分类变量拆成多张子图，ncol 控列数
  labs(title = "按科目分面的成绩分布", x = "分数", y = "人数")
p_facet_wrap

p_facet_grid <- 成绩长表_完整 %>% ggplot(aes(x = 分数)) +
  geom_histogram(binwidth = 5, fill = "steelblue", color = "white") +
  facet_grid(性别 ~ 科目) +                     # facet_grid(行变量 ~ 列变量)：拆成 2 行 × 3 列网格
  labs(title = "性别 × 科目分面", x = "分数", y = "人数")
p_facet_grid

p_facet_free <- 成绩长表_完整 %>% ggplot(aes(x = 科目, y = 分数)) +
  geom_boxplot() +
  facet_wrap(~ 性别, scales = "free_y") +       # scales="free_y"：各面板 y 轴范围独立；比较高低时慎用
  labs(title = "按性别分面（y 轴独立）", x = "科目", y = "分数")
p_facet_free
# ── 6.4 标题、说明文字与主题 ──────────────────────────────────────────────────
if (.Platform$OS.type == "windows") {           # Windows 下先注册中文字体（Mac 用系统字体，跳过）
  windowsFonts(SimSun = windowsFont("SimSun"), SimHei = windowsFont("SimHei"))  # windowsFonts()/windowsFont()：注册字体族
}
p_labs <- 成绩长表_完整 %>% ggplot(aes(x = 科目, y = 分数, fill = 科目)) +
  geom_boxplot() +
  labs(title = "三科成绩分布", subtitle = "2026 年秋季学期期末样本",
       x = "考试科目", y = "分数", fill = "科目",
       caption = "数据来源：复习示例数据；缺失分数未计入") +  # caption：图注写数据来源/口径
  theme_bw(base_family = "SimSun")              # 指定中文字体，避免中文乱码
p_theme_min <- p_labs + theme_minimal()         # theme_minimal()：极简主题（覆盖前面的主题）
p_theme_classic <- p_labs + theme_classic()     # theme_classic()：只保留坐标轴，教科书风格
p_theme_custom <- p_labs + theme_bw(base_family = "SimSun") +
  theme(plot.title = element_text(size = 14, face = "bold", hjust = 0.5),  # element_text()：标题字号/加粗/居中
        legend.position = "none",               # legend.position="none"：隐藏图例
        axis.text.x = element_text(angle = 15, hjust = 1))  # 旋转 x 轴刻度文字，防止拥挤
theme_set(theme_bw(base_family = "SimSun"))     # theme_set()：设置全局默认主题，后面所有图自动沿用
# ggsave("文件名.png") 不指定 plot 时默认存“最近一张图”；正式导出建议指定 plot/width/height/dpi
ggsave(file.path(图形目录, "03_分面箱线图.png"), plot = p_facet_free, width = 8, height = 4.5, dpi = 150)
ggsave(file.path(图形目录, "04_带标题与图注.png"), plot = p_theme_custom, width = 7, height = 5, dpi = 150)

# ── 6.5 注释与分面趋势图 ──────────────────────────────────────────────────────
gdp_peak <- max(gdp_region$GDP) * 0.9
p_gdp_facet <- gdp_region %>% ggplot(aes(x = 年份, y = GDP, color = 区域)) +
  geom_line(linewidth = 0.9) +
  facet_wrap(~ 区域, scales = "free_y") +       # 每个区域各画一张子图，纵轴独立
  labs(title = "分区域 GDP 走势", x = "年份", y = "GDP（亿元）",
       caption = "教学模拟数据；各面板纵轴不同，不可直接比高低") +
  annotate("rect", xmin = 2019.5, xmax = 2021.5, ymin = -Inf, ymax = Inf,
           alpha = 0.12, fill = "grey40") +     # annotate("rect")：加半透明矩形高亮时间窗口
  annotate("text", x = 2020.5, y = gdp_peak, label = "疫情窗口", size = 3.5, color = "red")  # annotate("text")：加文字注释
ggsave(file.path(图形目录, "05_分面趋势与标注.png"), plot = p_gdp_facet, width = 9, height = 5.5, dpi = 150)


# ══════════════════════════════════════════════════════════════════════════════
# 第 7 部分　因子、cut() 与条件判断（第 7 讲）【必会｜易错：因子转数值、cut 边界、if 不能判向量】
# ══════════════════════════════════════════════════════════════════════════════

# ── 7.1 因子：分类变量的专用类型 ──────────────────────────────────────────────
city_raw <- c("北京", "上海", "广州", "深圳", "深圳", "广州", "上海", "北京")
city_f <- factor(city_raw)                      # factor()：把字符向量转成因子
city_f_alt <- as.factor(city_raw)               # as.factor()：把已有向量转成因子（不能自定义水平顺序，需顺序时用 factor(levels=)）
levels(city_f)                                  # levels()：查看有哪些类别（水平）
nlevels(city_f)                                 # nlevels()：水平个数
length(city_f)                                  # 因子长度仍是数据个数（8），不是水平个数
table(city_f)                                   # table()：每个水平出现几次
city_f[2] <- "上海"                             # 改成已存在的水平 → 成功
city_f2 <- factor(city_raw, levels = c("北京", "上海", "广州", "深圳", "杭州"))  # 创建时预设所有可能水平
city_f2[2] <- "杭州"                            # 预设过“杭州”，才可以赋这个新值
table(city_f2)                                  # 频数表会把出现 0 次的水平也列出来，保证报表行数稳定
bad_factor <- factor(c("A", "B"))               # 没预设 C 的水平
suppressWarnings(bad_factor[1] <- "C")          # 赋不在水平里的值：变 NA 并警告（这里抑制警告）
levels(成绩长表$科目)                           # 因子的 levels 顺序决定绘图/表格的类别顺序

# ── 7.2 因子转数值的经典陷阱 ──────────────────────────────────────────────────
f_num <- factor(c("10", "20", "30"))
as.numeric(f_num)                               # 直接 as.numeric：拿到的是底层编码 1,2,3，不是 10,20,30
as.numeric(as.character(f_num))                 # 正确：先 as.character() 拿到标签，再转数值
as.character(成绩长表$科目)[1]                  # 因子转字符：拿到“语文”这样的标签，安全
ordered_grade <- factor(c("良好", "优秀", "及格", "良好", "不及格"),
                        levels = c("不及格", "及格", "良好", "优秀"), ordered = TRUE)  # ordered=TRUE：有序因子，可比较大小
ordered_grade[1] > ordered_grade[3]             # 有序因子可按水平顺序比较：良好 > 及格

# ── 7.3 cut()：连续变量切成分档因子 ───────────────────────────────────────────
wt_group <- cut(mtcars$wt, breaks = c(1.5, 2.5, 3.5, 4.5, 5.5),
                labels = c("轻", "中", "重", "超重"))  # cut()：breaks 是切点，区间个数 = 切点数 - 1
class(wt_group)                                 # cut() 的结果是因子
table(wt_group)                                 # 分组后立刻 table() 检查分布是否合理
cut(c(2.5, 3.5), breaks = c(1.5, 2.5, 3.5, 4.5), labels = c("低", "中", "高"))  # 默认 right=TRUE：左开右闭 (a,b]，2.5 归“低”、3.5 归“中”
wt_group_left <- cut(c(2.5, 3.5), breaks = c(1.5, 2.5, 3.5, 4.5),
                     labels = c("低", "中", "高"), right = FALSE)  # right=FALSE：区间改为左闭右开 [a,b)，2.5 归“中”、3.5 归“高”

# ── 7.4 if / else：只处理单个条件分支 ─────────────────────────────────────────
# 【难点】if 的条件只能长度 1；x 是向量时 if (x > 60) 会报错，向量判断必须用 ifelse()/case_when()
score_demo <- 85
if (score_demo >= 90) {                         # if (条件) { ... }：条件为长度 1 的逻辑值
  等级判断 <- "优秀"
} else if (score_demo >= 60) {                  # else if：前面的条件不成立才继续判断
  等级判断 <- "及格"
} else {                                        # else 必须紧跟在右花括号同一行后面
  等级判断 <- "不及格"
}
if (score_demo > 60) 判断短语 <- "高于60"        # 单行 if 只控制紧跟的一条语句
if (score_demo > 60) {                          # 加花括号，多条语句才会一起受 if 控制
  判断短语 <- "高于60"
  判断说明 <- "多语句必须用花括号"
}

# ── 7.5 ifelse()：向量化二分支（第 4 部分 mutate 中已配合用过）────────────────────
vec_scores <- c(88, 45, 72, 59, 96)
ifelse(vec_scores >= 60, "及格", "不及格")      # ifelse(条件, 真值, 假值)：一次判断整个向量
nested_grade <- ifelse(vec_scores >= 90, "优秀",
                       ifelse(vec_scores >= 60, "及格", "不及格"))  # 嵌套 ifelse 可多分支，但层级多了难读
abs_like <- ifelse(vec_scores - 70 > 0, vec_scores - 70, 70 - vec_scores)  # ifelse 也可用于向量化取绝对值

# ── 7.6 case_when()：清晰的多分支（从上到下，先严格后宽松）─────────────────────
student_eval <- students %>% mutate(数学等级 = case_when(
  数学 >= 90 ~ "优秀",                          # 第一条命中就返回；顺序必须从严到宽
  数学 >= 80 ~ "良好",
  数学 >= 60 ~ "及格",
  TRUE ~ "不及格"))                             # TRUE ~ 默认分支，兜住其余情况
student_eval_na <- students %>% mutate(语文等级 = case_when(
  is.na(语文) ~ "缺考",                         # 先处理 NA，避免缺失被误分到“不及格”
  语文 >= 90 ~ "优秀",
  语文 >= 60 ~ "及格",
  TRUE ~ "不及格"))
pkg_risk <- packages %>% mutate(风险等级 = case_when(
  申报价值 > 5000 & 通关时间 > 30 ~ "高风险",   # 多条件用 & 连接；严格条件写在前面
  申报价值 > 3000 | 通关时间 > 40 ~ "中风险",
  TRUE ~ "低风险"))                             # 结果统一为字符，分支类型必须一致
case_when(TRUE ~ NA_character_)                 # 字符分支要返回缺失时写 NA_character_，不能只写 NA

# ── 7.7 switch()：单个值的多选一映射 ──────────────────────────────────────────
switch("B", A = "优秀", B = "良好", C = "及格", "未知")  # switch()：按名字匹配一个结果，只适合单个值
switch("D", A = "优秀", B = "良好", C = "及格", "未知")  # 没匹配上时返回最后那个未命名默认值


# ══════════════════════════════════════════════════════════════════════════════
# 第 8 部分　循环与向量化（第 8 讲）【必会｜易错：空向量 1:length、死循环、循环变量不更新】
# ══════════════════════════════════════════════════════════════════════════════
# 核心原则：能向量化就不写循环；必须用循环的三种场合——前后依赖（复利）、有副作用（写文件）、次数不定（while）。

# ── 8.1 for 循环的两种遍历方式 ────────────────────────────────────────────────
directions <- c("前", "后", "前", "前", "后", "前", "后", "前")  # 机器人移动指令
forward <- 0; backward <- 0                     # 循环前先初始化计数器
for (d in directions) {                         # 用法一：直接遍历元素，d 就是元素值
  if (d == "前") forward <- forward + 1 else backward <- backward + 1
}
net_move <- forward - backward                  # 净前进步数
net_vectorized <- sum(directions == "前") - sum(directions == "后")  # 同一件事的向量化写法：一行且快
for (i in 1:3) cat("第", i, "次循环\n")          # 遍历数字序列：for (i in 1:n)；cat() 输出干净，print() 带 [1] 和引号
for (val in c(10, 20, 30)) total_val <- (if (exists("total_val")) total_val else 0) + val  # 遍历任意向量
# 【易错】别把向量误当循环上限：r <- -10:10; for (i in 1:r) 会警告且只按 r 前两个元素跑；1:n 的 n 必须是长度 1 的整数
score_vec <- c(88, 45, 72, 59, 96)
for (i in seq_along(score_vec)) {               # 用法二：遍历位置，再用 score_vec[i] 取元素
  if (score_vec[i] < 60) score_vec[i] <- 60     # 直接改原向量的元素，元素遍历做不到这种“按位置回写”
}
empty_vec <- c()                                # 空向量
seq_along(empty_vec)                            # seq_along() 对空向量返回空，循环自动跳过、不报错
for (i in seq_along(empty_vec)) print(i)        # 安全写法：1:length(empty_vec) 会变成 1:0 而出错

# ── 8.2 循环的累加、预分配与复利 ──────────────────────────────────────────────
n_loop <- 5
squares <- numeric(n_loop)                      # 预分配：先造好长度固定的数值向量，避免循环里越拼越慢
for (i in 1:n_loop) squares[i] <- i^2           # 按位置写入预分配向量
principal <- 1000; annual_rate <- 0.05; years <- 20  # 本金、年利率、年数
balance <- numeric(years + 1)                   # 复利需要“后一年依赖前一年”，适合用循环
balance[1] <- principal                         # 第 0 年余额 = 本金
for (i in 1:years) balance[i + 1] <- balance[i] * (1 + annual_rate)  # 下一年 = 上一年 × (1+利率)
final_balance <- round(balance[years + 1], 2)   # 第 20 年末余额

# ── 8.3 while 循环：次数不确定，靠条件终止 ────────────────────────────────────
countdown <- 5
while (countdown > 0) {                         # while(条件)：条件为 TRUE 就继续
  countdown <- countdown - 1                    # 必须让条件向不成立的方向变化，否则死循环
}
sum_while <- 0; i_while <- 1
while (i_while <= 100) {                        # 典型的条件累加
  sum_while <- sum_while + i_while
  i_while <- i_while + 1                        # 更新循环变量，否则永远停在 1
}
loan <- 300000; monthly_rate <- 0.045 / 12; payment <- 3000  # 贷款本金、月利率、月供
if (payment <= loan * monthly_rate) stop("月供不足以支付利息，贷款永远还不完")  # stop()：主动报错终止
loan_months <- 0
while (loan > 0) {                              # 还款月数不确定：用 while 而不是 for
  loan <- loan * (1 + monthly_rate) - payment   # 先计息、再还款（顺序决定结果）
  loan_months <- loan_months + 1
  if (loan_months <= 2 || loan <= 0) {          # || 是标量“或”（if 条件里常用）；逐元素用 |
    cat("第", loan_months, "个月，剩余本金：", round(max(loan, 0), 2), "元\n")
  }
}

# ── 8.4 break / next / repeat 与算术运算符 ────────────────────────────────────
for (i in 1:10) {                               # break：立即跳出整个循环
  if (i == 5) break
}
for (i in 1:6) {                                # next：跳过本轮，直接进入下一轮
  if (i %% 2 == 0) next                         # %% 求余；i %% 2 == 0 表示偶数
}
17 %% 5                                         # %%：求余数
17 %/% 5                                        # %/%：整除取商
fib <- c(1, 1)                                  # repeat：至少执行一次，必须搭配 break 才有出口
repeat {
  下一个 <- sum(tail(fib, 2))                   # 取数列最后两个数相加
  if (下一个 > 1000) break                      # 满足终止条件就 break
  fib <- c(fib, 下一个)
}
length(fib)                                     # 不超过 1000 的斐波那契数列个数

# ── 8.5 向量化效率与大数定律模拟 ──────────────────────────────────────────────
set.seed(2026); n_sim <- 200000
big_dirs <- sample(c("前", "后"), n_sim, replace = TRUE)  # sample(replace=TRUE)：有放回抽样
time_loop <- system.time({                      # system.time()：测量一段表达式的耗时
  f_cnt <- 0; b_cnt <- 0
  for (d in big_dirs) if (d == "前") f_cnt <- f_cnt + 1 else b_cnt <- b_cnt + 1
})
time_vec <- system.time(sum(big_dirs == "前") - sum(big_dirs == "后"))  # 向量化版：通常快一个数量级以上
rel_speedup <- as.numeric(time_loop["elapsed"] / time_vec["elapsed"])  # 两段时间之比
n_dice <- 20000
rolls <- sample(1:6, n_dice, replace = TRUE)    # 一次模拟掷 2 万次骰子
cum_prob_6 <- cumsum(rolls == 6) / (1:n_dice)   # cumsum()：累计求和 / 前 n 次，得到频率收敛曲线
png(file.path(图形目录, "06_大数定律.png"), width = 900, height = 500, res = 120)
plot(1:n_dice, cum_prob_6, type = "l", col = "steelblue",  # type="l"：画折线
     xlab = "模拟次数", ylab = "6 点累计频率", main = "大数定律：频率趋近 1/6")
abline(h = 1 / 6, col = "red", lty = 2)         # abline(h=)：加水平参考线
dev.off()


# ══════════════════════════════════════════════════════════════════════════════
# 第 9 部分　自定义函数、apply 族与批量处理（第 9 讲）【必会｜易错：return 位置、lapply/sapply 返回类型】
# ══════════════════════════════════════════════════════════════════════════════

# ── 9.1 函数定义、参数、默认值、return 与作用域 ────────────────────────────────
# 定义函数时函数体不会执行，只有调用 add_default(...) 时才真正运行；函数体只有一行时自动返回最后表达式（return 可省）
add_default <- function(x, y = 8) x + y         # function()：定义函数；有默认值的参数写在后面（没默认值的写前面）
add_default(2, 3)                               # 按位置传参：x=2, y=3
add_default(2)                                  # 省略 y：自动使用默认值 8
add_default(y = 3, x = 2)                       # 按名字传参：顺序无关，可读性更好
early_return <- function(x) { return(x); x^2 }  # return()：遇到就立刻结束，后面的代码永远不会执行
early_return(3)                                 # 返回 3，而不是 9
multi_return <- function(v) {                   # R 的 return 只能返回一个对象；多个结果要打包成向量/list
  c(均值 = mean(v, na.rm = TRUE), 标准差 = sd(v, na.rm = TRUE))  # 命名向量：返回值自带名字
}
multi_return(c(88, 76, 90, NA))                 # NA 在返回的均值/标准差里已被 na.rm 处理
variadic_sum <- function(...) sum(c(...))       # ...：不定参数，收下任意个实参
variadic_sum(1, 2, 3, 4)                        # ... 把所有参数收进函数
x_global <- 100
scope_demo <- function() { x_global <- 1; x_global }  # 函数内新建局部变量，不会改外面的全局变量
scope_demo(); x_global                          # 函数返回 1，外面的 x_global 仍是 100（作用域隔离）

# ── 9.2 lapply / sapply / unlist / tapply / mapply ────────────────────────────
score_list <- list(语文 = students$语文, 数学 = students$数学, 英语 = students$英语)  # 要批量处理的列表
lapply_result <- lapply(score_list, mean, na.rm = TRUE)  # lapply()：对每个元素套函数，永远返回 list
class(lapply_result)                            # 验证结果是 list（l = list）
sapply_result <- sapply(score_list, round, 1)   # sapply()：同样输入，自动简化成命名向量（s = simplify）
class(sapply_result)                            # 验证结果是 numeric
sapply(score_list, mean, na.rm = TRUE)          # 额外参数直接写在函数名后面
unlist(lapply(score_list, mean, na.rm = TRUE))  # unlist()：把 list 拍平为普通向量
sapply(customers[, c("身高", "体重", "月消费")], range)  # 每次返回 2 个值 → sapply 简化成 2×3 矩阵
tapply_result <- tapply(packages$申报价值, packages$入境口岸, mean)  # tapply(数据, 分组, 函数)：base R 分组统计，返回命名向量
tapply_multi <- tapply(packages$申报价值, list(packages$入境口岸, packages$是否重点查验), mean)  # 多变量分组用 list()
class(tapply_result)                            # 不是数据框，不能直接接 %>% 管道或喂 ggplot
bmi_one <- function(height_cm, weight_kg) round(weight_kg / (height_cm / 100)^2, 1)  # 单参数函数只认一对输入
bmi_batch <- mapply(bmi_one, customers$身高[1:5], customers$体重[1:5])  # mapply()：多参数向量化，两列一一配对
sapply(c(9, 16, 25), sqrt)                      # sapply + 内置函数：对每个元素开方

# ── 9.3 批量合并文件：多合一（list.files → lapply → do.call）────────────────────
sales_dir <- file.path(数据目录, "月度销售")
sales_files <- list.files(sales_dir, pattern = "^sales_2025_.*\\.csv$", full.names = TRUE)  # list.files()：正则找文件，full.names 给全路径
length(sales_files)                             # 应有 5 个月度文件
sales_list <- lapply(sales_files, function(f) read.csv(f, fileEncoding = "UTF-8", check.names = FALSE))  # lapply 批量读：得到 5 个数据框的列表
sapply(sales_list, nrow)                        # 每个文件各有几行
sales_all <- do.call(rbind, sales_list)         # do.call(rbind, 列表)：把列表拆包传给 rbind，一行合并所有表
read_with_source <- function(f) {               # 批量读入时顺手补“来源文件”列：rbind 后仍能追溯每行出处
  d <- read.csv(f, fileEncoding = "UTF-8", check.names = FALSE)
  d$来源文件 <- basename(f)                      # basename()：只取文件名，去掉路径
  d
}
sales_all2 <- sales_files %>%                   # 以文件路径向量作为数据流起点
  lapply(read_with_source) %>%                  # 批量读入并给每行补“来源文件”
  do.call(rbind, .)                             # 把结果列表拆包，按行合并成一张总表
sales_dept <- sales_all2 %>% group_by(部门) %>% 
  summarise(销售额合计 = round(sum(销售额), 1), 月均销售额 = round(mean(销售额), 1),
            .groups = "drop") %>% arrange(desc(销售额合计))  # 合并后的总表直接接 dplyr 管道
write.xlsx(sales_dept, file.path(输出目录, "部门销售汇总.xlsx"), overwrite = TRUE)  # 导出汇总成果

# ── 9.4 批量生成文件：一拆多（for + write.xlsx）────────────────────────────────
payroll <- staff %>% mutate(应发合计 = 岗位工资 + 绩效工资 + 出勤补贴 + 奖金)  # 先算好每人工资条要用的列
payslip_dir <- file.path(输出目录, "工资条")
dir.create(payslip_dir, showWarnings = FALSE)   # dir.create()：写文件前先确保目标文件夹存在
# 批量写文件前先用少量行试跑，确认路径、文件名、列都正确再全量运行，避免一次生成一堆垃圾文件
for (i in seq_len(nrow(payroll))) {             # seq_len(nrow())：1 到行数，安全遍历每一行
  一个人 <- payroll[i, , drop = FALSE]           # 注意逗号：取第 i 行；drop=FALSE 保持数据框结构
  write.xlsx(一个人, paste0(payslip_dir, "/", payroll$员工编号[i], "_", payroll$姓名[i], "_工资条.xlsx"),
             overwrite = TRUE)                  # paste0() 拼文件名：路径 + 一人一文件
}
file.exists(paste0(payslip_dir, "/E01_张莉_工资条.xlsx"))  # 检查第一份是否生成


# ══════════════════════════════════════════════════════════════════════════════
# 第 10 部分　数据清洗（上）：缺失值、类型与字符串（第 10 讲）【必会｜难点：假缺失、类型污染】
# ══════════════════════════════════════════════════════════════════════════════

# ── 10.1 缺失值体检：从“有没有”到“在哪一行” ───────────────────────────────────
anyNA(dirty_intern)                             # anyNA()：整张表有没有缺失值（一句话判断）
any(is.na(dirty_intern$满意度))                 # any() + is.na()：单独看某一列有没有缺失
sum(is.na(dirty_intern))                        # 整张表缺失值总个数
colSums(is.na(dirty_intern))                    # 每列各缺几个：直接定位问题列
complete.cases(dirty_intern)                    # complete.cases()：逐行判断是否完整（注意必须传数据框）
sum(complete.cases(dirty_intern))               # 完全干净的行数
sum(!complete.cases(dirty_intern))              # 含缺失的行数
dirty_intern[!complete.cases(dirty_intern), c("姓名", "年龄", "月补贴", "满意度")]  # 揪出含缺失的行
which(is.na(dirty_intern$月补贴))                # which(is.na())：缺失值在第几个位置
is.na(c("", " ", "未填写", "面议"))              # 假缺失：空串、空格、“未填写”都不是 NA，is.na 全 FALSE
fake_blank_count <- sapply(dirty_intern, function(v) sum(v == "" | v == " ", na.rm = TRUE))  # 逐列数“空字符串/单空格”
unique(dirty_intern$月补贴)                      # unique()：看一列到底有哪些奇怪取值（“3,000”“面议”）
unique(dirty_intern$性别)                        # F/M 混写：真实缺失查不出，但会影响分组

# ── 10.2 缺失处理三策略：绕开、删除、填补 ──────────────────────────────────────
mean(dirty_intern$满意度)                       # 不处理 NA：均值直接是 NA
sat_rm <- mean(dirty_intern$满意度, na.rm = TRUE)  # 策略一“绕开”：na.rm 只算非缺失，记得报告实算人数
sat_n <- sum(!is.na(dirty_intern$满意度))       # 实算人数
dirty_complete <- dirty_intern %>% na.omit()     # 策略二“删除”：一列缺就连整行删（株连式，慎用）
sat_mean_fill <- ifelse(is.na(dirty_intern$满意度), sat_rm, dirty_intern$满意度)  # 策略三“均值填补”：用均值替换 NA
sat_median_fill <- ifelse(is.na(dirty_intern$满意度), median(dirty_intern$满意度, na.rm = TRUE), dirty_intern$满意度)  # 中位数填补：对极端值更稳健
sd(dirty_intern$满意度, na.rm = TRUE)           # 原始标准差
sd(sat_mean_fill)                               # 均值填补后标准差变小：制造“大家很一致”的假象

# ── 10.3 类型转换：转不动会变 NA 并警告 ────────────────────────────────────────
as_num_warn <- suppressWarnings(as.numeric("20岁"))  # 带单位的字符串强转数值 → NA，并给警告（警告是线索，别忽略）
as_character_num <- as.character(123)           # 数值转字符：安全，得到 "123"
as.numeric(c("10", "20", "30"))                 # 纯数字字符可安全转数值

# ── 10.4 清洗脏表：去空格、去单位、统一标签、去符号 ─────────────────────────────
clean <- dirty_intern %>%                       # 另存一份再改（管道不修改原对象）：原始数据是唯一的“后悔药”
  mutate(
    姓名 = trimws(姓名),                         # trimws()：去掉首尾空格，姓名列清洗标配
    年龄 = as.numeric(gsub("岁", "", 年龄)),     # gsub() 去掉“岁”再转数值；不先去单位会多造缺失
    月补贴 = suppressWarnings(as.numeric(gsub(",", "", 月补贴))),  # 去千分位逗号；“面议”转成 NA（抑制警告只为日志整洁）
    联系电话 = gsub("[^0-9]", "", 联系电话),    # 正则 [^0-9]：去掉所有非数字字符，统一成纯数字
    标签 = paste0(姓名, "（", 实习单位, "）")    # paste0()：拼接姓名与单位；同一 mutate 中可用前面刚清洗好的姓名
  ) %>%
  mutate(性别 = case_when(                        # 统一性别编码：M/m → 男，F/f → 女，其余保持原值
    性别 %in% c("男", "M", "m") ~ "男",
    性别 %in% c("女", "F", "f") ~ "女",
    TRUE ~ NA_character_                          # 字符分支的缺失必须写 NA_character_
  ))
table(nchar(clean$联系电话))                    # 清洗验收：nchar() 统计每人电话位数，确认全部为 11 位
str(clean[, c("姓名", "性别", "年龄", "月补贴", "满意度", "联系电话")])  # 改完类型立刻 str() 验收
colSums(is.na(clean))                           # 清洗后再次体检：缺失集中在哪几列、各几个
write.xlsx(clean, file.path(输出目录, "实习登记_已清洗.xlsx"), overwrite = TRUE)  # 清洗结果另存新文件，不覆盖原始数据

# ── 10.5 字符串函数：截取、判断、匹配、替换、拼接、拆分 ────────────────────────
address_one <- "上海市浦东新区世纪大道88号"
nchar(address_one)                              # nchar()：字符个数（一个汉字算 1 个字符）
substr(address_one, 1, 3)                       # substr()：按起止位置截取 → “上海市”
substring(address_one, 7)                       # substring()：只给起点，截到末尾
startsWith(address_one, "上海")                 # startsWith()：是否以指定字符串开头，返回逻辑值
endsWith(address_one, "号")                     # endsWith()：是否以指定字符串结尾
sh_address <- grepl("上海", clean$登记地址)      # grepl()：返回逻辑向量（有 l 就是 logical），筛选行用它
sum(sh_address)                                 # 上海地址条数
grep("上海", clean$登记地址)                     # grep()：返回匹配的位置（下标），不带 l
grep("上海", clean$登记地址, value = TRUE)       # grep(value=TRUE)：返回匹配的内容
grepl("上海|北京", clean$登记地址)               # 正则 |：表示“或”，匹配上海或北京
has_number <- grepl("[0-9]", clean$登记地址)     # 正则 [0-9]：是否含门牌号数字
sum(has_number)                                 # 含门牌号的地址数
sub("上海市", "上海", address_one)               # sub()：只替换第一处匹配
gsub("区", " 区", address_one)                   # gsub()：替换所有匹配
gsub("[^0-9]", "", "+86-138-0000-0001")         # 正则组合：[] 内取反，只保留数字
trimws("  张伟  ")                               # trimws()：去首尾空格
paste("上海", "海关")                            # paste()：默认用一个空格分隔拼接
paste0("上海", "海关")                           # paste0()：无分隔符拼接
paste(c("上海", "北京"), collapse = "、")        # collapse：把整个向量压成一个字符串
strsplit("上海市/浦东新区/世纪大道", "/")         # strsplit()：拆分结果是 list，不是向量
strsplit("上海市/浦东新区/世纪大道", "/")[[1]]    # 用 [[1]] 剥出第一段结果向量
car_brands <- sapply(strsplit(rownames(mtcars), " "), `[`, 1)  # 批量拆分并取第一段：从车型名提品牌
head(car_brands)                                # 前几个品牌
text_lines <- readLines(file.path(数据目录, "text_sample.txt"), encoding = "UTF-8")  # readLines()：按行读文本
text_all <- paste(text_lines, collapse = "")    # 先拼成一整段
text_cn <- gsub("[^一-龥]", "", text_all)        # 只保留汉字，去掉标点/数字/空白
char_n <- nchar(text_cn)
two_char <- substring(text_cn, 1:(char_n - 1), 2:char_n)  # substring 向量化：两字滑动窗口切词
word_freq <- sort(table(two_char), decreasing = TRUE)  # 统计两字词频并降序
head(word_freq, 8)                              # 高频两字组合（土办法会切出无意义组合，专业分词需 jiebaR）


# ══════════════════════════════════════════════════════════════════════════════
# 第 11 部分　数据清洗（下）：频数、去重、匹配、连接与宽长转换（第 11 讲）【必会｜易错：join 丢行、pivot 一格多值】
# ══════════════════════════════════════════════════════════════════════════════

# ── 11.1 频数与比例：table / prop.table / margin ──────────────────────────────
origin_tab <- sort(table(roster$生源地), decreasing = TRUE)  # sort(table())：按人数降序的频数表
# 【易错】prop.table() 只能吃 table/矩阵，不能直接喂原始向量；必须先 table() 再 prop.table()
round(prop.table(origin_tab) * 100, 1)          # prop.table(表)：频数变比例；×100 成百分比
class_dorm_tab <- table(roster$班级, roster$宿舍楼)  # 两个变量做交叉表（行 = 班级，列 = 宿舍楼）
round(prop.table(class_dorm_tab), 3)            # 不写 margin：占总数的比例
round(prop.table(class_dorm_tab, 1), 3)         # margin=1：按行，每一行合计为 1（班级内部构成）
round(prop.table(class_dorm_tab, 2), 3)         # margin=2：按列，每一列合计为 1（宿舍楼内部构成）

# ── 11.2 去重：unique / duplicated / distinct ─────────────────────────────────
length(unique(signin$学号))                     # unique()：去重后的不同学号数（35）
sum(duplicated(signin$学号))                    # duplicated()：第 2 次及以后出现标 TRUE，统计重复条数（2）
signin[duplicated(signin$学号), ]               # 直接取出重复的后一条记录
nrow(signin %>% distinct())                     # distinct() 整行去重：两次签到时间不同，37 行一条都去不掉
签到_最早 <- signin %>% arrange(签到时间) %>% distinct(学号, .keep_all = TRUE)  # 先按时间排序，再按学号去重并保留其余列 → 保留最早
nrow(签到_最早)                                 # 37 条变 35 人
签到_最晚 <- signin %>% arrange(desc(签到时间)) %>% distinct(学号, .keep_all = TRUE)  # 规则反过来就是保留最晚
签到_最早 <- 签到_最早 %>% arrange(学号)         # 按学号排好，便于后续 match 对齐

# ── 11.3 查找匹配：match 与 %in% 找“谁没来” ───────────────────────────────────
match_pos <- match(students$学号, 签到_最早$学号)  # match(a, b)：a 的每个元素在 b 中的位置，找不到返回 NA
absent_students <- students[is.na(match_pos), c("学号", "姓名")]  # NA 的位置就是没签到的人
nrow(absent_students)                           # 缺勤 5 人
attendance_rate <- round(nrow(签到_最早) / nrow(students) * 100, 1)  # 出勤率：35 / 40 = 87.5%
match(c("王五", "王五 "), c("张三", "李四", "王五"))  # 看不见的空格也会匹配不上：所以 key 要用学号，不用姓名

# ── 11.4 表连接：left / inner / full / anti_join ──────────────────────────────
# 连接前先校验两表 key 唯一：右表 key 若有重复，join 后会行数膨胀（40 行可能变多行）
stopifnot(anyDuplicated(students$学号) == 0, anyDuplicated(roster$学号) == 0)
学生名册 <- students %>% left_join(roster %>% select(-姓名, -性别), by = "学号")  # left_join()：以左表为准贴右表信息，左表 40 行全保住
nrow(学生名册)                                  # 仍为 40 行
sum(is.na(学生名册$生源地))                     # 杜鹃在成绩表有、名册表没有 → 生源地为 NA（连接后第一件事查 NA）
join_suffix <- students %>% left_join(roster, by = "学号", suffix = c("_成绩", "_名册"))  # suffix：同名非 key 列自动加后缀
head(join_suffix[, c("姓名_成绩", "姓名_名册")], 3)  # 查看带后缀的两列
inner_n <- students %>% inner_join(roster, by = "学号") %>% nrow()  # inner_join()：只保留两边都有的 key（39 行，悄悄丢杜鹃）
full_n <- students %>% full_join(roster, by = "学号") %>% nrow()  # full_join()：两边都保留，对不上的补 NA（42 行）
only_students <- students %>% anti_join(roster, by = "学号")  # anti_join()：只在左表、不在右表的行（杜鹃）
only_roster <- roster %>% anti_join(students, by = "学号")  # 只在右表、不在左表的行（赵一鸣、钱多多）
origin_math <- 学生名册 %>% filter(!is.na(生源地)) %>% group_by(生源地) %>% 
  summarise(人数 = n(), 数学均分 = round(mean(数学), 1), .groups = "drop") %>% 
  filter(人数 >= 3) %>% arrange(desc(数学均分))  # 连接后可按右表的生源地分组汇总；先剔除连接失败产生的 NA

# ── 11.5 宽长转换：pivot_longer 已在第 6 部分使用，这里做反向 pivot_wider ───────
宽表还原 <- 成绩长表 %>% pivot_wider(names_from = 科目, values_from = 分数)  # pivot_wider()：长表按“列名来源 / 值来源”转回宽表
dim(宽表还原)                                   # 120 行 → 40 行，宽长转换可逆
性别科目均分 <- 成绩长表 %>% group_by(性别, 科目) %>% 
  summarise(均分 = round(mean(分数, na.rm = TRUE), 1), .groups = "drop") %>% 
  pivot_wider(names_from = 科目, values_from = 均分)  # 汇总结果排成“性别 × 科目”交叉表（2 行 4 列）
class_origin_n <- 学生名册 %>% filter(!is.na(班级)) %>% count(班级, 生源地) %>% 
  pivot_wider(names_from = 生源地, values_from = n, values_fill = 0)  # 一格多值先 count 压成一个值再转宽；values_fill=0 补 0（直接转会警告并变 list 列）

# ── 11.6 综合串联：清洗 → 连接 → 分组汇总 → 导出 ──────────────────────────────
intern_join <- clean %>% left_join(students %>% select(-姓名, -性别), by = "学号")  # 清洗后的实习表按学号连接成绩
nrow(intern_join)                               # 30 行全部对上
intern_summary <- intern_join %>% group_by(实习单位) %>% 
  summarise(人数 = n(), 补贴均值 = round(mean(月补贴, na.rm = TRUE), 0),
            实报补贴人数 = sum(!is.na(月补贴)), 数学均分 = round(mean(数学), 1),
            .groups = "drop") %>% arrange(desc(人数))  # 按实习单位汇总：均值 + 实报人数一起报告
write.xlsx(intern_summary, file.path(输出目录, "实习情况汇总.xlsx"), overwrite = TRUE)  # 最终成果导出 Excel


# ══════════════════════════════════════════════════════════════════════════════
# 第 12 部分　回归分析（第 12 讲）【必会｜难点：残差诊断、预测区间、相关≠因果】
# ══════════════════════════════════════════════════════════════════════════════

# ── 12.1 相关分析：先看图、再算数 ─────────────────────────────────────────────
cor_study_math <- cor(students$学习时长, students$数学)  # cor(x, y)：线性相关系数，范围 [-1, 1]
cor_with_na <- cor(students$语文, students$数学)  # 任一列有 NA，cor() 默认直接返回 NA
cor_complete <- cor(students$语文, students$数学, use = "complete.obs")  # use="complete.obs"：只用两列都完整的行
cor_matrix <- students %>% select(数学, 学习时长, 出勤率, 作业完成率) %>% cor() %>% round(3)  # 选数值列 → 两两相关系数矩阵；自变量高度相关会导致多重共线性，单个系数可能不显著
anscombe_cors <- sapply(1:4, function(i) cor(anscombe[[paste0("x", i)]], anscombe[[paste0("y", i)]]))  # 安斯库姆四重奏：相关系数几乎相同但图形完全不同
round(anscombe_cors, 3)                         # 提醒：相关系数只测线性关系，对异常值敏感，务必先画图
png(file.path(图形目录, "07b_anscombe四重奏.png"), width = 1000, height = 800, res = 120)
par(mfrow = c(2, 2))                            # 2×2 画布：四组数据的相关系数几乎一样，图形却完全不同
for (i in 1:4) {
  xv <- anscombe[[paste0("x", i)]]
  yv <- anscombe[[paste0("y", i)]]
  plot(xv, yv, pch = 19, col = "steelblue", main = paste("anscombe", i), xlab = paste0("x", i), ylab = paste0("y", i))
  abline(lm(yv ~ xv), col = "red", lwd = 2)     # 每组都看似同一条“最佳直线”，但第 2 组是抛物线、第 4 组靠单点撑起
}
dev.off()

# ── 12.2 一元/多元线性回归：lm() 与 summary() ──────────────────────────────────
fit_lm <- lm(数学 ~ 学习时长 + 出勤率 + 作业完成率, data = students)  # lm(y ~ x1 + x2, data=)：最小二乘线性回归
# 【必会】summary(lm) 分四块读：Call；Residuals；Coefficients（Estimate 系数、Pr(>|t|) p 值）；底部（R²、调整 R²、F 检验）
summary(fit_lm)                                 # summary()：系数、标准误、t 值、p 值、R²、F 检验一起看
coef(fit_lm)                                    # coef()：只取回归系数向量；多元系数须说“其他变量保持不变”，显著只代表统计关联，不等于因果
confint(fit_lm)                                 # confint()：系数的 95% 置信区间
r2_lm <- summary(fit_lm)$r.squared              # $r.squared：决定系数 R²
adj_r2_lm <- summary(fit_lm)$adj.r.squared      # $adj.r.squared：调整 R²，惩罚变量个数，多元回归重点看它
fit_simple <- lm(数学 ~ 学习时长, data = students)  # 只放一个变量的精简模型
c(单变量调整R2 = summary(fit_simple)$adj.r.squared, 三变量调整R2 = adj_r2_lm)  # 比较调整 R² 判断加变量是否值得
fit_quad <- lm(数学 ~ 学习时长 + I(学习时长^2), data = students)  # I()：保护 ^，让公式真的计算平方项

# ── 12.3 拟合值、残差与残差诊断 ────────────────────────────────────────────────
fitted_values <- fitted(fit_lm)                 # fitted()：模型认为“应该”是多少
resid_values <- residuals(fit_lm)               # residuals()：残差 = 实际值 − 拟合值
diag_df <- students %>% mutate(拟合值 = fitted_values, 残差 = resid_values) %>% select(拟合值, 残差)  # 残差诊断数据框
p_resid <- diag_df %>% ggplot(aes(x = 拟合值, y = 残差)) +
  geom_point(color = "steelblue", size = 2.5) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "red") +  # 残差应随机分布在 0 线两侧
  labs(title = "残差图：检查模型是否漏掉系统性规律", x = "拟合值", y = "残差") + theme_bw()
png(file.path(图形目录, "07_回归线与残差线段.png"), width = 900, height = 600, res = 120)
plot(students$学习时长, students$数学, pch = 19, col = "steelblue",
     xlab = "学习时长", ylab = "数学成绩", main = "单变量回归线与残差线段")
abline(fit_simple, col = "red", lwd = 2)        # abline(单变量模型)：直接画回归直线
segments(x0 = students$学习时长, y0 = students$数学,
         x1 = students$学习时长, y1 = fitted(fit_simple),
         col = "grey50", lty = 2)               # segments()：从实际点到拟合点画竖线，即残差线段
dev.off()

# ── 12.4 预测：点预测、置信区间、预测区间、外推风险 ───────────────────────────
new_student <- data.frame(学习时长 = c(8, 10), 出勤率 = 0.9, 作业完成率 = 80)  # newdata 必须是数据框，列名与建模时完全一致
pred_point <- predict(fit_lm, newdata = new_student)  # predict()：点预测
pred_ci <- predict(fit_lm, newdata = new_student, interval = "confidence")  # 置信区间：平均值（回归线）的范围
pred_pi <- predict(fit_lm, newdata = new_student, interval = "prediction")  # 预测区间：某一个体的范围，一定更宽
pred_pi[, c("lwr", "upr")] - pred_ci[, c("lwr", "upr")]  # 对比两个区间的宽度（预测区间更宽）
extrapolate <- predict(fit_lm, newdata = data.frame(学习时长 = 40, 出勤率 = 0.9, 作业完成率 = 80))  # 模型会机械延长直线，不给出任何外推警告
range(students$学习时长)                        # 先看建模数据范围：超出范围（外推）的预测不可信

# ── 12.5 回归图：ggplot2 + geom_smooth(method="lm") ───────────────────────────
p_reg <- students %>% ggplot(aes(x = 学习时长, y = 数学)) +
  geom_point(color = "grey45") +
  geom_smooth(method = "lm", formula = y ~ x, se = TRUE, color = "tomato") +  # method="lm" 才是线性回归；默认是 loess
  labs(title = "学习时长与数学成绩：线性拟合 + 95% 置信带", x = "学习时长", y = "数学成绩") + theme_bw()
p_reg_group <- students %>% ggplot(aes(x = 学习时长, y = 数学, color = 性别)) +  # color 映射分组 → 每个性别各拟合一条回归线
  geom_point(alpha = 0.7) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE) +
  labs(title = "按性别分组回归", x = "学习时长", y = "数学成绩", color = "性别")
p_reg_quad <- students %>% ggplot(aes(x = 学习时长, y = 数学)) +
  geom_point(color = "grey45") +
  geom_smooth(method = "lm", formula = y ~ x + I(x^2), se = FALSE, color = "darkgreen") +  # 二次曲线：公式中用 I(x^2) 保护平方项
  labs(title = "二次项拟合", x = "学习时长", y = "数学成绩") + theme_bw()
ggsave(file.path(图形目录, "08_分性别回归.png"), plot = p_reg_group, width = 7, height = 5, dpi = 150)


# ══════════════════════════════════════════════════════════════════════════════
# 第 13 部分　决策树（第 13 讲）【必会｜易错：忘写 type="class"、只看准确率不看基线】
# ══════════════════════════════════════════════════════════════════════════════

# ── 13.1 数据准备：分类标签必须是因子 ─────────────────────────────────────────
packages_tree <- packages %>% mutate(是否重点查验 = factor(是否重点查验, levels = c("否", "是")))  # 标签转因子，rpart 才知道做分类树
table(packages_tree$是否重点查验)                # 查看类别分布：多数类占比高 → 类别不平衡，后面不仅要看准确率，还要看混淆矩阵/查全率/查准率
round(prop.table(table(packages_tree$是否重点查验)), 3)  # 两类各自占比

# ── 13.2 划分训练集与测试集：set.seed + sample ─────────────────────────────────
set.seed(100)                                   # 固定随机种子，保证划分可复现；种子只对紧随其后的随机过程生效，重抽前要再设
n_pkg <- nrow(packages_tree)
train_idx <- sample(1:n_pkg, size = round(n_pkg * 0.7))  # sample()：无放回随机抽 70% 行号
train_pkg <- packages_tree[train_idx, ]         # 训练集：给模型学习
test_pkg <- packages_tree[-train_idx, ]         # 测试集：负号剔除训练行，留作“没见过的数据”
nrow(train_pkg); nrow(test_pkg)                 # 420 / 180
table(train_pkg$是否重点查验); table(test_pkg$是否重点查验)  # 检查两边类别分布是否大致一致

# ── 13.3 建模与读树：rpart() ──────────────────────────────────────────────────
fit_tree <- rpart(是否重点查验 ~ 商品类别 + 入境口岸 + 申报价值 + 通关时间,
                  data = train_pkg, method = "class")  # rpart(标签 ~ 特征, method="class")：递归划分建分类树
print(fit_tree)                                 # 读树：节点号、分裂条件、样本数 n、loss、判成类别 yval、各列概率
fit_tree$variable.importance                    # 变量重要性：各特征对降低不纯度的贡献
leaves_default <- sum(fit_tree$frame$var == "<leaf>")  # 统计叶节点个数
png(file.path(图形目录, "09_决策树_base.png"), width = 1100, height = 750, res = 120)
plot(fit_tree, uniform = TRUE, margin = 0.12, main = "重点查验分类树（base 画法）")  # plot() 画树骨架
text(fit_tree, use.n = TRUE, all = TRUE, cex = 0.7)  # text() 标节点信息；两行必须连着跑
dev.off()
png(file.path(图形目录, "10_决策树_rpart.plot.png"), width = 1200, height = 800, res = 130)
rpart.plot::rpart.plot(fit_tree, type = 2, extra = 104, fallen.leaves = TRUE,
                       cex = 0.7, main = "重点查验分类树（rpart.plot）")  # rpart.plot()：更美观的树图
dev.off()

# ── 13.4 预测：类别概率 vs 预测类别 ───────────────────────────────────────────
prob_tree <- predict(fit_tree, test_pkg, type = "prob")  # 默认 predict 给概率矩阵：行 = 样本，列 = 类别
head(prob_tree, 3)                              # 每行两列概率，和为 1
pred_tree <- predict(fit_tree, test_pkg, type = "class")  # 想要类别必须显式写 type="class"
class(pred_tree)                                # 返回 factor
tree_result <- data.frame(实际 = test_pkg$是否重点查验, 预测 = pred_tree,
                          最大概率 = round(apply(prob_tree, 1, max), 3))  # apply(矩阵, 1, max)：按行取最大概率
head(tree_result, 5)                            # 查看逐条预测
tree_result[tree_result$实际 != tree_result$预测, ]  # 看看判错的样本，以及模型当时有多“自信”

# ── 13.5 混淆矩阵、准确率与基线 ───────────────────────────────────────────────
cm_tree <- table(预测 = pred_tree, 实际 = test_pkg$是否重点查验)  # 混淆矩阵：行 = 预测，列 = 实际，对角线为判对数
cm_tree
acc_tree <- sum(diag(cm_tree)) / sum(cm_tree)   # 准确率 = 对角线之和 / 总数
acc_tree_alt <- mean(pred_tree == test_pkg$是否重点查验)  # 等价写法：向量化比较后取均值
baseline_tree <- max(table(test_pkg$是否重点查验)) / nrow(test_pkg)  # 基线：全部猜多数类能达到的准确率；准确率高于基线才有意义
round(c(模型准确率 = acc_tree, 多数类基线 = baseline_tree), 3)  # 准确率必须和基线比，否则数字没有意义

# ── 13.6 过拟合与树的大小：训练集 vs 测试集、cp 与 minsplit ─────────────────────
pred_train_tree <- predict(fit_tree, train_pkg, type = "class")
acc_train_tree <- mean(pred_train_tree == train_pkg$是否重点查验)  # 训练集准确率
round(c(训练集 = acc_train_tree, 测试集 = acc_tree), 3)  # 两者差距越大，过拟合风险越高
fit_tree_big <- rpart(是否重点查验 ~ 商品类别 + 入境口岸 + 申报价值 + 通关时间,
                      data = train_pkg, method = "class", cp = 0.001, minsplit = 5)  # 放宽 cp（分裂门槛）和 minsplit（最少样本数），让树长大
leaves_big <- sum(fit_tree_big$frame$var == "<leaf>")  # 大树的叶节点数
acc_train_big <- mean(predict(fit_tree_big, train_pkg, type = "class") == train_pkg$是否重点查验)
acc_test_big <- mean(predict(fit_tree_big, test_pkg, type = "class") == test_pkg$是否重点查验)
data.frame(树 = c("默认", "放大"), 叶节点数 = c(leaves_default, leaves_big),
           训练集准确率 = round(c(acc_train_tree, acc_train_big), 3),
           测试集准确率 = round(c(acc_tree, acc_test_big), 3))  # 对照表：树越大训练集越好看；测试集小幅波动不能当作“越大越好”，需要交叉验证


# ══════════════════════════════════════════════════════════════════════════════
# 第 14 部分　聚类分析（第 14 讲，无学生版，按教师版原文核对）【必会｜难点：标准化、如何选 k】
# ══════════════════════════════════════════════════════════════════════════════

# ── 14.1 数据标准化：不同量纲必须先拉到同一把尺子 ─────────────────────────────
customer_x <- customers %>% select(身高, 体重, 月消费, 到店频率)  # 聚类特征矩阵：真实客群列不参与聚类
customer_scaled <- customer_x %>% scale()        # scale()：每列减均值、除以标准差，变成均值 0、标准差 1
round(colMeans(customer_scaled), 10)            # colMeans()：标准化后各列均值应为 0
round(apply(customer_scaled, 2, sd), 6)         # apply(矩阵, 2, sd)：各列标准差应为 1
round(apply(customer_x, 2, sd), 1)              # 原始量纲差异大：月消费标准差远大于身高/到店频率

# ── 14.2 K 均值聚类：kmeans() ────────────────────────────────────────────────
set.seed(2026)
km_raw <- kmeans(customer_x, centers = 3, nstart = 25)  # 不标准化直接聚类：大尺度变量“月消费”主导距离
set.seed(2026)
km_std <- kmeans(customer_scaled, centers = 3, nstart = 25)  # nstart=25：多组随机初值取最优，降低局部最优风险
table(km_raw$cluster, customers$真实客群)       # 不标准化：高频轻享与中频品质被合并，低频囤货被拆开
table(km_std$cluster, customers$真实客群)       # 标准化后：三个客群被清楚分开
km_std$size                                     # 每群样本数
round(km_std$centers, 2)                        # 每群中心（标准化尺度：0=平均，正=偏大，负=偏小）
km_std$tot.withinss                             # 组内平方和：越小说明群内越紧凑
km_std$betweenss                                # 组间平方和：越大说明群间越分开
round(km_std$betweenss / km_std$totss, 3)       # 组间平方和 / 总平方和：可粗略当作聚类解释力
round(aggregate(customer_x, by = list(组 = km_std$cluster), FUN = mean), 1)  # aggregate()：回到原始量纲看各群均值，便于命名
customers$聚类 <- factor(km_std$cluster)        # 聚类编号只是标签（无大小/优劣顺序），转因子供 ggplot2 着色
p_cluster <- customers %>% ggplot(aes(x = 身高, y = 月消费, color = 聚类, shape = 真实客群)) +
  geom_point(size = 2.5, alpha = 0.8) +
  labs(title = "K 均值聚类结果（标准化后）", x = "身高（cm）", y = "月消费（元）",
       color = "机器聚类", shape = "真实客群") + theme_bw()
ggsave(file.path(图形目录, "11_kmeans聚类.png"), plot = p_cluster, width = 8, height = 5, dpi = 150)

# ── 14.3 如何选 k：肘部法则 ──────────────────────────────────────────────────
wss_elbow <- sapply(1:8, function(k) {          # sapply 批量尝试 k = 1 到 8
  set.seed(2026)                                # 每次用同一个种子，保证比较公平
  kmeans(customer_scaled, centers = k, nstart = 25)$tot.withinss
})
elbow_df <- data.frame(k = 1:8, 组内平方和 = wss_elbow)
p_elbow <- elbow_df %>% ggplot(aes(x = k, y = 组内平方和)) +
  geom_line(color = "steelblue", linewidth = 1) +
  geom_point(size = 3, color = "steelblue") +
  scale_x_continuous(breaks = 1:8) +
  labs(title = "肘部法则：找曲线由陡变缓的拐点", x = "类别数 k", y = "组内平方和") + theme_bw()
ggsave(file.path(图形目录, "12_肘部法则.png"), plot = p_elbow, width = 7, height = 4.5, dpi = 150)
# 【难点】肘部法则的局限：没有唯一“正确 k”；还要结合业务可解释性、每群规模是否过小、换种子/方法是否稳定

# ── 14.4 层次聚类：dist() → hclust() → cutree() ───────────────────────────────
customer_dist <- dist(customer_scaled)          # dist()：计算样本两两欧氏距离矩阵
round(as.matrix(customer_dist)[1:5, 1:5], 2)    # as.matrix()：把距离对象转成普通矩阵查看前 5×5
customer_hc <- hclust(customer_dist, method = "ward.D2")  # hclust()：层次聚类；method 决定连接方式（ward.D2 倾向紧凑且大小相近的簇），结果会随方法变
png(file.path(图形目录, "13_层次聚类树状图.png"), width = 1100, height = 700, res = 120)
plot(customer_hc, main = "客户层次聚类树状图（切成 3 类）", xlab = "", sub = "", cex = 0.6)
rect.hclust(customer_hc, k = 3, border = "red")  # rect.hclust()：在树状图上框出 3 个簇
dev.off()
hc_groups <- cutree(customer_hc, k = 3)         # cutree()：在 k=3 处切一刀，得到每个样本的簇编号
table(hc_groups)                                # 各簇人数
split(customers$客户编号, hc_groups)             # split()：按簇编号拆出各簇客户编号列表，方便逐群检查

# ── 14.5 关联规则三个指标（概念补充，不依赖 arules 包）──────────────────────────
rule_A <- packages$商品类别 == "数码电子"        # 前件 A：商品是数码电子
rule_B <- packages$是否重点查验 == "是"          # 后件 B：被重点查验
support_ab <- mean(rule_A & rule_B)             # 支持度：A 和 B 同时出现的比例（常不常见）
confidence_ab <- sum(rule_A & rule_B) / sum(rule_A)  # 置信度：在 A 出现的条件下 B 出现的比例（准不准）
lift_ab <- confidence_ab / mean(rule_B)         # 提升度：置信度 ÷ B 本身的出现率；>1 才说明有正向关联
round(c(支持度 = support_ab, 置信度 = confidence_ab, 提升度 = lift_ab), 3)


# ══════════════════════════════════════════════════════════════════════════════
# 第 15 部分　R Markdown 与可复现报告（第 15 讲）【必会｜易错：echo/include/eval 混用、干净会话】
# ══════════════════════════════════════════════════════════════════════════════
# 三段结构：YAML 头（--- 夹住，冒号后要有空格） + Markdown 正文 + ```{r} 代码块。
# 块选项：echo=FALSE 只藏代码留结果；include=FALSE 代码和结果都不显示但照跑（setup 块）；eval=FALSE 只显示不运行。
# 三个高频报错：① 工作目录不对找不到数据（setup 里写对路径）；② object not found（knit 在干净会话跑，包和数据必须写进 .Rmd）；
#              ③ YAML 格式错（冒号后没空格、Tab 缩进、少了 ---）。行内代码 `r 表达式` 是报告自动更新的关键。

# ── 15.1 先备份再改数据：可复现流程的安全习惯 ─────────────────────────────────
backup_ok <- file.copy(file.path(数据目录, "students.csv"),
                        file.path(输出目录, "students_原始备份.csv"), overwrite = TRUE)  # file.copy()：改数据前先留备份

# ── 15.2 生成一份最小但完整的 .Rmd（YAML 头 + 正文 + 代码块）────────────────────
rmd_data_path <- normalizePath(数据目录, winslash = "/")  # .Rmd 里写成绝对路径，避免 knit 工作目录不同找不到数据
rmd_file <- file.path(输出目录, "复习示例报告.Rmd")
rmd_lines <- c(
  "---",                                        # YAML 头开始：两行 --- 夹住的元信息
  'title: "期末复习 R Markdown 示例报告"',       # 标题；冒号后必须有空格
  'author: "R 语言期末复习"',                   # 作者
  'date: "`r Sys.Date()`"',                     # 行内 R 代码：knit 时自动填入当天日期
  "output: html_document",                      # 输出 HTML（也可以改 word_document；不要选需要 LaTeX 的 pdf_document）
  "---",
  "",
  "```{r setup, include=FALSE}",                 # setup 必须放最前面：后面正文的行内代码依赖它读入的数据
  "knitr::opts_chunk$set(echo = FALSE, warning = FALSE, message = FALSE, fig.width = 7, fig.height = 4.5)",  # 全局块选项：隐藏代码、关警告、设图尺寸
  "library(ggplot2)",                           # knit 在干净会话运行，依赖包必须在 .Rmd 内加载
  paste0('dat <- read.csv("', rmd_data_path, '/students.csv", fileEncoding = "UTF-8", check.names = FALSE)'),  # 数据也必须在 .Rmd 内读入
  "```",
  "",
  "## 一、数据概况",
  "",
  "本班共 `r nrow(dat)` 名学生，数学平均分为 `r round(mean(dat$数学, na.rm = TRUE), 1)` 分。",  # 正文行内代码：数字由数据算出，数据变报告自动变
  "",
  "### 数学成绩分布",
  "",
  "```{r hist, echo=FALSE}",                     # echo=FALSE：只显示图，不显示绘图代码
  'dat %>% ggplot(aes(x = 数学)) + geom_histogram(binwidth = 5, fill = "steelblue", color = "white") + labs(title = "数学成绩分布", x = "分数", y = "人数") + theme_bw()',
  "```",
  "",
  "### 三科均分表",
  "",
  "```{r table}",
  "tab <- data.frame(科目 = c('语文', '数学', '英语'), 均分 = c(round(mean(dat$语文, na.rm = TRUE), 1), round(mean(dat$数学, na.rm = TRUE), 1), round(mean(dat$英语, na.rm = TRUE), 1)))",
  "knitr::kable(tab, caption = '三科平均分（缺失值不计入）')",  # kable()：把数据框排成规整表格并加表题
  "```",
  "",
  "## 二、结论",
  "",
  "数学成绩中位数为 `r round(median(dat$数学, na.rm = TRUE), 1)` 分；共有 `r sum(is.na(dat$语文)) + sum(is.na(dat$英语))` 个缺考成绩。"
)
writeLines(rmd_lines, rmd_file, useBytes = TRUE)  # 把 .Rmd 写到输出目录
file.exists(rmd_file)                           # 确认源文件生成
md_file <- file.path(输出目录, "复习示例报告.md")
rmd_wd <- getwd()                               # 记下当前工作目录，knit 完要恢复
setwd(输出目录)                                  # 切到输出目录再 knit，让 figure/ 图片也生成在输出目录内
knitr::knit(basename(rmd_file), output = basename(md_file), quiet = TRUE)  # knit()：执行代码块并生成 Markdown（不需要 pandoc）
setwd(rmd_wd)                                   # 恢复工作目录，避免影响后续操作
file.exists(md_file)                            # 确认 Markdown 报告已生成
if (rmarkdown::pandoc_available()) {            # pandoc 可用时再渲染成 HTML/Word
  rmarkdown::render(rmd_file, output_format = "html_document", quiet = TRUE)  # render()：一键渲染，等价于点 Knit
} else {
  message("未检测到 pandoc：已生成 .Rmd 与 .md；安装 pandoc 后可再执行 ", 
          "rmarkdown::render(rmd_file, output_format = \"html_document\")。")
}


# ══════════════════════════════════════════════════════════════════════════════
# 运行完成检查（可作为自测：每个对象都应存在且无错误）
# ══════════════════════════════════════════════════════════════════════════════
cat("全部知识块已执行完毕。\n")
cat("学生数：", nrow(students), "｜包裹数：", nrow(packages),
    "｜客户数：", nrow(customers), "｜签到去重后：", nrow(签到_最早), "\n")
cat("核心结果：数学回归调整R² =", round(adj_r2_lm, 3),
    "｜决策树测试准确率 =", round(acc_tree, 3),
    "｜K均值组间占比 =", round(km_std$betweenss / km_std$totss, 3), "\n")
cat("输出目录：", 输出目录, "\n")
print(list.files(输出目录, recursive = TRUE))

