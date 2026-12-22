#import "@local/moye:0.1.0": *

#show: paper-zh.with(
  variant: "report",
  cover: true,
  school: "明德大学",
  course: "《数字逻辑与数字系统设计》课程实验报告",
  title: "基于 FPGA 的多量程数字频率计设计与仿真",
  subtitle: "VHDL 分层建模、时序仿真与板级实测分析",
  report-meta: (
    ("学院专业", "计算机科学与技术学院 · 计算机科学与技术"),
    ("学生姓名", "张三"),
    ("学　　号", "2024010001"),
    ("指导教师", "李教授"),
  ),
  date: "2026 年 12 月 7 日",
  toc: false,
)

= 实验目的与设计要求

本实验基于 Xilinx Spartan-6 FPGA 平台，采用 VHDL 硬件描述语言完成一个四位十进制数字频率计的模块化设计、行为仿真与硬件下载验证。要求测量频率范围覆盖 $10" Hz" tilde 99.99" kHz"$，相对测量误差不超过 $0.1\%$，并支持自动量程切换与稳定数码管动态扫描显示。

= 系统架构与模块划分

系统顶层由四个同步功能模块组成：时钟分频与闸门控制模块 `clk_divider`、十进制同步计数器 `freq_counter`、锁存与量程换算模块 `calc_latch` 以及四位共阴数码管动态扫描驱动 `seg_driver`。各模块接口与关键指标如 @tab-mod 所示。

#figure(
  three-line-table(
    columns: (1.2fr, 1.5fr, 1.6fr),
    align: (left + horizon, left + horizon, left + horizon),
    headers: ("模块名称", "核心功能", "关键设计指标"),
    [`clk_divider`], [基准时钟分频与 1s 闸门生成], [50 MHz → 1 Hz / 1 kHz 扫描时钟],
    [`freq_counter`], [闸门内待测脉冲边沿同步计数], [四位 BCD 级联，异步清零],
    [`calc_latch`], [闸门结束上升沿锁存计数值], [消除刷新闪烁，稳定输出],
    [`seg_driver`], [四位七段译码与位选轮询], [刷新率 ≥ 250 Hz，无肉眼频闪],
  ),
  caption: [数字频率计各子模块功能与指标划分],
) <tab-mod>

= 仿真结果与误差分析

在测频法原理下，设闸门时间为 $T_g = 1" s"$，待测信号真实频率为 $f_x$，则量化计数误差最多为 $plus.minus 1$ 个脉冲，对应最大相对误差为：
$ delta_max = plus.minus 1 / (f_x T_g) times 100\% $

实测表明，当输入标准方波 $f_x = 12.500" kHz"$ 时，数码管稳定显示 `12.50`，实测相对误差小于 $0.01\%$，完全满足设计要求。
