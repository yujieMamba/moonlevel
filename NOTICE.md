# 来源与分发说明

MoonLevel 的算法实现、示例和测试按 [MIT](LICENSE) 发布。复制全部或实质部分时保留版权与许可全文。发布物是源码包，无预编译二进制、厂商库、外部测绘数据或地图资源。

|材料|使用方式和分发边界|
|---|---|
|[GNU Gama 2.29 手册 §2.15](https://www.gnu.org/software/gama/manual/gama.html#Height-differences) 与[手册许可附录](https://www.gnu.org/software/gama/manual/gama.html#GNU-Free-Documentation-License)|只对照高差观测的概念和单位。GNU Gama 程序采用 GNU GPL，手册附 GNU FDL 1.1。未移植程序、摘录手册、复用示例或数据，不随包分发这些材料。|
|[MoonBit Core](https://github.com/moonbitlang/core/blob/main/LICENSE)，Apache-2.0|使用工具链的内建类型、数学操作和 `moonbitlang/core/debug`。包中无 Core 副本。另行分发含 Core 的产物时，应附 Apache-2.0，保留适用的版权、归属和 NOTICE，修改文件注明改动。|
|[Python 标准库](https://docs.python.org/3/license.html)，PSF License Version 2 等|`tools/oracle.py` 只在开发时调用 `fractions`、`pathlib`。输入由项目算式生成，`oracle_wbtest.mbt` 为合成数值和本项目断言，`pkg.generated.mbti` 由 `moon info` 按本项目接口生成。均无第三方语料。没有打包 Python、标准库或编译器。若分发 Python 副本须保留适用许可、版权与改动说明。|
|[Actions checkout](https://github.com/actions/checkout) 与 [setup-node](https://github.com/actions/setup-node)，MIT|仅在 GitHub 托管作业中按提交引用，不包含 Action 源码。若复制其代码，保留对应版权和许可。|

查重对照包仅用于阅读和比较，未复制其代码、测试、文档、数据或资源。上述项目名称归各自权利人所有。
