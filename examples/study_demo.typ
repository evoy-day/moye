#import "@local/moye:0.1.0": *

#show: study.with(
  title: "概率论与数理统计 · 期末核心讲义",
  subtitle: "随机变量分布、极限定理与参数估计 / 假设检验一站式梳理",
  course: "PROBABILITY & STATISTICS · 期末冲刺",
  author: "Moye Study Guide",
  date: "2026-12",
  tags: ("高频必考", "公式推导", "避坑指南"),
  theme: "slate", // 可选: "slate" | "forest" | "amber" | "berry"
  toc: true,
)

= 抽样分布与三大核心分布

数理统计的实质是由样本推断总体。设 $X_1, X_2, dots, X_n$ 为来自正态总体 $N(mu, sigma^2)$ 的简单随机样本，样本均值与样本方差分别为：
$ overline(X) = 1 / n sum_(i=1)^n X_i, quad S^2 = 1 / (n-1) sum_(i=1)^n (X_i - overline(X))^2 $

#definition(title: "三大抽样分布构造")[
  设 $Z_1, dots, Z_n$ 独立同分布于标准正态 $N(0, 1)$，且 $X tilde chi^2(n_1), Y tilde chi^2(n_2)$ 相互独立：
  - *$chi^2$ 分布*：$chi^2 = sum_(i=1)^n Z_i^2 tilde chi^2(n)$，满足 $E(chi^2) = n$，$D(chi^2) = 2n$。
  - *$t$ 分布*：若 $Z tilde N(0,1)$ 与 $X tilde chi^2(n)$ 独立，则 $T = Z / sqrt(X / n) tilde t(n)$。
  - *$F$ 分布*：$F = (X / n_1) / (Y / n_2) tilde F(n_1, n_2)$，且 $1 / F tilde F(n_2, n_1)$。
]

#theorem(title: "正态总体抽样分布基本定理（Fisher 定理）")[
  若 $X_1, dots, X_n$ 独立同分布于 $N(mu, sigma^2)$，则：
  1. $overline(X) tilde N(mu, sigma^2 / n)$，且 $overline(X)$ 与 $S^2$ *相互独立*；
  2. $((n - 1) S^2) / sigma^2 = 1 / sigma^2 sum_(i=1)^n (X_i - overline(X))^2 tilde chi^2(n - 1)$；
  3. $(overline(X) - mu) / (S / sqrt(n)) tilde t(n - 1)$ #badge("计算大题高频", kind: "warn")。
]

#pitfall(title: "样本方差分母与自由度极易混淆")[
  若总体均值 $mu$ *已知*，则 $1/sigma^2 sum_(i=1)^n (X_i - mu)^2 tilde chi^2(n)$（自由度为 $n$）；一旦换成未知均值估计 $overline(X)$，损失 1 个约束自由度，变为 $chi^2(n - 1)$，且构造 $S^2$ 时分母必须除以 $n - 1$ 才满足无偏性 $E(S^2) = sigma^2$。
]

= 单正态总体参数检验速览

#study-table(
  columns: (1.1fr, 1.3fr, 1.4fr, 1.5fr),
  headers: ("检验情形", [原假设 $H_0$], "检验统计量", "双侧拒绝域"),
  [均值（$sigma^2$ 已知）], [$mu = mu_0$], [$Z = (overline(X) - mu_0) / (sigma / sqrt(n))$], [$|Z| >= z_(alpha\/2)$],
  [均值（$sigma^2$ 未知）], [$mu = mu_0$], [$T = (overline(X) - mu_0) / (S / sqrt(n))$], [$|T| >= t_(alpha\/2)(n-1)$],
  [方差（$mu$ 未知）], [$sigma^2 = sigma_0^2$], [$chi^2 = ((n-1) S^2) / sigma_0^2$], [$chi^2 <= chi^2_(1-alpha\/2)$ 或 $>= chi^2_(alpha\/2)$],
)

#example(title: "正态均值单侧 t 检验（期末典型大题）")[
  某车间包装糖果净重 $X tilde N(mu, sigma^2)$（$sigma^2$ 未知）。随机抽取 $n = 9$ 袋，测得样本均值 $overline(x) = 511.2" g"$，样本标准差 $s = 9.8" g"$。在显著性水平 $alpha = 0.05$ 下，检验均值是否显著大于 $500" g"$？（已知 $t_(0.05)(8) = 1.8595$）
]

#solution[
  1. *提出假设*：$H_0: mu <= 500$，$H_1: mu > 500$（右侧检验）。
  2. *选取统计量*：因 $sigma^2$ 未知，采用 $T = (overline(X) - mu_0) / (S / sqrt(n)) tilde t(8)$。
  3. *代入计算*：
     $ t = (511.2 - 500) / (9.8 / sqrt(9)) = 11.2 / 3.267 approx 3.428 $
  4. *作出判决*：由于 $t = 3.428 > t_(0.05)(8) = 1.8595$，落入拒绝域，故在 $alpha = 0.05$ 水平下*拒绝 $H_0$*，认为净重显著大于 $500" g"$。
]

#tip(title: "如何 3 秒记住单侧/双侧临界值查表规则")[
  永远看备择假设 $H_1$ 的不等号箭头方向！$H_1: mu > mu_0$ 箭头向右，拒绝域就在右尾（$T >= t_alpha$）；$H_1: mu < mu_0$ 箭头向左，拒绝域就在左尾（$T <= -t_alpha$）；只有 $H_1: mu != mu_0$ 才把 $alpha$ 拆半成 $alpha\/2$ 放到双尾。
]

#summary-box(title: "考场 60 秒自检清单")[
  - 见到「独立正态样本 + 平方和」优先凑标准正态 $Z_i = (X_i - mu) / sigma$ 再套 $chi^2$ 分布。
  - 求置信区间与假设检验本为对偶关系：双侧检验拒绝域的补集恰好就是置信度 $1 - alpha$ 的双侧置信区间。
  - 验证 Python 数值计算时，注意 `scipy.stats.t.ppf(1 - alpha, df=n-1)` 对应上分位点 $t_alpha(n-1)$：
  ```python
  from scipy import stats
  t_crit = stats.t.ppf(0.95, df=8)  # 1.859548
  ```
]
