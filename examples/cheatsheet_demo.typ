#import "@local/moye:0.1.0": *

#show: cheatsheet.with(
  title: "概率论 & 数字逻辑 · 考前双栏速查卡",
  subtitle: "核心公式 · 激励表 · 二级结论",
  course: "2026 期末速查",
  date: "A4 双栏打印版",
  columns: 2,
  accent-color: "slate",
)

= 一、常用概率分布与数字特征

#compact-table(
  columns: (1.1fr, 1.4fr, 0.8fr, 0.9fr),
  headers: ("分布", "分布律 / 密度", "期望 E(X)", "方差 D(X)"),
  [$B(n, p)$], [$binom(n, k) p^k q^(n-k)$], [$n p$], [$n p q$],
  [$P(lambda)$], [$lambda^k / k! e^(-lambda)$], [$lambda$], [$lambda$],
  [$U(a, b)$], [$1 / (b - a)$], [$(a+b)/2$], [$(b-a)^2 / 12$],
  [$E(lambda)$], [$lambda e^(-lambda x), x>0$], [$1/lambda$], [$1/lambda^2$],
  [$N(mu, sigma^2)$], [$1/(sqrt(2pi)sigma) e^(-(x-mu)^2/(2sigma^2))$], [$mu$], [$sigma^2$],
)

#card(title: "期望、方差与协方差必背性质", color: "teal")[
  #formula-row("方差计算式", $D(X) = E(X^2) - [E(X)]^2$)
  #formula-row("线性组合方差", $D(a X + b Y) = a^2 D(X) + b^2 D(Y) + 2 a b "Cov"(X,Y)$)
  #formula-row("相关系数", $rho_(X Y) = "Cov"(X,Y) / sqrt(D(X) D(Y)), quad |rho_(X Y)| <= 1$)
  #formula-row("无记忆性", $P(X > s + t | X > s) = P(X > t)$, note: "仅几何分布与指数分布满足")
]

#card(title: "三大极限定理", color: "indigo")[
  - *切比雪夫不等式*：$P{|X - mu| >= epsilon} <= sigma^2 / epsilon^2$ #tag("常考估算", color: "amber")
  - *列维-林德伯格 CLT*：独立同分布均值 $mu$、方差 $sigma^2$，则
    $ (sum_(i=1)^n X_i - n mu) / (sqrt(n) sigma) arrow.r.long N(0, 1) $
  - *棣莫弗-拉普拉斯*：$X tilde B(n, p) => (X - n p) / sqrt(n p q) approx N(0, 1)$。
]

= 二、数字逻辑 · 布尔代数与化简

#card(title: "高频恒等式与吸收律", color: "amber")[
  #formula-row("德摩根律", $overline(A + B) = overline(A) overline(B), quad overline(A B) = overline(A) + overline(B)$)
  #formula-row("吸收律", $A + overline(A) B = A + B$)
  #formula-row("多余项定律", $A B + overline(A) C + B C = A B + overline(A) C$, note: "消除竞争冒险时反向加回冗余项 BC！")
  #formula-row("异或/同或", $A plus.o B = overline(A)B + A overline(B), quad A dot.o B = overline(A plus.o B)$)
]

= 三、触发器特性方程与激励表

#compact-table(
  columns: (0.8fr, 0.8fr, 0.8fr, 0.9fr, 0.9fr, 0.9fr),
  headers: ($Q^n$, $Q^(n+1)$, "D", "T", "J K", "S R"),
  color: "indigo",
  [0], [0], [0], [0], [0 ×], [0 ×],
  [0], [1], [1], [1], [1 ×], [1 0],
  [1], [0], [0], [1], [× 1], [0 1],
  [1], [1], [1], [0], [× 0], [× 0],
)

