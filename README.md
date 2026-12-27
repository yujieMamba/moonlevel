# MoonLevel · 水准网平差与高程不确定度

同一段路从 A 经 B 到 C 测得高差 1.503 米，直接测 A 到 C 却只有 1.500 米。两条路线相差 3 毫米，该把改正数分给谁？MoonLevel 用测段的观测标准差确定权重，给出各点高程、每段改正数和结果的不确定度。适用于小型水准网、外业复核和多期监测程序。

## 安装与第一次计算

本版 CI 使用 `moonc 1.0.0-rc3+59b6157b9`、配套 Core、`moon` 和 `moonrun 0.1.20261218`。除随工具链提供的 Core 外，无需其他运行库。JS 运行示例需 Node.js。native 在 Ubuntu 使用 GCC，Windows 用户也可以在 WSL Ubuntu 中运行 native。

```sh
moon new demo --user test --name demo
cd demo
moon add yujieMamba/moonlevel@0.2.2
```

把 `cmd/main/moon.pkg` 替换为以下内容。

```moonbit
import {
  "yujieMamba/moonlevel" @level,
}

pkgtype(kind: "executable")
```

把 `cmd/main/main.mbt` 替换为以下程序。A 的已知高程是 100 米，三段的标准差均为 2 毫米。

```moonbit
fn run() -> Unit raise @level.LevelError {
  let book = @level.parse_survey("M,A,100\nD,A,B,1.002,2\nD,B,C,0.501,2\nD,A,C,1.500,2")
  let output = book.report(3.0)
  println(output.heights)
  println(output.residuals)
  println(output.checks)
}

fn main {
  run() catch { _ => abort("invalid survey") }
}
```

```sh
moon run cmd/main --target wasm-gc --deny-warn
```

第一张表中 B 为 101.001 米，C 为 101.501 米，标准差均约 1.633 毫米。第二张表按输入顺序给出约 −1、−1、+1 毫米的改正数。第三张表的回路闭合差约 3 毫米，标准差约 3.464 毫米。末位舍入因后端而异。

从 0.1.x 升级：`diagnose()` 的调用和原字段读取方式不变。`Diagnostics` 增加了按测段编号索引的 `roundoff`，单位与标准化残差相同。若手工构造旧结构体，需要补上 `roundoff: []`（不使用额外输入舍入量）。通常应直接使用 `diagnose()` 的结果。

## 输入约定

- `M,点名,固定高程米` 和 `D,起点,终点,高差米,标准差毫米` 每行一条。高差等于终点减起点。**直接构造 `Shot` 时 `sigma` 用米**，表格解析器负责毫米到米的换算。
- 点名按首次出现顺序从 0 编号，区分大小写。限 1 到 48 个 ASCII 字母、数字、下划线或连字符。允许空行、整行 `#` 注释、字段两侧空白。只收定点十进制，不支持引号、科学计数法或本地化小数点。
- 输入总长度不超过 2,097,152 个字符串代码单元，每行正文至多 256 个代码单元（不计 LF 或 CRLF，计入行尾空格），数值字段至多 24 个字符且最多 15 个数字（含前导零）。2 到 256 个点、1 到 8192 个测段，允许重测，拒绝自环和重复控制点。高程、读数和观测高差绝对值上限为 1,000,000 米，测段标准差在 `[0.000001, 100]` 米内。
- `Survey.report` 返回三段 CSV 文本，调用方自行保存。导入电子表格时将点名列设为文本，防止名称被自动转换。库不读文件、不发网络请求。处理外部数据时请在读入前限制输入大小。

对于可按表格精度往返还原的十进制读数与高程，差分时会补偿转换为 `Double` 的舍入误差。表格中的标准差由毫米直接换算为米，平差迭代时补偿逆方差权重的舍入误差。外业归算分别累计前后视距，并在扣除视准误差时保留低位。这样，换算和求和产生的误差不易改变临界判断。输出仍为浮点数。

## 三种工作流

