# 用 MoonBit 写一个微信草稿工作台

Minimoon 面向微信 Skyline 小程序作者。早期参赛材料使用了 Lampo 名称。打开工作台，在草稿编辑器连续输入中文、保存后返回列表、重新打开草稿。再试一次保存失败后重试，以及编辑期间收到旧网络响应。业务代码、页面输入和宿主命令都可以从同一个 MoonBit 仓库追踪。

| 评审动作 | 可检查的材料 |
| --- | --- |
| 找到实际用户和问题 | [草稿工作台源码](../../examples/miniapp_draft_workbench/src)和[启动说明](../guides/miniapp_quickstart.md) |
| 检查 MoonBit 实现 | [页面组合与事务](../architecture.md)及[公开接口](../../src/pkg.generated.mbti) |
| 重放故障、比较桥接开销 | 从同一冻结版本开始，在相同工具链下跑以下基准，并根据样本比较 |
| 在微信中体验 | [GitHub Actions 的 Test 工作流](https://github.com/lucavance/minimoon/actions/workflows/test.yml)成功运行后，下载 `minimoon-devtools-<commit>` 并解压其中的工作台 ZIP，按[开发者工具操作说明](../operations/miniapp_devtools_validation.md)打开 |

## 可复现的起点

冻结提交为 `7b3d98ee03f0ef056c1fa3fbee4c171c8cc75880`，对应 core 0.3.3、UI 0.2.0。用 `git ls-tree` 可以独立核对三套输入。

| 源码目录 | Git tree |
| --- | --- |
| templates/starter | d747b4102661a9ec01dd73a3c44a0cd628d8666a |
| examples/miniapp_draft_workbench | d9acb1a59e01cf4c754bb45695c959dde8462ce9 |
| ui/examples/showcase | 47b294ad01c75ea8a32a19d77c41ba6a834c25d6 |

```sh
moon bench src/authoring_performance_wbtest.mbt --target js --release --no-parallelize
```

输出的 `MINIMOON_PERF` 行给出 100、500、2000 个节点的更新时间和 100、3000、10000 条消息的排队、排空、投影时间，单位为微秒。CI 模拟宿主可以检查写入字段与数据量。微信端帧耗时、中文输入法与光标的实际表现需在对应指纹的开发者工具和设备上观察。

## 试用候选版

在已按快速入门准备好依赖的源码目录运行以下命令。第一条检查开发环境，第二条构建工作台，第三条把连续输入中文时的每次宿主写入输出为 JSON。

```sh
app=examples/miniapp_draft_workbench
vp run minimoon doctor "$app" --json
vp run minimoon build "$app"
vp run minimoon replay "$app" "$app/scenarios/typing.json" --json
```

运行 `vp run minimoon check --suite replay` 可重放全部五种交互。每份报告包含步骤索引、具体字段、每次 `setData` 的 UTF-8 字节数，以及断言期望值和实际值。成功运行的 Test 工作流将报告保存在 `minimoon-replay-<commit>`。本地的 `_build/competition/comparison.json` 也记录起止提交、工具版本和两套产物指纹。从冻结的两个历史提交提取原始 CommonJS 后，输入场景在 `f0b92f9` 的第 4 步观察到整个 `props` 被重写，在修复提交 `9038cd1` 和本候选版观察到只写 `props.value`。[场景文件](../../examples/miniapp_draft_workbench/scenarios)

| 同一组业务断言 | 工作台写入次数 / 字节 | 手写原生参考页写入次数 / 字节 |
| --- | ---: | ---: |
| 连续输入、删除、中文备注 | 8 / 7,168 | 6 / 107 |
| 保留已编辑输入框并调整列表顺序 | 4 / 71,620 | 2 / 68 |
| 本地保存失败、重试成功 | 7 / 7,509 | 3 / 95 |
| 继续编辑后收到旧网络响应 | 7 / 7,202 | 4 / 114 |
| 页面卸载后收到迟到响应 | 5 / 20,842 | 2 / 35 |

这些总数包含页面加载。工作台驱动完整界面，手写参考页只维护通过相同断言所需的业务字段。两者在同一模拟宿主走 `setData`，表中开销量度的是这两份实现。列表重排的写入量仍是后续优化重点。[原生参考实现](../../src/internal_host_validation/native_reference.mbt)

## 运行时性能

在同一台 Intel Core i5-14600KF 上固定一个 CPU 核心，五轮交替运行冻结版 `7b3d98e` 和候选运行时 `2251739`。使用同一编译器、JS release 后端和基准代码。表中给出五轮的中位数及最小至最大值，单位为毫秒。

| 操作 | 0.3.3 基线 | 候选运行时 |
| --- | ---: | ---: |
| 单页排空 3,000 条消息 | 16.39（15.95–16.77） | 1.75（1.70–2.10） |
| 单页排空 10,000 条消息 | 104.99（104.48–111.22） | 8.22（5.86–9.05） |
| 四页排空 10,000 条消息 | 103.88（100.45–104.40） | 14.59（11.57–17.25） |
| 保留静态分支，500 个节点 | 0.328（0.319–0.364） | 0.304（0.294–0.337） |
| 保留静态分支，2,000 个节点 | 1.388（1.355–1.507） | 1.445（1.418–1.644） |
| 整页重建，2,000 个节点 | 6.157（5.932–9.265） | 6.105（5.881–7.651） |

消息队列每次从队首取一条命令。回归测试同时检查 FIFO 顺序、分批排空和页面卸载。稳定分支可复用上次已提交的投影，但整页仍有渲染和宿主写入开销。2,000 节点稳定分支在这次实测中略慢，整页重建的两组耗时区间重叠。可通过 `vp run minimoon check --suite comparison` 重跑全部规模并取得逐轮输出。[五轮原始数据](runtime-samples.json)

## 安装后能做什么

独立应用使用同一个 `RouteSpec` 写页面入口和跳转，编译器检查参数类型。CI 从候选归档安装 CLI，生成 Starter，加入新页面，并把页面改为按来源显示“已识别的来源”或“访客”。随后构建并重复回放，在仓库外也运行五个工作台场景。已有项目可以用 `minimoon upgrade <app>` 预览依赖变动，确认后加 `--apply`。验收同时覆盖 0.3.2 和 0.3.3 原始 CLI 生成的 Starter。[升级指南](../reference/compatibility_and_upgrades.md)

本候选采用模拟微信宿主，包内包含可直接导入开发者工具的两个示例。中文输入法、光标和真机帧耗时需要在与报告指纹相同的产物上实测。
