# 生成期末复习整合脚本所需的示例数据（仅用于制数，不属于交付脚本）
set.seed(20261216)
base_dir <- "D:/UserFiles/Desktop/Computer/R_Learning/复习示例数据"
dir.create(base_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(file.path(base_dir, "月度销售"), showWarnings = FALSE, recursive = TRUE)

# ---------- 1. students.csv / students.xlsx ----------
n <- 40L
学号 <- sprintf("20240301%02d", 1:n)
姓名 <- c("张伟","王芳","李娜","刘洋","陈静","杨帆","赵敏","黄磊","周婷","吴倩",
          "徐强","孙丽","马超","朱琳","胡军","郭静","何平","高远","林晓","罗敏",
          "郑爽","梁宇","谢楠","宋佳","唐磊","韩雪","冯雪","于洋","董明","萧然",
          "程晨","曹阳","袁媛","邓超","许诺","傅宁","沈月","曾毅","彭飞","杜鹃")
性别 <- ifelse(1:n %% 2 == 1, "男", "女")
学习时长 <- round(runif(n, 4, 14), 1)
出勤率 <- round(runif(n, 0.72, 1.00), 2)
作业完成率 <- round(runif(n, 55, 100), 1)
基础分 <- 18 + 2.1 * 学习时长 + 0.28 * 作业完成率 + 22 * 出勤率 + rnorm(n, 0, 5)
语文 <- as.integer(round(pmin(100, pmax(40, 基础分 + 4 + rnorm(n, 0, 6)))))
数学 <- as.integer(round(pmin(100, pmax(42, 基础分 + rnorm(n, 0, 6)))))
英语 <- as.integer(round(pmin(100, pmax(42, 基础分 + 6 + rnorm(n, 0, 7)))))
语文[10] <- NA_integer_   # 吴倩缺考语文
英语[25] <- NA_integer_   # 唐磊缺考英语
students <- data.frame(学号, 姓名, 性别, 语文, 数学, 英语,
                       学习时长, 出勤率, 作业完成率, stringsAsFactors = FALSE)
write.csv(students, file.path(base_dir, "students.csv"), row.names = FALSE, fileEncoding = "UTF-8")
openxlsx::write.xlsx(students, file.path(base_dir, "students.xlsx"), overwrite = TRUE)

# ---------- 2. roster.csv（41 人：成绩表 39 人 + 两名只出现在名册的人；杜鹃不在名册） ----------
roster <- students[1:39, c("学号", "姓名", "性别")]
roster$班级 <- rep(c("经统2401", "经统2402"), length.out = nrow(roster))
roster$生源地 <- sample(c("上海","江苏","浙江","安徽","河南","山东","广东","四川","新疆","湖南"),
                        size = nrow(roster), replace = TRUE,
                        prob = c(.25,.16,.13,.09,.07,.07,.06,.06,.05,.06))
roster$宿舍楼 <- sample(c("东1","东2","西1","西2"), nrow(roster), replace = TRUE)
roster <- rbind(
  roster,
  data.frame(学号 = c("2024030141", "2024030142"), 姓名 = c("赵一鸣", "钱多多"),
             性别 = c("男", "女"), 班级 = c("经统2402", "经统2401"),
             生源地 = c("上海", "江苏"), 宿舍楼 = c("东2", "西1"), stringsAsFactors = FALSE)
)
write.csv(roster, file.path(base_dir, "roster.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# ---------- 3. signin.csv（37 条记录，35 个不同学号；赵敏、宋佳重复签到） ----------
absent <- c("刘洋", "马超", "罗敏", "冯雪", "于洋")
attend <- students[!students$姓名 %in% absent, c("学号", "姓名")]   # 35 人
minutes <- sort(sample(0:30, nrow(attend), replace = TRUE))
signin <- data.frame(
  学号 = attend$学号, 姓名 = attend$姓名,
  签到时间 = sprintf("2026-12-16 08:%02d:00", minutes),
  签到方式 = sample(c("扫码", "刷卡", "人脸"), nrow(attend), replace = TRUE),
  stringsAsFactors = FALSE
)
dup_names <- c("赵敏", "宋佳")
extra <- signin[match(dup_names, signin$姓名), ]
extra$签到时间 <- c("2026-12-16 08:36:00", "2026-12-16 08:43:00")
extra$签到方式 <- c("扫码", "刷卡")
signin <- rbind(signin, extra)
signin <- signin[order(signin$学号, signin$签到时间), ]
write.csv(signin, file.path(base_dir, "signin.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# ---------- 4. dirty_intern.csv（30 行 9 列；真缺失 8 个：年龄 2、月补贴 2、满意度 4） ----------
m <- 30L
age_num <- sample(20:24, m, replace = TRUE)
age_chr <- paste0(age_num, "岁")
age_chr[c(4, 11)] <- NA_character_
subsidy <- sample(c("3,000", "4,200", "5,000", "6,500", "面议"), m, replace = TRUE)
subsidy[c(8, 19)] <- NA_character_
satisfaction <- sample(1:5, m, replace = TRUE)
satisfaction[c(2, 9, 15, 22)] <- NA_integer_
company <- rep(c("德勤咨询", "中远海运集运", "京东物流", "普华永道", "顺丰速运", "菜鸟网络"),
               length.out = m)
addr_pool <- c("上海市浦东新区世纪大道100号", "上海市徐汇区漕溪北路88号",
               "上海市静安区南京西路", "上海市闵行区莘庄镇",
               "北京市朝阳区建国路66号", "北京市海淀区中关村大街",
               "广州市天河区体育西路12号", "广州市越秀区中山五路",
               "深圳市南山区科技园1号", "深圳市福田区深南大道",
               "杭州市西湖区文三路9号", "南京市鼓楼区中山北路",
               "成都市武侯区人民南路", "武汉市洪山区珞喻路")
address <- sample(addr_pool, m, replace = TRUE)
phone <- ifelse(1:m %% 3 == 1,
                sprintf("138-0000-%04d", 1:m),
                ifelse(1:m %% 3 == 2,
                       sprintf("139 0000 %04d", 1:m),
                       sprintf("1370000%04d", 1:m)))
intern_names <- students$姓名[1:m]
intern_names[c(3, 7, 16)] <- paste0(" ", intern_names[c(3, 7, 16)], " ")
sex_raw <- ifelse(students$性别[1:m] == "男", "M", "F")
sex_raw[seq(5, m, by = 7)] <- students$性别[1:m][seq(5, m, by = 7)]
dirty_intern <- data.frame(
  学号 = students$学号[1:m], 姓名 = intern_names, 性别 = sex_raw,
  年龄 = age_chr, 月补贴 = subsidy, 满意度 = satisfaction,
  登记地址 = address, 联系电话 = phone, 实习单位 = company,
  stringsAsFactors = FALSE
)
write.csv(dirty_intern, file.path(base_dir, "dirty_intern.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# ---------- 5. packages.csv（600 行，含二分类标签「是否重点查验」） ----------
np <- 600L
cat_pool <- c("数码电子", "美妆护肤", "服饰鞋包", "食品保健", "家居日用")
port_pool <- c("上海浦东", "广州白云", "杭州萧山", "郑州新郑")
商品类别 <- sample(cat_pool, np, replace = TRUE, prob = c(.30, .18, .22, .15, .15))
入境口岸 <- sample(port_pool, np, replace = TRUE, prob = c(.34, .26, .22, .18))
申报价值 <- round(pmin(20000, pmax(300, exp(rnorm(np, log(2600), 0.75)))), 0)
通关时间 <- round(pmin(72, pmax(1, 6 + 0.0018 * 申报价值 +
                                ifelse(商品类别 == "数码电子", 5, 0) +
                                rexp(np, rate = 1 / 9))), 1)
z_value <- as.numeric(scale(log(申报价值)))
z_time <- as.numeric(scale(通关时间))
score <- 0.95 * z_value +
  ifelse(商品类别 == "数码电子", 0.75, ifelse(商品类别 == "美妆护肤", 0.25, -0.20)) +
  ifelse(入境口岸 == "上海浦东", 0.20, -0.08) +
  0.22 * z_time + rnorm(np, 0, 0.42)
是否重点查验 <- ifelse(score > quantile(score, 0.72), "是", "否")
packages <- data.frame(
  包裹编号 = sprintf("P%04d", 1:np), 商品类别, 入境口岸, 申报价值, 通关时间,
  是否重点查验, stringsAsFactors = FALSE
)
write.csv(packages, file.path(base_dir, "packages.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# ---------- 6. 月度销售分表（5 个文件 × 8 行 = 40 行） ----------
staff <- data.frame(
  员工编号 = sprintf("E%02d", 1:8),
  姓名 = c("张莉", "王强", "赵婷", "陈鹏", "刘敏", "周杰", "孙悦", "李娜"),
  部门 = rep(c("华东一部", "华东二部", "华南一部", "华北一部"), each = 2),
  基数 = c(52, 45, 41, 48, 38, 44, 35, 40),
  stringsAsFactors = FALSE
)
for (mon in 1:5) {
  d <- staff
  d$月份 <- mon
  d$销售额 <- round(d$基数 + 2.4 * mon + rnorm(nrow(d), 0, 3.2), 1)
  d$订单数 <- as.integer(round(d$销售额 * 4.2 + rnorm(nrow(d), 0, 8)))
  d <- d[, c("月份", "员工编号", "姓名", "部门", "销售额", "订单数")]
  write.csv(d, file.path(base_dir, "月度销售", sprintf("sales_2025_%02d.csv", mon)),
            row.names = FALSE, fileEncoding = "UTF-8")
}

# ---------- 6b. staff.csv（批量生成工资条用） ----------
staff_salary <- data.frame(
  员工编号 = staff$员工编号, 姓名 = staff$姓名, 部门 = staff$部门,
  岗位工资 = c(6200, 5800, 6500, 6000, 5600, 5400, 5900, 5700),
  绩效工资 = c(1800, 1500, 2100, 1700, 1300, 1600, 1400, 1500),
  出勤补贴 = c(300, 300, 300, 300, 300, 300, 300, 300),
  奖金 = c(500, 400, 600, 450, 350, 400, 380, 420),
  stringsAsFactors = FALSE
)
write.csv(staff_salary, file.path(base_dir, "staff.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# ---------- 7. customers.csv（150 行，3 个真实客群，用于标准化与聚类） ----------
nk <- 150L
grp <- rep(c("高频轻享", "中频品质", "低频囤货"), each = 50)
height <- c(round(rnorm(50, 165, 4.2), 1), round(rnorm(50, 171, 4.5), 1), round(rnorm(50, 169, 4.8), 1))
weight <- c(round(rnorm(50, 55, 4.0), 1), round(rnorm(50, 65, 4.5), 1), round(rnorm(50, 78, 5.5), 1))
spend <- c(round(rnorm(50, 1000, 220), 0), round(rnorm(50, 1350, 260), 0), round(rnorm(50, 6800, 900), 0))
freq <- c(round(rnorm(50, 13, 2.0), 1), round(rnorm(50, 6, 1.2), 1), round(rnorm(50, 1.8, 0.6), 1))
customers <- data.frame(
  客户编号 = sprintf("C%03d", 1:nk), 身高 = height, 体重 = weight,
  月消费 = pmax(200, spend), 到店频率 = pmax(0.5, freq), 真实客群 = grp,
  stringsAsFactors = FALSE
)
customers <- customers[sample(nrow(customers)), ]
rownames(customers) <- NULL
write.csv(customers, file.path(base_dir, "customers.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# ---------- 7b. gdp_region.csv（分区域年度数据：折线图、分面、标注） ----------
years <- 2010:2024
region_base <- c(东部 = 45000, 中部 = 22000, 西部 = 18000, 东北 = 15000)
gdp_region <- do.call(rbind, lapply(names(region_base), function(rg) {
  growth <- if (rg == "东部") 0.075 else if (rg == "中部") 0.085 else if (rg == "西部") 0.09 else 0.055
  vals <- region_base[[rg]] * (1 + growth)^(years - 2010) + cumsum(rnorm(length(years), 0, 350))
  data.frame(年份 = years, 区域 = rg, GDP = round(vals, 1), stringsAsFactors = FALSE)
}))
write.csv(gdp_region, file.path(base_dir, "gdp_region.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# ---------- 8. 文本片段（字符串处理与词频演示） ----------
txt <- c(
  "报告指出，数字贸易快速发展，跨境电商成为外贸增长的新动能。",
  "各地持续优化营商环境，推动消费市场稳步恢复，数字消费活力增强。",
  "跨境电商企业加快品牌建设，数字贸易与消费市场形成良性互动。"
)
writeLines(txt, file.path(base_dir, "text_sample.txt"), useBytes = TRUE)

# ---------- 制数自检 ----------
cat("students:", nrow(students), "rows; NA =", sum(is.na(students)), "\n")
cat("roster:", nrow(roster), "\n")
cat("signin:", nrow(signin), "rows; unique id =", length(unique(signin$学号)),
    "; duplicated =", sum(duplicated(signin$学号)), "\n")
cat("dirty NA =", sum(is.na(dirty_intern)), "; by col:\n"); print(colSums(is.na(dirty_intern)))
cat("packages:", nrow(packages), "; positive rate =", round(mean(packages$是否重点查验 == "是"), 3), "\n")
cat("customers:", nrow(customers), "; groups:\n"); print(table(customers$真实客群))
cat("files:\n"); print(list.files(base_dir, recursive = TRUE))