|使用者|可运行程序|决策依据|
|---|---|---|
|外业质检|[field](examples/field/main.mbt) 用 `reduce_run` 汇总前后视读数与视距，再用 `check_pair` 核对往返方向|视准误差按毫米/米扣除，精度参数用毫米/√千米。示例往返差约 0.8 毫米，合并高差 0.9994 米。先检查 `accepted`；合并后若低于原始测段的标准差下限，`can_insert()` 为假，仍可读质检结果，但不能把合并值直接作为测段入网。|
|内业平差|[adjustment](examples/adjustment/main.mbt) 用带点名观测表生成高程、残差和回路表|`correction` 为拟合高差减观测值，`z` 为空表示移除该段会失去基准，无法据此判异常。`report(3.0)` 标出绝对标准化残差至少为 3 的测段。|
|监测系统|[monitoring](examples/monitoring/main.mbt) 对齐两期点名，用 `changes` 比较，再用 `forecast` 估算补测收益|Q 点位移约 −16 毫米，超出示例阈值。额外直测预计可将本期 Q 点标准差降至约 1.633 毫米。每个候选方案单独评价。|

## 从观测到精度

1. `Network::new` 保存输入快照。用 `components` 检查连通分量，`critical_lines` 找出移除后会失去基准的测段。`closure` 支持沿反向行走，重复使用同一观测时按净系数计算方差。`circuits` 只枚举基本回路。单条附合路线可以直接用 `balance_route`。`RoutePoint.correction` 表示从起点到该点的累计改正量，相邻两点的差才是该段的改正量。
2. `adjust` 消去固定点，以路径高程为初值，最小化各测段改正数除以标准差后的平方和。分开保留基准权重和点间权重，用对角缩放的 Cholesky 分解求解，再在测段上迭代改正。设自由点数为 n、测段数为 m，普通平差的时间为 O(m + n³)，空间为 O(m + n²)。`robust` 使用有权重下限的 Huber 迭代，不会自动删除测段。`converged` 为真要求迭代高程变化足够小，且通过当前分段的平衡检查。若校正步跨越分段边界，不能用原分段的曲率证明收敛。若两组冲突观测在近乎平坦的目标函数上缓慢移动，到迭代上限仍可能返回 `false`；请勿将这种结果作为已收敛解。
3. `Solution.precision` 由同一分解求协方差，以强连接邻点或基准为参照回代并逐列检查平衡，避免长公共路径掩盖短测段对偏差的影响。`elevation` 和 `difference` 返回估值及标准差。后者在相近方差相减时改用三角分解传播。`contrast` 可计算线性组合。`diagnose` 返回冗余度和单位权中误差，零自由度时后者为 `None`。先验精度不会再乘以该统计量。协方差逐列精化的时间为 O(n³ + nm)。对初算冗余度低于 `1/16` 的非关键段，诊断会单独删段重算，避免两个近似相等的方差相减；每次重算另需 O(m + n³) 时间。`omit` 对丢失基准或无法稳定重算的测段返回 `None`。
4. `budget` 分解单点方差，`bias_shift` 传播指定偏差，`omit` 估计留一影响，`check_benchmark` 释放一个控制点复核。`estimate_trend` 对独立多期估值拟合线性趋势，时间单位由调用方统一。完整签名见 [公开接口](pkg.generated.mbti)。

**怎样读 `RobustFit.objective`？** 判断是否收敛，请看 `RobustFit.converged`，不要看损失值的大小。`objective` 是用最终解和各测段的**原始标准差**计算的 Huber 损失之和。令 `z = |拟合高差 − 观测高差| / 原始标准差`，当 `z ≤ k` 时，该段贡献 `z² / 2`；否则贡献 `k × (z − k / 2)`。迭代时会设置权重下限，使有效标准差不超过 100 米；计算 `objective` 时不使用这个下限。

### 适用范围和错误

多期趋势要求时间严格递增。请尽量用相对于首期的时间，例如从首次观测起经过的秒数。若加权中心时刻的舍入误差超过加权时间标准差的百万分之一，`estimate_trend` 返回 `Numeric`，以免用错误的时刻预测位移和精度。此时可将各期及预测时刻减去相同的时间原点后重试。通过检查时，参考高程对应实际存储的参考时刻，预测标准差仍以该时刻近似加权中心。若浮点表示已无法在观测精度内复现拟合高程，函数也会返回 `Numeric`；请改用相对高程和相对时间。

