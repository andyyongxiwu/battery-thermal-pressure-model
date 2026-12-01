# 电池热—压力模型

[English](README.md)

本仓库提供下列论文相关的 MATLAB 热反应与内压计算组件：

> Yongxi Wu, Anthony Chun Yin Yuen, Chongmao Mo, Yanhui Liu, Xinyan Huang, Jingwen Weng. *Numerical investigation of a strain based early warning method for lithium-ion battery thermal runaway*. Journal of Power Sources **665** (2026), 238979. [论文 DOI](https://doi.org/10.1016/j.jpowsour.2025.238979)

仓库未包含论文中的有限元力学模型、应变/应变率分析及分级预警实现，因此不能直接复现论文全部结果。

**所有模型数值输入均由使用者自行提供。** 物性、经验及拟合参数、初始条件、加热与排气损失设置，以及显式求解器设置均不提供原值或推荐值。模板使用 `NaN` 占位；输入未填完整时，程序会在积分前报错。数学常数、单位换算、状态索引和算法结构予以保留。

## 环境要求

- MATLAB，使用 `ode15s`、表格及函数式单元测试。核心求解入口不依赖 Simulink。
- 可选的 `tools/fit_antoine.m` 需要 Optimization Toolbox。
- 已在 MATLAB R2024b 通过必填输入测试、四版本短程运行及选定方程与原函数的对照。尚未建立其他版本兼容范围，这些检查也不代表论文结果复现；详见[验证记录](docs/VALIDATION.md)。

## 选择历史版本

| 版本名 | 原始目录 | 状态排列 |
| --- | --- | --- |
| `baseline` | 原项目根目录 | 温度、`SEI_d`、`An_Ele`、`An_O2`、`An_B`、`O2_B`、`Cat`、`Ele` |
| `lfp` | `LFP` | 状态名称同 `baseline`，动力学表达式及数值保护不同 |
| `lfp2` | `LFP2` | 温度、`SEI_d`、`An_Ele`、`An_O2`、`Ele` |
| `lfp3` | `LFP3` | 状态名称同 `baseline`，部分反应速率符号及动力学不同 |

这些版本保留各自的历史方程，名称不代表已验证的电池化学体系，也不表示各版本结果等价。`lfp2` 的 Antoine 蒸气压单位约定与其他版本不同。选参和解读结果前，请阅读[模型局限说明](docs/MODEL_LIMITATIONS.md)。

## 逐项交互输入

在 MATLAB 中将当前目录切换到仓库根目录，运行：

```matlab
addpath(pwd);
result = main_ThermalModel('baseline');
plot_results(result);
```

程序逐项询问必需的标量输入，没有默认值。请输入有限数值字面量；不会执行 MATLAB 表达式或读取工作区变量名。需要其他版本时，替换 `'baseline'`。参数定义与单位见 [docs/PARAMETERS.md](docs/PARAMETERS.md)。

只需把仓库根目录加入路径。MATLAB 会自动识别 `+models` 包目录，请勿分别添加包目录或使用 `genpath`。

## 使用自己的参数文件

1. 将 `user_parameters_template.m` 复制为仓库根目录下的 `user_parameters.m`。
2. 将首行函数名改为 `user_parameters`。
3. 用自己的数值替换所选版本分支以及公共 `run` 设置中的全部 `NaN`。仓库不分发示例标定值。
4. 显式传入配置：

```matlab
variant = 'baseline';
[params, run] = user_parameters(variant);
result = main_ThermalModel(variant, params, run);
plot_results(result);
```

`user_parameters.m` 已加入 Git 忽略规则。若使用多个版本，请分别填写对应分支。`run` 包含 `t_end`、`RelTol`、`AbsTol`、`MaxStep`；其余 `ode15s` 行为遵循 MATLAB 自身默认设置。

若需导出主时间序列，先把 `userChosenPath` 设为自己选择的输出路径，再运行：

```matlab
writetable(result.series, userChosenPath);
```

主入口不会自动写文件。`result.series` 包含时间（秒）、温度（开尔文）以及总内压、产气压力和电解液蒸气压（千帕）。`plot_results` 将温度换算为摄氏度显示。结果结构还包含状态数组、反应名称、各反应放热功率及其总和。

`result.end_vent_criterion_met` 仅判断末个样本是否满足压差阈值，**不能当作实际开阀时刻**，也不能据此判断此前是否越过阈值。`result.terminal_electrolyte_after_vent` 单独记录终点电解液调整，不修改已积分的轨迹。当前入口保留原程序未在积分中处理排气事件的行为，详见[排气与能量平衡局限](docs/MODEL_LIMITATIONS.md#venting-and-energy-balance)。

## 可选工具与测试

需要独立工具时再加入 `tools`：

```matlab
addpath(fullfile(pwd, 'tools'));
```

- `chafen_average(time, data, group_size)`：对自行传入的数组分组平均并计算差分变化率。
- `fit_antoine(tP, P_MPa, tT, T_C, fit)`：对齐自行提供的压力、温度记录，按函数说明的自然对数形式拟合 Antoine 系数；初值、边界及开放的拟合控制项均须自行提供。
- `plot_vapor_pressure(coefficients, T_K)`：按自行提供的系数和温度向量绘制蒸气压曲线。

工具不附实验数据、文件路径、标定值或采样网格，输入及单位详见各函数帮助。

可在仓库根目录运行输入校验测试：

```matlab
results = runtests('tests');
assertSuccess(results);
```

这些测试检查必需输入的处理行为，不代表论文结果复现或模型物理验证；测试执行状态须与模型验证结论分别报告。

## 贡献说明

私有参数文件、标定数值和实验数据不得提交到源码、示例、测试数据、Issue 附件或 Pull Request。提交前检查暂存差异；忽略规则无法保护被复制到其他文件中的内容。讨论配置时使用未填写的模板，修改模型时说明涉及的版本、方程及单位约定。MATLAB 路径设置仅添加仓库根目录，按需再添加 `tools`。

## 发布范围、引用与许可

本次发布排除实验工作簿、生成结果、演示文稿、压缩备份、构建缓存、出版商 PDF、未被调用的力学参数赋值、旧 `.slx` 模型及不完整的手工 Simulink 生成器。源码、示例、文档及仓库历史均不包含原始标定参数值。

软件及关联论文引用信息见 [CITATION.cff](CITATION.cff)。仓库代码采用 [MIT 许可证](LICENSE)。论文通过出版商 DOI 访问，仓库代码许可证不适用于论文正文。