#card(title: "同步时序电路设计 6 步法", color: "rose")[
  1. 明确原始状态含义（Mealy 输出与输入有关，Moore 仅与现态有关）；
  2. 画原始状态图 / 状态表，用*隐含表*求最大等效类完成状态化简；
  3. 状态编码（邻接分配减少激励函数项数）；
  4. 按触发器激励表填次态卡诺图，化简驱动方程与输出方程；
  5. 检查自启动：将全部无效状态代入驱动方程验证能否进入有效循环 #tag("必查丢分点", color: "rose")；
  6. 画出规范逻辑电路图并标明 `CP` 与异步清零端。
]

#card(title: "竞争冒险判别与消除", color: "forest")[
  - *存在条件*：某输入变化时函数可化为 $F = A + overline(A)$（0 型险象）或 $F = A dot overline(A)$（1 型险象）。
  - *卡诺图判别*：两个相切的最小项圈未被第三个公共圈覆盖 → 必有静态险象。
  - *消除方法*：增加冗余卡诺圈（如补 `+ BC`）、引入选通脉冲或加滤波电容。
]

#colbreak()

= 四、置信区间与假设检验速查

#compact-table(
  columns: (1.1fr, 1.3fr, 1.5fr),
  headers: ("待估参数", "枢轴量", "1-α 置信区间"),
  color: "teal",
  [$mu$ ($sigma^2$ 已知)], [$(overline(X)-mu)/(sigma/sqrt(n)) tilde N(0,1)$], [$overline(X) plus.minus z_(alpha\/2) sigma/sqrt(n)$],
  [$mu$ ($sigma^2$ 未知)], [$(overline(X)-mu)/(S/sqrt(n)) tilde t(n-1)$], [$overline(X) plus.minus t_(alpha\/2)(n-1) S/sqrt(n)$],
  [$sigma^2$ ($mu$ 未知)], [$((n-1)S^2)/sigma^2 tilde chi^2(n-1)$], [$(((n-1)S^2)/chi^2_(alpha\/2), ((n-1)S^2)/chi^2_(1-alpha\/2))$],
)

#card(title: "两类错误与检验势（必考概念）", color: "amber")[
  - *第一类错误（弃真）*：$P("拒绝" H_0 | H_0 "为真") = alpha$（显著性水平）。
  - *第二类错误（取伪）*：$P("接受" H_0 | H_0 "为假") = beta$。
  - 样本量 $n$ 固定时，$alpha$ 减小会导致 $beta$ 增大；同时降低需增大 $n$。
]

= 五、数字逻辑 · 常用中规模器件（MSI）

#card(title: "译码器 / 数据选择器实现逻辑函数", color: "slate")[
  - *3-8 译码器（74LS138）*：低电平有效输出 $overline(Y_i) = overline(m_i)$，用与非门汇接所需最小项即可实现任意三变量函数。
  - *8 选 1 MUX（74LS151）*：选 3 个变量接地址端 $A_2 A_1 A_0$，数据端 $D_i$ 接第 4 个变量的常数/原/反（降维卡诺图法）。
  - *计数器模值改造*：同步清零看 `M-1` 状态，异步清零看 `M` 状态（闪态）#tag("极易错", color: "rose")。
]

#card(title: "噪声容限与扇出系数", color: "teal")[
  #formula-row("高电平噪声容限", $V_("NH") = V_("OH(min)") - V_("IH(min)")$)
  #formula-row("低电平噪声容限", $V_("NL") = V_("IL(max)") - V_("OL(max)")$)
  #formula-row("扇出系数", $N = min(I_("OH(max)") / I_("IH"), I_("OL(max)") / I_("IL"))$)
]

// 注：Mealy 状态表「次态/输出」须用 `\/` 表示横斜杠，避免 Typst 数学模式把 `/` 排成竖分数
#compact-table(
  columns: (0.9fr, 1.1fr, 1.1fr),
  headers: ("现态", [$X = 0$（次态/输出）], [$X = 1$（次态/输出）]),
  color: "slate",
  [$S_0$], [$S_0 \/ 0$], [$S_1 \/ 0$],
  [$S_1$], [$S_2 \/ 0$], [$S_1 \/ 1$],
)