固定点视为精确，测段独立。每个分量至少要有一个基准。仅关心相对结果时可显式调用 `with_local_datums`，并记录其 `artificial` 点。跨期比较由调用方保证同名点是相同物理点、垂直基准一致且两期独立。位移为后期减前期。`Survey.changes` 按点名对齐，检查点名集合和固定值，结果使用第一期的点号。底层 `Precision.changes` 只知道点号，调用方必须事先保证两期编号一致。稳健解的精度基于最后的有效权重。

处理 `LevelError` 时，`Invalid` 表示输入或参数不合法，`TooLarge` 表示规模越界，`Unanchored` 表示缺少基准，`Numeric` 表示数值条件不可靠。极端权比可能触发保护。该库使用稠密矩阵，不做空间坐标变换、相关测段联合平差或大规模稀疏解算。往返质检用 `|z| ≤ 阈值`，残差与位移告警用 `|z| ≥ 阈值`；比较时对边界保留约 `2.84e-14` 的相对舍入余量。

**为什么平差成功，报表却会失败？** 例如固定 A，按 A–B、B–C、A–C 的顺序观测，标准差分别为 0.001、0.001、100000 毫米。全网 `adjust()` 和 `precision()` 都能成功，但删去 A–B 后，B、C 只能通过权重极低的 A–C 连到基准。此时 `omit(0)` 返回 `None`。`diagnose()` 和 `report()` 需要完整的诊断结果，会抛出 `Numeric("ill-conditioned datum")`，而不是把该段的 `z` 留空。请核对标准差单位和基准连接；若只需高程，可直接读取原平差解的 `height()`。

`parse_survey` 保留表格的定点来源，不给原始读数额外加宽阈值。单独的 `Shot` 只有一个 `Double` 高差，无法区分原始小数与刚好舍入为该值的外业归算或往返合并结果。因此 `check_pair` 和 `Network::new` 对每个高差 x 按 `|x| × 2⁻⁵³ + |十进制补偿量|` 估计输入舍入界；往返质检考虑两次读数的舍入量，位移判定按测段对高程的影响传播舍入量。残差判定用各测段对该残差的实际影响传播输入舍入量，不按全网自由度切换规则，也不把留一预测当作额外观测。若有 u 条带舍入量的非关键测段，这一步耗时 O(m + u(n + m))，额外空间 O(m + n)。边界重叠时按含等号的方向判定，不改写标准化数值。若将表格导出为 `Shot` 再建网，原始来源信息丢失，极接近阈值时可能按含等号方向判定；这时宜用原表复核。阈值由使用者确定，标记供复核，不代表规范认定。

## 从仓库复现

```sh
moon version --all
moon info
moon fmt --check
moon check --target wasm-gc --deny-warn
moon build --target wasm-gc --deny-warn
moon test --target wasm-gc --deny-warn
moon run examples/field --target wasm-gc --deny-warn
moon run examples/adjustment --target wasm-gc --deny-warn
moon run examples/monitoring --target wasm-gc --deny-warn
```

将目标换成 `wasm`、`js` 或 `native` 可复现[四后端 CI](.github/workflows/ci.yml)。测试覆盖解析错误、无基准、病态权重、全固定点、256 点链、反向观测、独立期比较和补测预测。另用 Python 3 标准库的分数消元独立计算 24 组网络的 664 个高程与协方差参考值，转为小数后按绝对误差小于 `1e-8` 比较。可在仓库根目录重新生成并检查差异。

```sh
python3 tools/oracle.py
moon fmt
git diff --exit-code -- oracle_wbtest.mbt
```

## 来源和许可

项目采用 [MIT](LICENSE)。参考 GNU Gama 手册对测段的定义，未移植其程序。依赖、生成数据及再分发说明见 [NOTICE.md](NOTICE.md)，能力比较见[选题记录](docs/competition/duplicate-check.md)，版本变化见[更新记录](CHANGELOG.md)。使用 OpenAI Codex 辅助选题、算法实现、测试、调试与文档编写。所有演示观测均为合成数据。
