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

## T2 · 竖屏重排与面板回归（模拟）

- 环境：仓库根目录，Node.js 22；逻辑用 fengari-node-cli 0.1.0 跑 npm test，排版用本机 Chrome 157 无头模式跑 npm run ui（`/opt/google/chrome/chrome`，需用真实二进制，桌面包装脚本不接受启动参数）。
- 改动：ui/1170x2532.html 改为两行信息条加 2×2 按钮，尺寸与字号统一按 `calc(N * 100vw/1170)` 缩放，按钮文案取 ReadPanel 的闲置四键；ui/1920x1080.html 仅去掉 body 默认 8 像素外边距，排布未动；04_controls.lua 新增 Press，按 0.18 秒节拍丢弃同拍重复点击；Panel.lua 改调 host.Press，并在重复 Start 时先移除旧监听。
- 预期：竖屏 6 行文本（head、note、cap1 至 cap4）全部在自己的框内；横屏排布与改动前一致；一次点击只结算一回合，同拍连点不双结算。
- 实际：npm run ui 输出 `build/ui-portrait.png PASS 6/6 lines all inside viewport 1170x2532 head 32px`、`build/ui-landscape.png PASS 6/6 lines all inside viewport 1920x1080 head 32px`；把窗口加宽到 2340 后 head 字号为 64px，确认字号随屏宽缩放。npm test 三行 PASS：原有用例、T1 三组、T2 连点与重复绑定。
- 变异验证：把 pressGap 改为 -1 后用例在 `露角兽 体力22 missing from … 体力13` 失败，说明双结算会被发现；删掉 Panel 的 RemoveListener 后用例在「重复绑定后 act1 应只有一个监听」失败。
- 未测：编辑器内的真实 UI 节点、竖屏真机点击与触摸抖动阈值（0.18 秒为估计值）、真机双指连点、引擎侧按钮重复回调均未实测；npm run ui 依赖本机 Chrome，未接入 CI，GitHub Actions 只跑 npm test。
- 截图：[竖屏 1170×2532](../build/ui-portrait.png) · [横屏 1920×1080](../build/ui-landscape.png)

## T3 · 跨局存档（模拟）

- 环境：仓库根目录，Node.js 22 + fengari-node-cli 0.1.0，命令 npm test。平台键值由 `JourneyStorage={get,set}` 注入的表模拟；另有用例删掉注入，验证内存回落。
- 改动：01_catalog.lua 把 clock、队伍、图鉴、领队、目标、徽章等收敛进单一 state 表，02/03/04 全部改读 state；新增 05_save.lua，版本号 2，键为 `sprout.journey.p<actorID>`，自带编解码与逐字段校验；finish() 结算后写档，换领队时也写档，Start() 读档。
- 预期：重启后图鉴 3/5、领队、经验一致；旧版本、截断、非表、队伍引用缺失物种的存档都不崩并回落新档；两名玩家各存一份互不覆盖；无平台存储时同一进程内仍能恢复。
- 实际：四组新用例通过。无效存档依次打印「版本或格式不符」「队伍成员无效」，随后按新档启动。
- 变异验证：删掉 finish 里的 save.write 后重启只剩 1/5；存档键去掉玩家号后第二名玩家读到第一名玩家的 3/5；去掉版本判断后旧档被当作有效档载入（等级 9）。
- 未测：造世界的真实键值存储接口未确认，编辑器重启、退出到大厅再进、跨设备恢复均未验；存档不含野宠刷新计时与当前对战，重进后野宠按新计时出现。

## 下轮验收

- T3 在编辑器确认可用的键值存储接口并接入 05_save.lua，退出重进验证图鉴、领队、经验、徽章；再换账号确认分键。
- T2 在编辑器竖屏预览进村开战，连点攻击键确认每回合只掉一次体力；确认 2×2 按钮与两行信息条无遮挡。真机复测触摸连点与字号可读性。
- T1 在编辑器单机预览中进村、开战，确认无 nil 报错；临时移除 Wild4 与 Buddy4，确认日志按名字报出且其余玩法可用。
- M01 两台设备分别以水平距离 6 米和 8 米开战，同高度下对比 30% 与 15%。高度差达到 3 米时取消加成。开战后移开应保留本战加成。双方图鉴应独立。
- U01 横竖屏进村并完成首捕、切换、打开图鉴、退出，同时记录异常堆栈。
- E01 空白项目导入预制体并验证资源、脚本、出生坐标。原生 validate 返回空问题列表，修订值为 54868842d679a6e3659f01fa63e9f9c9ad1e10f759dca1d478625f5578d909ef。导出文件 SHA256 为 abe5cf06f738c81bf12c520694c40bc7c02fde5eef92233a21d875fcbc78a54a。

## E01 · 公开源码交接

Node.js 下执行 npm test，自动构建两份 Lua 并模拟核心玩法，索引检查 13 个编号及关联文件。公开版排除带有账号标识的原生快照、资源归档地址和预制体，模型生成脚本在 models。独立导入造世界仍需验证。
