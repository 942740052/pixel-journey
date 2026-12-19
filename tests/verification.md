# 芽铃村验证记录 · 2026-12-19

## 编辑器试玩

- [出生与村庄](../build/village.png)。向前靠近露角兽，依次对战、叶刃两次、收服、换伙伴。体力从 22 到 13 再到 4，收服率依次为 15%、43%、100%，成功后图鉴为 2/5，领队为露角兽。[战斗画面](../build/battle.png) · [低体力阶段](../build/full.png)
- 东侧定位至 (146,111,126) 看见 [晶耳蝠](../build/cave.png)。从北侧台阶走到水下区域出现 [铃鳍鱼](../build/sea.png)。
- 以上路径在开发过程中跑通。增加助战后最后一次自动点击超时，未完成最终版全流程复测。启动阶段出现过空引用日志，来源待排查。竖屏真机和双设备联机未验。

## 自动回归

从项目目录构建后以 Fengari 执行 tests/core.lua，通过。模拟玩家、场景节点和时间。覆盖首只稳收、换队、助战时初始概率 30%、稀有解锁、离开战斗、刷新、图鉴集齐、满队替换、升级、训练师胜利及冷却。部分收服将随机数固定为 1，仅验证结算分支。引擎碰撞、真实联网和触控不在模拟范围内。

## T1 · 运行时适配层与单机降级（模拟）

- 环境：仓库根目录，Node.js 22 + fengari-node-cli 0.1.0，命令 npm test。Lua 侧无编辑器，平台服务由用例模拟。
- 改动：新增 src/00_platform.lua，Players、Camera、Time 与节点查找统一走适配层；01/02/03/04_controls 与 Panel.lua 补判空；tools/check.cjs、tools/build.ps1 的拼接表加入 00_platform。
- 预期：无 DouyinPlayerService、UnityEngine 时首帧与面板读取不抛 nil；只有本机玩家、没有 GetPlayers 时助战返回 false；缺 Wild4 时不崩且报出节点名。
- 实际：三组新用例通过，日志依次报出 UnityEngine.Time.deltaTime、DouyinPlayerService.GetLocalPlayer、DouyinCameraService.SetDistance、DouyinPlayerService.GetPlayers、Buddy4、Wild4、Buddy5。
- 回归价值：用改动前的 build/Journey.lua 跑同一组用例，分别报 `attempt to index a nil value (global 'UnityEngine')`、`attempt to call a nil value (field 'GetPlayers')`、`attempt to index a nil value (field 't')`，三条路径均被覆盖。
- 未测：Panel.lua 的缺节点与缺组件分支需在编辑器删减层级后实测；编辑器单机进村开战、竖屏与真机联机未涉及。

## 下轮验收

- T1 在编辑器单机预览中进村、开战，确认无 nil 报错；临时移除 Wild4 与 Buddy4，确认日志按名字报出且其余玩法可用。
- M01 两台设备分别以水平距离 6 米和 8 米开战，同高度下对比 30% 与 15%。高度差达到 3 米时取消加成。开战后移开应保留本战加成。双方图鉴应独立。
- U01 横竖屏进村并完成首捕、切换、打开图鉴、退出，同时记录异常堆栈。
- E01 空白项目导入预制体并验证资源、脚本、出生坐标。原生 validate 返回空问题列表，修订值为 54868842d679a6e3659f01fa63e9f9c9ad1e10f759dca1d478625f5578d909ef。导出文件 SHA256 为 abe5cf06f738c81bf12c520694c40bc7c02fde5eef92233a21d875fcbc78a54a。

## E01 · 公开源码交接

Node.js 下执行 npm test，自动构建两份 Lua 并模拟核心玩法，索引检查 13 个编号及关联文件。公开版排除带有账号标识的原生快照、资源归档地址和预制体，模型生成脚本在 models。独立导入造世界仍需验证。
