# -*- coding: utf-8 -*-
"""以第12讲学生版为底稿，逐块替换待答位置，生成作答稿。"""
import io, sys

SRC = r"D:\UserFiles\Desktop\Computer\R_Learning\第12讲_回归分析\第12讲_回归分析_学生版.R"
DST = r"D:\UserFiles\Desktop\Computer\R_Learning\第12讲_回归分析\第12讲_回归分析_学生版_已完成.R"

lines = io.open(SRC, encoding="utf-8-sig").read().split("\n")

# (起始行号1based, 期望原文行数, [期望原文...], [新内容...])
EDITS = [
    # 练习 1-2 参数填空
    (80, 1, ['round(cor(____[, c(____, ____, "hp", "disp", "drat")]), 3)'],
     ['round(cor(mtcars[, c("mpg", "wt", "hp", "disp", "drat")]), 3)']),
    # 1.3 先猜后跑
    (93, 1, ['# 我猜：有缺失时，相关系数默认会怎样？ ____'],
     ['# 我猜：有缺失时，相关系数默认会怎样？ 会直接返回 NA（语文有 1 人缺考，cor() 默认不跳过缺失值）']),
    # 练习 1-4 参数填空（2 行）
    (127, 2, ['round(c(cor(____$____, ____$y1), cor(anscombe$x2, anscombe$y2),',
              '        cor(____$____, ____$y3), cor(anscombe$x4, anscombe$y4)), 3)'],
     ['round(c(cor(anscombe$x1, anscombe$y1), cor(anscombe$x2, anscombe$y2),',
      '        cor(anscombe$x3, anscombe$y3), cor(anscombe$x4, anscombe$y4)), 3)']),
    # 练习 1-5 动手题
    (163, 1, ['# ____（在下方完成本题，并记录观察）'],
     ['round(cor(mtcars)[, "mpg"], 3)                  # mpg 与其余各变量的相关系数',
      'sort(abs(round(cor(mtcars)[, "mpg"], 3)))       # 按绝对值排一下，看谁最强',
      'plot(mtcars$wt, mtcars$mpg, pch = 19, col = "steelblue",',
      '     xlab = "车重（千磅）", ylab = "油耗（英里/加仑）", main = "车重与油耗")',
      'abline(lm(mpg ~ wt, data = mtcars), col = "red", lwd = 2)',
      '# ★ 观察（本机 R 4.6.1 实跑）：mpg 与其余变量的相关系数按绝对值从大到小是',
      '#   wt -0.868 > cyl -0.852 > disp -0.848 > hp -0.776 > drat 0.681 > vs 0.664',
      '#   > am 0.600 > carb -0.551 > gear 0.480 > qsec 0.419。',
      '#   相关性最强的一对是 mpg 与 wt（-0.868，强负相关）。',
      '#   散点图上点从左上向右下排成一条清晰的下降带，红色回归线也跟着向下，与 -0.868 一致。']),
    # 练习 2-1
    (195, 1, ['# ____（按本知识点的讲解独立写出代码；完成后保留对象 fit）'],
     ['fit <- lm(weight ~ height, data = women)']),
    # 练习 2-2
    (219, 1, ['# ____（按本知识点的讲解独立写出代码）'],
     ['summary(fit)']),
    # 练习 2-3
    (263, 1, ['# ____（按本知识点的讲解独立写出代码）  # 0.991：身高解释了体重 99% 的变异'],
     ['summary(fit)$r.squared                          # 0.991：身高解释了体重 99% 的变异']),
    # 练习 2-4 动手题
    (288, 1, ['# ____（在下方完成本题，并记录观察）'],
     ['f <- lm(mpg ~ wt, data = mtcars)',
      'summary(f)',
      '# ★ 观察（本机 R 4.6.1 实跑）：',
      '#   斜率 wt = -5.3445（约 -5.34）：车重每增加 1 千磅，油耗平均下降约 5.34 英里/加仑。',
      '#   R² = 0.7528（Adjusted R² = 0.7446）：车重解释了油耗约 75% 的变异。']),
    # 练习 3-1
    (318, 1, ['# ____（按本知识点的讲解独立写出代码）  # 拟合值：模型认为「应该」是多少'],
     ['fitted(fit)                                     # 拟合值：模型认为「应该」是多少']),
    # 3.1 segments（5 行：占位 + 4 行续行注释）
    (337, 5, ['# ____（按本知识点的讲解独立写出代码）  # 起点 x：身高',
              '# 起点 y：实际体重',
              '# 终点 x：身高不变（所以是垂直线）',
              '# 终点 y：模型预测的体重',
              '# lty = 2 表示虚线'],
     ['segments(x0 = women$height,        # 起点 x：身高',
      '         y0 = women$weight,        # 起点 y：实际体重',
      '         x1 = women$height,        # 终点 x：身高不变（所以是垂直线）',
      '         y1 = fitted(fit),         # 终点 y：模型预测的体重',
      '         col = "red", lty = 2)     # lty = 2 表示虚线']),
    # 练习 3-2 残差图（2 行）
    (356, 2, ['# ____（按本知识点的讲解独立写出代码）',
              '#'],
     ['plot(fitted(fit), residuals(fit), pch = 19, col = "steelblue",',
      '     xlab = "拟合值", ylab = "残差", main = "残差图")']),
    # 练习 3-3
    (381, 1, ['# ____（按本知识点的讲解独立写出代码；完成后保留对象 fit2）'],
     ['fit2 <- lm(weight ~ height + I(height^2), data = women)']),
    # 练习 3-4 动手题
    (417, 1, ['# ____（在下方完成本题，并记录观察）'],
     ['# （1）复现 women 的红色虚线残差图',
      'plot(women$height, women$weight, pch = 19, col = "steelblue",',
      '     xlab = "身高（英寸）", ylab = "体重（磅）", main = "红色虚线就是残差")',
      'abline(fit, col = "red", lwd = 2)',
      'segments(x0 = women$height, y0 = women$weight,',
      '         x1 = women$height, y1 = fitted(fit),',
      '         col = "red", lty = 2)',
      '',
      '# （2）lm(mpg ~ wt) 的残差图',
      'f <- lm(mpg ~ wt, data = mtcars)',
      'plot(fitted(f), residuals(f), pch = 19, col = "steelblue",',
      '     xlab = "拟合值", ylab = "残差", main = "lm(mpg ~ wt) 残差图")',
      'abline(h = 0, col = "red", lty = 2)',
      '# ★ 观察（本机 R 4.6.1 实跑并出图）：',
      '#   women 那张：残差呈明显 U 形 —— 两端为正、中间为负，说明直线漏掉了弧度。',
      '#   lm(mpg ~ wt) 这张：点大致散布在 0 附近，没有明显的 U 形或喇叭形；',
      '#   残差范围约 -4.5 到 6.9，低拟合值一端有几个偏大的正残差。']),
    # 练习 4-1
    (442, 1, ['# ____（按本知识点的讲解独立写出代码）'],
     ['predict(fit, newdata = 新人)']),
    # 练习 4-2
    (459, 1, ['# ____（按本知识点的讲解独立写出代码）  # 置信区间'],
     ['predict(fit, newdata = 新人, interval = "confidence")   # 置信区间']),
    # 练习 4-3
    (486, 1, ['# ____（按本知识点的讲解独立写出代码）'],
     ['predict(fit, newdata = data.frame(height = c(50, 90, 120)))']),
    # 练习 4-4 动手题
    (511, 1, ['# ____（在下方完成本题，并记录观察）'],
     ['f <- lm(mpg ~ wt, data = mtcars)',
      'predict(f, newdata = data.frame(wt = c(2.5, 3.5, 4.5)), interval = "prediction")',
      'predict(f, newdata = data.frame(wt = 10), interval = "prediction")',
      'range(mtcars$wt)',
      '# ★ 观察（本机 R 4.6.1 实跑）：',
      '#   wt = 2.5 → 23.92（预测区间 17.55 ~ 30.29）',
      '#   wt = 3.5 → 18.58（预测区间 12.25 ~ 24.90）',
      '#   wt = 4.5 → 13.24（预测区间 6.75 ~ 19.72）',
      '#   wt = 10  → -16.16（预测区间 -26.15 ~ -6.17）：油耗成了负数，显然不可信。',
      '#   原因：mtcars 的车重只在 1.513 ~ 5.424 千磅之间，10 千磅属于外推，',
      '#   模型只是把直线机械地延长出去。']),
    # 练习 5-1
    (555, 1, ['# ____（按本知识点的讲解独立写出代码）'],
     ['round(cor(states), 3)']),
    # 练习 5-2
    (577, 1, ['# ____（按本知识点的讲解独立写出代码；完成后保留对象 fit3）'],
     ['fit3 <- lm(Murder ~ Population + Illiteracy + Income + Frost, data = states)']),
    # 练习 5-3
    (611, 1, ['# ____（按本知识点的讲解独立写出代码；完成后保留对象 fit4）'],
     ['fit4 <- lm(Murder ~ Population + Illiteracy, data = states)']),
    # 练习 5-4 动手题
    (641, 1, ['# ____（在下方完成本题，并记录观察）'],
     ['f5 <- lm(mpg ~ wt + hp + disp, data = mtcars)',
      'summary(f5)',
      'cor(mtcars$disp, mtcars$wt)',
      '# ★ 观察（本机 R 4.6.1 实跑）：',
      '#   wt 显著（p = 0.00133，**）、hp 显著（p = 0.01097，*）、disp 不显著（p = 0.92851）。',
      '#   disp 不显著的原因：cor(mtcars$disp, mtcars$wt) = 0.888，排量与车重高度相关，',
      '#   放进同一个模型后 disp 的独立贡献被 wt 吸收掉了（多重共线性）。',
      '#   Adjusted R² = 0.8083。']),
    # 练习 6-1（5 行）
    (670, 5, ['# ____（按本知识点的讲解独立写出代码）', '#', '#', '#', '#'],
     ['ggplot(women, aes(x = height, y = weight)) +',
      '  geom_point(size = 3, color = "steelblue") +',
      '  geom_smooth(method = "lm", formula = y ~ x, color = "tomato") +',
      '  labs(title = "身高与体重", x = "身高（英寸）", y = "体重（磅）") +',
      '  theme_bw()']),
    # 练习 6-2（4 行）
    (697, 4, ['# ____（按本知识点的讲解独立写出代码）', '#', '#', '#'],
     ['ggplot(women, aes(x = height, y = weight)) +',
      '  geom_point(size = 3, color = "steelblue") +',
      '  geom_smooth(method = "lm", formula = y ~ x + I(x^2), color = "tomato") +',
      '  labs(title = "加了二次项的拟合") + theme_bw()']),
    # 练习 6-3（6 行）
    (717, 6, ['# ____（按本知识点的讲解独立写出代码）', '#', '#', '#', '#', '#'],
     ['ggplot(mtcars, aes(x = wt, y = mpg, color = factor(cyl))) +',
      '  geom_point(size = 3) +',
      '  geom_smooth(method = "lm", formula = y ~ x, se = FALSE) +',
      '  labs(title = "不同气缸数车型的车重—油耗关系",',
      '       x = "车重（千磅）", y = "油耗（英里/加仑）", color = "气缸数") +',
      '  theme_bw()']),
    # 练习 6-4（5 行）
    (741, 5, ['# ____（按本知识点的讲解独立写出代码）', '#', '#', '#', '#'],
     ['ggplot(mtcars, aes(x = wt, y = mpg)) +',
      '  geom_point(size = 2, color = "steelblue") +',
      '  geom_smooth(method = "lm", formula = y ~ x, color = "tomato") +',
      '  facet_wrap(~ cyl) +',
      '  labs(title = "按气缸数分面") + theme_bw()']),
    # 练习 6-5（5 行）
    (761, 5, ['# ____（按本知识点的讲解独立写出代码）', '#', '#', '#', '#'],
     ['ggplot(d, aes(x = 语文, y = 数学)) +',
      '  geom_point(size = 2, color = "steelblue", alpha = 0.8) +',
      '  geom_smooth(method = "lm", formula = y ~ x, color = "tomato") +',
      '  labs(title = "语文成绩与数学成绩的关系",',
      '       caption = "n = 39（1 人语文缺考未计入）") + theme_bw()']),
    # 练习 6-6 动手题
    (786, 1, ['# ____（在下方完成本题，并记录观察）'],
     ['# （1）带置信带的车重—油耗回归图',
      'ggplot(mtcars, aes(x = wt, y = mpg)) +',
      '  geom_point(size = 3, color = "steelblue") +',
      '  geom_smooth(method = "lm", formula = y ~ x, color = "tomato") +',
      '  labs(title = "车重与油耗的关系",',
      '       x = "车重（千磅）", y = "油耗（英里/加仑）") +',
      '  theme_bw()',
      '',
      '# （2）按变速箱类型（am）分组的版本',
      'ggplot(mtcars, aes(x = wt, y = mpg, color = factor(am))) +',
      '  geom_point(size = 3) +',
      '  geom_smooth(method = "lm", formula = y ~ x) +',
      '  labs(title = "不同变速箱类型的车重—油耗关系",',
      '       x = "车重（千磅）", y = "油耗（英里/加仑）",',
      '       color = "变速箱类型") +',
      '  theme_bw()',
      '',
      '# ★ 结果观察：',
      '#   （1）车重与 mpg 呈明显负相关，车越重，每加仑燃油行驶的里程越短。',
      '#   （2）am = 0 表示自动挡，am = 1 表示手动挡。',
      '#   （3）两类汽车的回归线均呈下降趋势，但斜率有所不同。',
      '#   （4）不能仅凭两条回归线的差异，就认定变速箱类型具有因果作用。']),
]

