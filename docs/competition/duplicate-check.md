# 水准网平差选题与验收依据 · 2026-12-14

[GNU Gama §2.15](https://www.gnu.org/software/gama/manual/gama.html#Height-differences) 描述有向测段的高差和观测误差。MoonLevel 处理给定独立标准差及精确基准的有限一维网络。测量程序从多条测段估计点高程与协方差，外业质检从读数检查测段、往返和闭合差，监测系统通过独立两期观测计算位移和不确定度。以解析链路、分数消元对照、回路反向、冗余度守恒和三项实际调用验收。无需通用坐标转换和多维联合平差。

按 osc2026-guide 的 Project Research Guide 使用 `moon search 关键词 --limit 100 --json`。150 被服务拒绝，改用 100。检查 [MoonCakes](https://mooncakes.io) 各详情页、manifest、版本、下载量及校验 SHA-256 的源码包。另查 [官方清单](https://github.com/moonbitlang/awesome-moonbit)、[赛事仓库](https://github.com/moonbitlang/Hackathon2026) README/目录和 GitHub 仓库搜索。检索永久记录的预留、历史完成、外部对照和淘汰内容。已有 Petri 及 MRP 指纹直接排除，未复用既有项目。

|候选与检索词（含反查）|观测与判定|广度、用户、复用、低重叠、深度、验证、工期、维护|
|---|---|---|
|水准观测。moonlevel, leveling, levelling, geodesy, geodetic, surveying, height difference, network adjustment, GNU Gama, least squares, adjust_level, 高差、水准、平差|2 条 leveling、9 条 geodesy、7 条 network adjustment。下表近邻的核心处理均不同。|4/4/5/5/5/5/4/4，36，入选|
|物料计划。mrp, material requirements, lot sizing, bom explosion, plan_mrp, 物料需求|MRP 两条。工厂、采购、仓储的 BOM 需求展开、批量、追溯已有直接实现。|5/5/5/1/5/5/4/4，34，排除|
|离散并发模型。petri, pnml, reachability, fire_transition, 佩特里网、库所|Petri 91 条，PNML 两条。队列设计、流程测试和控制仿真的发射及死锁路径已有直接实现。|4/4/5/1/5/5/4/4，32，排除|

GitHub 指定 language:MoonBit，以 leveling/levelling/geodesy/surveying 并查得 29 条，精确 network adjustment/height difference/水准测量并查 0 条，moonlevel 0 条，MRP 或 material requirements 1 条，petri 或 PNML 3 条。hackathon moonbit 2026 得 19 条。各取首 100 条，仓库搜索不覆盖全部代码。搜索相关性可能出现误命中，未收录、未公开、后续发布及未被索引的行为不在结论内。

|MoonCakes 版本与检索时下载量|源码、测试和工作流对照|关系|
|---|---|---|
|[moongeodesy 0.2.5](https://mooncakes.io/docs/ChrisTu117/moongeodesy) 128|src/geodesic/polygon.mbt 与 rhumb_independent_test，椭球测地线、恒向线、局部坐标|同领域，输入地理坐标，输出几何量|
|[mooncrs 0.1.0](https://mooncakes.io/docs/wuhaiting321/mooncrs) 28|crs/transform.mbt 和 transform_a_test，投影和基准变换|同领域，单点变换不解观测方程|
|[moontin 0.2.1](https://mooncakes.io/docs/eisem/moontin) 47|comparison.mbt、comparison_wbtest、volume.mbt，LandXML 三角网表面差与体积|高度相邻，输入已有地形，无测段标准差及自由点解算|
|[curvefit 0.2.1](https://mooncakes.io/docs/yyyt0807/curvefit) 92|src/solver.mbt、solver_regression_test，参数拟合|通用数值近邻，无基准、闭合和观测冗余分析|
|[4d-schedule 0.1.0](https://mooncakes.io/docs/cj3335556/moonbit-4d-schedule) 46|src/leveling 下 Burgess 资源平衡算法和测试|同词，无实质重合|
|[moon-mrp 0.3.0](https://mooncakes.io/docs/sun-zhao12/moon-mrp) 67|planning.mbt 和 lotting_test，order_quantity、净需求与批量策略|直接替代物料候选|
|[moonpetri 0.1.4](https://mooncakes.io/docs/okMambaOut/moonpetri) 85|evidence.mbt 与 moonpetri_test，有限可达性、死锁见证|直接替代并发候选|

对上述包的 README、接口、实现与测试反查 height difference、network adjustment、leveling network、levelling network、adjust_level，命中地形体积的参考高度范围错误。独立包以测段和精确控制点为模型，可在生成地形前单独运行，无需引入 LandXML、投影或曲线参数化。对照范围内未发现维护中的直接替代。

## 发布前复核 · 2026-12-14

按相同上限复查 moonlevel、leveling network、levelling network、水准网、高差平差、height adjustment、network adjustment，反查 reduce_run、parse_survey、balance_route、critical_lines 和 check_pair。后者达到 100 条上限，泛词匹配未穷尽。parse_survey 返回 5 项，其中地形近邻为上表已核查的 moontin。GitHub 对 leveling network、network adjustment、moonlevel 或水准网限定 MoonBit 仓库检索，唯一结果 [moonnet-lab](https://github.com/Ljh684/moonnet-lab) 处理 TCP 拥塞。复核范围内未见同一输入、平差过程与诊断输出的成熟替代。
