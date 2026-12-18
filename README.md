# FPGA 数字抢答器

基于领航者 ZYNQ-7020 开发板（xc7z020clg400-2）的纯 PL 数字抢答器，Verilog 实现，Vivado 2020.2 开发。

## 功能

- 8 路选手抢答按键（接 J3 奇数引脚），可设置 2~8 名选手；
- 4×4 矩阵键盘供主持人控制；
- 倒计时 10~99 秒可调，默认 30 秒、8 名选手；
- 首个有效按键锁定，其余选手被屏蔽；
- 抢跑检测，数码管显示 `EE + 组号`；
- 超时检测；
- LED 与蜂鸣器状态提示；
- 四位数码管显示倒计时与选手组号。

## 主持人按键

| 按键 | 功能 |
|---:|---|
| 0-9 | 输入所选参数 |
| 10 | 进入/退出设置 |
| 11 | 复位本轮 |
| 12 | 开始抢答 |
| 13 | 选择倒计时时间 |
| 14 | 选择选手人数 |
| 15 | 删除最低位输入 |

## 目录结构

```text
rtl/          Verilog 源码（顶层 top_quiz_buzzer、抢答控制器、矩阵键盘扫描、
              按键同步消抖、数码管显示、蜂鸣器/LED 提示等 8 个模块）
sim/          6 个 testbench（模块级 + 顶层集成）
constraints/  引脚与时钟约束 quiz_buzzer.xdc（50 MHz 系统时钟）
scripts/      Vivado 工程创建、综合检查、直接构建与一键仿真脚本
doc/          硬件接线说明与验证记录
```

## 仿真

在 PowerShell 中运行（脚本内 Vivado 路径按本机安装位置修改）：

```powershell
.\scripts\run_all_tests.ps1
```

6 个 testbench 全部通过，覆盖默认参数、设置输入、抢跑、锁定、超时、边界值等场景，详见 [doc/validation.md](doc/validation.md)。

## 构建

```powershell
vivado -mode batch -source .\scripts\build.tcl
```

采用直接构建流程（综合 → 布局布线 → 写 bitstream），不依赖 Vivado Run Manager。生成的 bitstream 位于 `prj/quiz_buzzer/quiz_buzzer.runs/impl_1/top_quiz_buzzer.bit`。

也可以用 `scripts/create_project.tcl` 在 Vivado 中重建工程后图形化操作。

## 硬件接线

选手按键接 J3 奇数引脚与 GND 之间，建议外接 10 kΩ 上拉到 J3 的 3.3 V（约束中也已启用内部上拉）。引脚对应表和注意事项见 [doc/hardware_wiring.md](doc/hardware_wiring.md)。

注意：J3 引脚与 RGB LCD 数据接口共用网络，使用抢答按键时不要同时驱动 LCD。

## 验证结果

- 仿真：6/6 testbench 通过；
- 综合：0 错误、0 警告；
- 时序：WNS = 14.386 ns，全部约束满足；
- 资源：788 LUT（1.48%）、595 寄存器（0.56%）；
- 实板验收：8 路按键映射、矩阵键盘、数码管、蜂鸣器/LED、倒计时、抢跑与超时均已在实物板上验证通过。
