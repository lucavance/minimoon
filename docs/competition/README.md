# 用 MoonBit 写一个微信草稿工作台

Minimoon 面向微信 Skyline 小程序作者。早期参赛材料使用了 Lampo 名称。打开工作台，在草稿编辑器连续输入中文、保存后返回列表、重新打开草稿。再试一次保存失败后重试，以及编辑期间收到旧网络响应。业务代码、页面输入和宿主命令都可以从同一个 MoonBit 仓库追踪。

| 评审动作 | 可检查的材料 |
| --- | --- |
| 找到实际用户和问题 | [草稿工作台源码](../../examples/miniapp_draft_workbench/src)和[启动说明](../guides/miniapp_quickstart.md) |
| 检查 MoonBit 实现 | [页面组合与事务](../architecture.md)及[公开接口](../../src/pkg.generated.mbti) |
| 重放故障、比较桥接开销 | 从同一冻结版本开始，在相同工具链下跑以下基准，并根据样本比较 |
| 在微信中体验 | [CI 的 Test 工作流](https://github.com/lucavance/minimoon/actions/workflows/test.yml)提供按提交标识的导入包，按[开发者工具操作说明](../operations/miniapp_devtools_validation.md)打开 |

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