# 课后作业作答（插入到作业 5 题目之后、课堂小结之前）
HOMEWORK = [
    '',
    '# —— 作业 1　anscombe 四重奏 ——',
    '# (1) 四组分别跑 lm()，把斜率、截距、R² 列成表',
    '四组结果 <- data.frame(组 = paste0("第", 1:4, "组"),',
    '                       斜率 = NA_real_, 截距 = NA_real_, R2 = NA_real_)',
    'for (i in 1:4) {',
    '  x <- anscombe[[paste0("x", i)]]',
    '  y <- anscombe[[paste0("y", i)]]',
    '  m <- lm(y ~ x)',
    '  四组结果$斜率[i] <- round(coef(m)[2], 4)',
    '  四组结果$截距[i] <- round(coef(m)[1], 4)',
    '  四组结果$R2[i]   <- round(summary(m)$r.squared, 4)',
    '}',
    '四组结果',
    '# 本机 R 4.6.1 实跑：斜率 0.5001 / 0.5000 / 0.4997 / 0.4999，',
    '#   截距 3.0001 / 3.0009 / 3.0025 / 3.0017，R² 0.6665 / 0.6662 / 0.6663 / 0.6667 —— 几乎一模一样。',
    '',
    '# (2) 四张散点图',
    'par(mfrow = c(2, 2))',
    'for (i in 1:4) {',
    '  x <- anscombe[[paste0("x", i)]]; y <- anscombe[[paste0("y", i)]]',
    '  plot(x, y, pch = 19, col = "steelblue", main = paste("第", i, "组"),',
    '       xlim = c(4, 20), ylim = c(2, 14))',
    '  abline(lm(y ~ x), col = "red")',
    '}',
    'par(mfrow = c(1, 1))',
    '# 说明：四组的斜率、截距、R² 几乎完全相同，图形却完全不同 ——',
    '#   第 1 组是正常的线性关系；第 2 组是明显的抛物线，用直线拟合是错的；',
    '#   第 3 组本来是完美直线，被一个异常值把回归线拽歪；',
    '#   第 4 组十个点挤在一条竖线上，全靠最右边一个点撑出「相关」。',
    '#   相关系数和 R² 只衡量「线性」关系的强度，且对异常值极其敏感，',
    '#   所以永远要先画图再看数字。',
    '',
    '# —— 作业 2　mtcars ——',
    '# (1) lm(mpg ~ wt)：解释斜率并画残差图',
    'm1 <- lm(mpg ~ wt, data = mtcars)',
    'summary(m1)',
    '# 斜率 wt = -5.3445：车重每增加 1 千磅，油耗平均下降约 5.34 英里/加仑（本机 R 4.6.1 实跑）。',
    'plot(fitted(m1), residuals(m1), pch = 19, col = "steelblue",',
    '     xlab = "拟合值", ylab = "残差", main = "lm(mpg ~ wt) 残差图")',
    'abline(h = 0, col = "red", lty = 2)',
    '',
    '# (2) 再加 hp，比较 Adjusted R-squared',
    'm2 <- lm(mpg ~ wt + hp, data = mtcars)',
    'c(一元 = summary(m1)$adj.r.squared, 二元 = summary(m2)$adj.r.squared)',
    '# 本机实跑：0.7446 → 0.8148，加入 hp 后调整 R² 明显提升。',
    '',
    '# (3) 预测 wt = 3.0、hp = 120 的油耗，给出预测区间',
    'predict(m2, newdata = data.frame(wt = 3.0, hp = 120), interval = "prediction")',
    '# 本机实跑：21.78，预测区间 16.38 ~ 27.18。',
    '',
    '# —— 作业 3　state.x77 ——',
    '# (1) 复现回合 5 的四变量模型',
    'states <- as.data.frame(state.x77[, c("Murder", "Population",',
    '                                      "Illiteracy", "Income", "Frost")])',
    'f3 <- lm(Murder ~ Population + Illiteracy + Income + Frost, data = states)',
    'summary(f3)',
    '# 逐块读：Call 说明调用了什么模型；Residuals 是残差五数概括（越对称越好）；',
    '#   Coefficients 里 Population（p = 0.0173 *）与 Illiteracy（p = 2.19e-05 ***）显著，',
    '#   Income（p = 0.9253）与 Frost（p = 0.9541）不显著；',
    '#   底部 Residual standard error = 2.535（单位：每 10 万人），',
    '#   Multiple R² = 0.567，Adjusted R² = 0.5285，F 检验 p = 9.133e-08 说明模型整体有意义。',
    '',
    '# (2) 再挑两个变量加进去看 Adjusted R²',
    '# ⚠ state.x77 的真实列名是 "HS Grad" 与 "Life Exp"（带空格），不是题目里写的 HS.Grad / Life.Exp',
    's2 <- as.data.frame(state.x77[, c("Murder", "Population", "Illiteracy", "Income",',
    '                                  "Frost", "HS Grad", "Life Exp")])',
    'colnames(s2) <- make.names(colnames(s2))     # 变成 HS.Grad / Life.Exp 才能写进公式',
    'f6 <- lm(Murder ~ Population + Illiteracy + Income + Frost + HS.Grad + Life.Exp, data = s2)',
    'c(四变量 = summary(f3)$adj.r.squared, 六变量 = summary(f6)$adj.r.squared)',
    '# 本机实跑：0.5285 → 0.7687，提升明显；其中 Life.Exp 显著（p = 1.45e-08），',
    '#   Illiteracy 的系数从 4.14 降到 1.91，说明加入新变量后它的作用被重新分配了。',
    '',
    '# (3) 这个模型可以用来做什么、不可以用来做什么',
    '#   能做：说明在控制其他变量后，文盲率与谋杀率存在显著的统计关联，',
    '#         并可用州级社会经济指标粗略预测谋杀率的相对高低。',
    '#   不能做：不能断言「文盲导致谋杀」或「扫盲就能降低犯罪率」。',
    '#         文盲率很可能只是贫困、教育投入不足、社会分化等深层因素的代理变量；',
    '#         回归只给出统计关联，因果需要理论、实验设计与对业务的理解。',
    '',
    '# —— 作业 4　cb_packages.xlsx ——',
    '# (1) 先检查行数、缺失值和两列的类型，再建一元回归',
    'cb <- read_xlsx("cb_packages.xlsx")',
    'dim(cb)                                        # 3000 行 5 列',
    'sapply(cb, class)                              # 包裹编号/商品类别/入境口岸为字符，申报价值/通关时间为数值',
    'colSums(is.na(cb))                             # 五列均无缺失',
    'f4 <- lm(通关时间 ~ 申报价值, data = cb)',
    '',
    '# (2) 报告斜率、95% 置信区间和 R²',
    'summary(f4)',
    'confint(f4)',
    '# 本机 R 4.6.1 实跑：斜率 = -8.07e-05，95% CI (-2.52e-04, 9.02e-05)，p = 0.354 不显著；',
    '#   R² = 0.000286，Adjusted R² = -4.7e-05（比 0 还小）。',
    '',
    '# (3) 带置信带的回归图（3000 个点要用较小的 size 和 alpha）',
    'ggplot(cb, aes(x = 申报价值, y = 通关时间)) +',
    '  geom_point(size = 0.6, alpha = 0.3, color = "steelblue") +',
    '  geom_smooth(method = "lm", formula = y ~ x, color = "tomato") +',
    '  labs(title = "申报价值与通关时间", x = "申报价值", y = "通关时间") +',
    '  theme_bw()',
    '# 图上（本机实跑出图）：点几乎铺满整个矩形，回归线接近水平，置信带两端略宽。',
    '',
    '# (4) 结论：区分「统计显著」与「预测能力强」',
    '#   申报价值不能预测通关时间。斜率 p 值 0.354 远大于 0.05，95% 置信区间跨过 0，',
    '#   说明「申报价值对通关时间有作用」连统计显著性都不成立；',
    '#   R² 只有 0.0003，申报价值只解释了通关时间不到 0.03% 的变异，',
    '#   就算显著也几乎没有预测能力。',
    '#   更不能读成因果：通关时间更可能由口岸、品类、查验强度等未进模型的变量决定。',
    '',
    '# —— 作业 5　思考题：为什么不能接受「喝咖啡使人长寿」 ——',
    '# 依据本讲 5.5「回归能告诉你统计关联，因果需要理论、实验设计与对业务的理解」：',
    '#   1. 相关不等于因果。系数显著只说明「喝咖啡的人寿命更长」这一统计关联存在，',
    '#      不能说明是咖啡造成的；反向因果（身体好的人才有余裕喝咖啡）同样说得通。',
    '#   2. 遗漏变量偏误。收入、教育程度、医疗条件、生活方式既影响喝咖啡也影响寿命，',
    '#      它们没被放进模型，咖啡的系数就把这些因素的作用一并吸收了。',
    '#   3. 样本与外推。结论来自特定人群的观测数据，模型只在这批数据的范围内可信，',
    '#      换人群、换剂量、换冲泡方式都可能不成立，外推出来的数字只是猜测。',
    '#   4. 统计显著 ≠ 效应大。样本足够大时很小的差异也能显著，',
    '#      判断「值不值得为它改变行为」还要看效应量与置信区间。',
]

UN_SUMMARY_1 = '# ⚠【待确认-UN-001】课堂小结主观项，需学生本人填写｜线索：原稿此处留空，题目为「今天我最不确定的一个点」｜需：学生本人填写'
UN_SUMMARY_2 = '# ⚠【待确认-UN-002】课堂小结主观项，需学生本人填写｜线索：原稿此处留空，题目为「我卡住过的地方（哪个练习编号）」｜需：学生本人填写'

# 校验原稿行内容并自底向上替换
edits = sorted(EDITS, key=lambda e: -e[0])
for start, n, old, new in edits:
    i = start - 1
    actual = lines[i:i + n]
    if actual != old:
        print("MISMATCH at line", start)
        for a, b in zip(actual, old):
            print("  actual:", repr(a))
            print("  expect:", repr(b))
        sys.exit(1)
    lines[i:i + n] = new

# 课后作业插入点：作业 5 最后一行「请指出至少三个……」之后
anchor = '#    请指出至少三个让你无法接受「喝咖啡使人长寿」这一因果说法的理由。'
idx = next(i for i, l in enumerate(lines) if l == anchor)
lines[idx + 1:idx + 1] = HOMEWORK

# 课堂小结 UN 标记
a1 = '# 今天我最不确定的一个点是：'
i1 = next(i for i, l in enumerate(lines) if l == a1)
lines[i1 + 1:i1 + 1] = [UN_SUMMARY_1]
a2 = '# 我卡住过的地方（哪个练习编号）：'
i2 = next(i for i, l in enumerate(lines) if l == a2)
lines[i2 + 1:i2 + 1] = [UN_SUMMARY_2]

io.open(DST, "w", encoding="utf-8", newline="").write("\n".join(lines))
print("written:", DST, "lines:", len(lines))
