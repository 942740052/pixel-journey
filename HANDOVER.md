# 《像素旅伴 · 芽铃村》接手报告

分析日期 2026-12-19　分析对象 `942740052/pixel-journey@2ccf319`（main）　方式：只读通读，未改动仓库代码

## 0. 结论先行

1. **这是一个"造世界（抖音小游戏编辑器）原生玩法原型"**，不是一个可独立部署的仓库：核心玩法 255 行 Lua，靠平台全局对象（`DouyinPlayerService`、`DouyinCameraService`、`UnityEngine`）驱动，公开仓库里**没有完整运行入口**，只能跑逻辑回归和静态网页。
2. **原型完成度不错，工程化完成度偏低**：探索、遇敌、回合战斗、收服、图鉴、三人队、训练师徽章 5 个玩法闭环在模拟层已经跑通（`npm test` 实测 PASS）；但存档、竖屏适配、双机联机、编辑器导入四项未完成，且**测试替身永远是"完美场景"，看不见节点缺失、平台服务缺失这类真实故障**（已实测复现两处崩溃）。
3. **最值得先做的不是新玩法，而是"让它能被稳定跑起来并验证"**：先做运行时解耦 + 单机降级（当前删掉平台服务第一帧就崩），再做竖屏 UI（P0 且用户可见），最后补跨局存档（P1，留存闭环）。详见第 6 节。
4. 最大风险：仓库只有 **1 次提交**，所有"编辑器实测"结论只能靠 `tests/verification.md` 的陈述与截图佐证，外部无法复核；`build/sprout.wprefab` 与 `editor/` 快照被 `.gitignore` 排除，README 的"回到造世界"章节在公开仓库内不可执行。

---

## 1. 项目定位

| 维度 | 内容 |
| --- | --- |
| 一句话 | 立体像素风的"探索 + 捉宠 + 组队 + 训练师挑战"小游戏原型，单地图（芽铃村） |
| 使用场景 | 抖音"造世界"编辑器内的原生玩法预制体（wprefab），手机横/竖屏游玩；评委/团队通过 `index.html` 查开发进度，不通过它玩游戏 |
| 核心循环 | 走路探索 4 个栖息地 → 遭遇野宠 → 观察或对战 → 削血后收服 → 换领队/升级 → 集满 5 种图鉴 → 村西挑战训练师阿岚拿徽章 |
| 社交点 | 开战瞬间检测附近玩家（同高度 ±3m、水平 ≤7m），有同伴则收服率 +15%、受伤 -2；**不做同步战斗和玩家对战** |
| 明确不做 | 水下自由潜泳、跨局存档、双人同步、参赛 HTML 作品、商业化发布 |

差异化不是"更多内容"，而是**像素立体模型 + 轻量单局体验 + 附近玩家弱协作**，代码规模小、易演示。

## 2. 技术栈与运行方式

| 项 | 结论 |
| --- | --- |
| 游戏逻辑 | Lua 5.3（抖音造世界脚本环境），`src/*.lua` 拼接为单文件 `build/Journey.lua` |
| UI 脚本 | Lua + 平台 `official.core.runtime_scope`（`src/Panel.lua`） |
| 场景/模型生成 | JavaScript（`map.js`、`creature.js`、`fliers.js`、`assemble.js`、`models/*.js`），运行在编辑器/Three.js 环境 |
| 构建与校验 | Node.js 22 + `fengari-node-cli`（Lua 解释器移植版），脚本 `tools/check.cjs`、`tools/index.cjs`、`tools/finish.cjs` |
| 编辑器同步 | PowerShell `tools/build.ps1`（仅 Windows） |
| CI | GitHub Actions `check.yml`：`npm ci --ignore-scripts` → `npm test` → `git diff --exit-code` 校验生成物 |
| 前端页面 | 无框架，单文件 HTML + `progress.js` 数据源（离线可用） |

启动命令（**已在本机实测**）：

```bash
npm ci --ignore-scripts   # added 5 packages
npm test                  # PASS ... / 12 entries verified，且 git status 干净（生成物与源码一致）
npm run build             # 只重新拼接 build/*.lua，不做校验
npm run finish -- 编号 状态 "结果" "下一步" 证据路径   # 回写进度三件套
```

本机无 `lua` 可执行文件，因此 README 里"已有 Lua 5.3+ 时直接 `lua tests/core.lua`"这条路径**未验证**，实际走的是 fengari。

## 3. 目录结构与核心模块

```
src/            玩法源码（唯一可信来源）
  01_catalog.lua   物种/栖息地/规则常量/队伍/图鉴/助战判定  61 行
  02_encounter.lua 开战、单回合结算、收服概率、经验与徽章   73 行
  03_roam.lua      行走刷新、跟随、目标选择、掉出重生        42 行
  04_controls.lua  面板文案、按钮分发、生命周期与镜头        80 行
  Panel.lua        UI 绑定：每 0.1s 拉取 6 行文本 + 4 按钮    31 行
build/          生成物（Journey.lua / JourneyPanel.lua）+ 8 组场景截图
models/         6 份模型生成脚本（bud/mist/star/ranger/echo/reef）
tests/          core.lua 单文件回归（57 行）+ verification.md 验证记录
tools/          check.cjs 构建+回归 / index.cjs 生成 PROGRESS.md / finish.cjs 回写 / build.ps1 同步编辑器
ui/             横屏 1920x1080、竖屏 1170x2532 的 UI 导出快照（纯静态 HTML，无交互）
progress.js     12 个模块的进度数据源；index.html 与 PROGRESS.md 都由它派生
```

**数据流**：`Update()` → `tick(dt)`（刷新 `hero`、重生判定、领队跟随）→ `roam()`（按 `clock` 与图鉴数量决定野宠显隐、算最近目标）→ 玩家点按钮 → `Choose(i)` → 战斗走 `turn(action)`/菜单换队/普通态开战 → `ReadPanel()` 输出 6 行文本 → `Panel.lua` 写回 UI Text。

模块边界清晰（目录/物种/战斗/漫游/面板分开），但**共享状态全部是模块级 local 变量**（`book`、`party`、`lead`、`battle`、`medal`…），没有状态容器，这直接导致第 5 节的存档缺口。

## 4. 当前完成度（依据 PROGRESS.md + 证据 + 提交记录）

| 编号 | 名称 | 仓库声明状态 | 我的核对结论 |
| --- | --- | --- | --- |
| W01 | 芽铃村与镜头 | 编辑器实测 | 可信；`map.js` 生成体量完整（地形/水面/台阶/围墙/720 格草地） |
| W02 | 栖息地与刷新 | 编辑器实测 | 可信；4 个 zone 与 3 张截图对应 |
| P01 | 物种与稀有解锁 | 模拟通过 | 5 物种齐备，`zones[5].need=3` 解锁逻辑有测试 |
| B01 | 回合对战与收服 | 编辑器实测 | 攻击/格挡蓄力/收服/治疗/撤退齐备；**失败分支无测试** |
| P02 | 图鉴换队跟随 | 编辑器实测 | 满队替换有测试覆盖（`tests/core.lua` 第 50-51 行） |
| B02 | 成长与阿岚 | 模拟通过 | 3 经验升 1 级、10 级封顶、徽章与 12 秒冷却均有代码 |
| M01 | 附近玩家助战 | 模拟通过 | 逻辑存在（±3m 高差、7m 半径、+15%、-2 伤），**双机实测从未发生** |
| U01 | 横竖屏面板 | 待复测 | 横屏可用；竖屏文件只是把同一套 1920 布局搬到 1170×2532 顶部，**实际未做竖屏布局** |
| D01 | 跨局存档 | 待开发 | 确认完全没有：全部状态在内存，重进即丢 |
| A01 | 立体像素模型 | 已构建 | 6 份模型脚本 + 截图存在；无转向/待机动作 |
| E01 | 预制体与交接 | 已构建 | 交接工具链完整；但 `.wprefab` 与 `editor/` 不在仓库，外部不可复现 |
| R01 | 活动适配 | 待开发 | 确认没有参赛 HTML |

**能从提交记录确认的**：只有 1 次提交（2026-12-19，47 个文件），提交信息为"建立像素旅伴原型、模块接手提示词与进度自动回写流程"——即原型与工具链一次性导入，**没有增量历史**，无法据此判断演进过程，只能以 PROGRESS 与截图为准。

**确认已完成的功能**：村庄地图与镜头、4 栖息地刷新、5 物种、回合战斗五动作、收服概率、三人队与换领队、跟随、图鉴、经验升级、训练师与徽章冷却、附近玩家加成、进度回写工具链、CI、模型生成脚本。

**确认未完成**：跨局存档（D01）、竖屏真机与完整回归（U01）、双机联机（M01）、空白项目导入验证（E01）、模型动作（A01）、参赛包（R01）。

## 5. 代码里明显的缺口

> 说明：全仓库 **没有任何 TODO/FIXME 注释**（已全量检索），缺口只能从代码结构与实测行为推出。以下 4 条为实测复现。

### 5.1 阻塞级：离开平台运行时直接崩

| 位置 | 问题 | 实测 |
| --- | --- | --- |
| `src/03_roam.lua:29-31`、`src/01_catalog.lua:52-53` | `DouyinPlayerService` 未判空，`tick()` 每帧调用 | 去掉该全局后运行：`Journey.lua:165: attempt to index a nil value (global 'DouyinPlayerService')` |
| `src/04_controls.lua:76-77` | `DouyinCameraService` 未判空 | 同上（同类风险） |
| `src/03_roam.lua:6-20` + `src/04_controls.lua:63-66` | `Buddy1-5` / `Wild2-5` 节点名硬编码，与 `assemble.js` 各写一份，缺节点无提示 | 让 `Wild4` 返回 nil：`Journey.lua:145: attempt to index a nil value (field 't')` |
| `src/Panel.lua:5-17` | `GetGameObjectByPath(...):GetComponent(...)` 全链无判空 | 与 `verification.md` 记录的"启动阶段出现过空引用日志，来源待排查"高度吻合，**待定位** |

结论：**"单机降级"完全不存在**，这也是 `tests/core.lua` 必须手写 3 个服务替身（第 10-12 行）的原因。

### 5.2 健壮性缺口

- 缺少节点/服务时的失败方式不可诊断：`Start()` 里 `Find` 返回 nil 后，`ipairs(buddies)` 会**静默截断**（换到第 4/5 只领队时才在 `tick` 崩），排查成本高。
- `finish.cjs:11-35` 用 `.progress.lock` 独占写入，进程异常退出会残留锁，后续所有 `npm run finish` 全部阻塞且无提示。
- 战斗失败路径（`惜败`）没有任何日志或冷却，玩家可无限重试，缺乏可观测性。

### 5.3 工程化与配置缺口

| 项 | 现状 |
| --- | --- |
| `finish.cjs:15` | 只支持**更新既有编号**，未知编号直接报错；`AGENT_PROMPT.md`/`AGENTS.md` 要求的"新增事项追加"**没有工具支持**，只能手改 `progress.js` |
| `tools/index.cjs:7` | 强制每个编号 ≥2 个链接、≥1 条"下一步"，新模块起步成本被工具放大 |
| `tools/build.ps1` | 仅 PowerShell；CI（ubuntu）不执行它，**编辑器同步路径零自动化验证**；Linux/macOS 成员无法同步 |
| `package.json` | 未声明 `three`，但 `map.js:1` 有 `import * as T from 'three'`；仓库也没有任何 HTML 加载 `map.js`，地图预览**无法在本地独立运行** |
| `.gitignore` | 排除 `editor/`、`*.wprefab`、根目录 `*.json`，导致 README:24/43 的导入步骤在公开仓库内不可执行 |
| 文档一致性 | `README.md` 说"复制 Agent 接手提示词"，`PROGRESS.md` 与 `progress.js` 均为生成物，人工手改会被下次 `npm test` 覆盖（CI 已守护） |
| 缺失 | 无 LICENSE、无 lint/format 配置、无 `.editorconfig`、无 Issue 模板、无版本号文件（校验值只存在于 `verification.md` 正文） |

### 5.4 内容扩展与测试盲区

- **数据全硬编码**：物种表、zone 坐标、经验阈值 3、等级上限 10、收服 25% 稳收线、重击 ×2、蓄力 +3 伤、治疗 12、助战 ±3m/7m/+15%/-2 全在 Lua 里，"加一只宠"要同时改 `01_catalog`、`assemble.js`、`models/*.js`、`tests/core.lua`、面板文案，共 5 处。
- `02_encounter.lua:5` 用 `id==5 and 2 or 1` 表达等级，训练师等级又另写 `trainer.level=4`，数值不可配。
- **测试与中文文案强耦合**：`tests/core.lua:21` 的 `expect()` 断言字符串片段（"助战""100%""重击""徽章""等级2"），改一句文案就挂测试。
- **测试替身不可信**：`tests/core.lua:14-18` 的 `Find` 永远返回可用节点、`GetPlayers` 永远返回数组，节点缺失/服务缺失类故障**永远测不出**（5.1 的两处崩溃正是这么漏掉的）。
- **未覆盖分支**：失败（体力归零）、收服失败（"挣脱了"）、蓄力上限 2 层、10 级封顶、8m 无加成边界、高差 3m 取消加成、冷却到期边界、`Panel.lua` 与 `ui/*.html` 全无测试。
- 资源侧：`assemble.js:13` 生成的 `Opponent` 节点与 `Ranger` 节点在 Lua 里从不移动/激活，属死资源；`models/*.js` 6 份文件**只差一个 `const k`**（已 diff 确认），`creature.js` 是同一份代码的模板，无生成脚本，后续改模型必然漂移。

## 6. 接下来最值得做的 3 个开发任务

排序原则：先解除"验证不了"的根因，再补用户可见的 P0，最后做 P1 留存。数值编号为建议新增（按 `AGENTS.md` 追加，不改旧编号）。

### T1（最高）· 运行时适配层与单机降级 — 建议编号 `F01`

- **目标**：让 `src` 逻辑在缺少平台服务时也能运行并可被 CI 覆盖；把"启动期空引用"从猜测变成可定位的断言。这是 U01/M01/D01 三项验证的前置条件。
- **做法**：新增 `src/00_platform.lua`，把 `DouyinPlayerService`（取自己/取玩家列表/重生）、`DouyinCameraService`（距离/俯仰）、`Time.deltaTime` 收敛为带默认实现的适配函数；`hasSupport()` 在无服务时返回 `false`；`Start()` 对 `Buddy*/Wild*` 缺失时**报出节点名**而非静默截断；`Panel.lua` 的 `get()` 与 `host` 判空并只告警一次。
- **涉及文件**：`src/01_catalog.lua:51-61`、`src/03_roam.lua:28-41`、`src/04_controls.lua:60-79`、`src/Panel.lua:5-18`、`tools/check.cjs:6`（拼接顺序）、`tests/core.lua`、`tests/verification.md`、`progress.js`（`npm run finish` 回写）。
- **验收标准**：
  1. `npm test` 新增"无 `DouyinPlayerService`""无 `DouyinCameraService`""缺失 `Wild4` 节点"三个用例全部通过，PASS 行包含单机关键字；
  2. 删除服务替身后 fengari 直跑 `build/Journey.lua` **不再抛 `attempt to index a nil value`**，而是走单机分支（可进村、可开战、无助战加成）；
  3. 编辑器单机预览进村 → 靠近露角兽 → 开战 → 收服，全程无空引用红字；
  4. `npm run finish -- F01 …` 后 `progress.js`/`PROGRESS.md`/`HISTORY.md`/`index.html` 四处一致，CI `git diff --exit-code` 通过。

### T2 · 竖屏 UI 重排与面板回归（对应 U01，P0）

- **目标**：让 1170×2532 竖屏真正可用（当前只是把横屏布局平移），并回归"点击不重复结算"。
- **做法**：竖屏按安全区重排——信息条上移并允许两行、4 个按钮改为 2×2 网格或底部操作区、字号随屏宽放大；`ReadPanel()` 的超长标题（如"对战 阿岚的芽铃狐 体力…"）截断策略统一；`Panel.lua` 的 `cache` 比较保留，确保一次点击只推进一回合。
- **涉及文件**：`ui/1170x2532.html`、`ui/1920x1080.html`（结构保持对称）、`src/04_controls.lua:14-31`（文案长度）、`src/Panel.lua`、`tests/verification.md`、`build/` 新增竖屏截图。
- **验收标准**：
  1. 竖屏截图显示 6 行文本**无溢出、无覆盖**，4 个按钮均在安全区内；
  2. 战斗中连点同一按钮 N 次只推进 N 回合，不出现一帧双结算；
  3. 横屏 1920×1080 回归无退化（截图对比）；
  4. `verification.md` 分别记录"模拟""编辑器""真机"三档，未测项保留待复测，不得把模拟写成实测。

### T3 · 跨局存档（对应 D01，P1）

- **目标**：退出重进恢复图鉴、队伍顺序、领队、经验、徽章、训练师冷却，且不同玩家互不覆盖。
- **做法**：把 `book`/`party`/`lead`/`medal`/`trainer.next` 收敛成一张可序列化 `state` 表；新增 `src/05_save.lua`（`load`/`save` + `schema` 版本号 + 损坏回落默认 + 内存 fallback，复用 T1 的适配层）；`finish()` 结算后写盘，`Start()` 载入。
- **涉及文件**：`src/01_catalog.lua:17-21`、`src/02_encounter.lua:9-37`、`src/04_controls.lua:61-69`、新增 `src/05_save.lua`、`tools/check.cjs:6`、`tests/core.lua`、`README.md`（交付边界同步）、`tests/verification.md`。
- **验收标准**：
  1. 模拟用例：收服 2 只 + 升到 2 级 + 拿徽章 → 模拟"重启"（重新 `Start` 并 `load`）后图鉴 3/5、领队、经验、徽章全部一致；
  2. 旧版本存档（缺字段/多余字段）不崩，缺失字段取默认值；损坏 JSON 回落全默认并给出一次提示；
  3. 两个不同玩家标识的存档互不覆盖（对应 M01 的"双方图鉴隔离"）；
  4. `npm test` 全绿且 `git diff` 只有预期文件变化。

### 后续 backlog（本轮不做，但需登记）

| 事项 | 阻塞原因 |
| --- | --- |
| M01 双机实测（P0） | 需两台设备同房间；建议先做 T1 的单机分支再约设备 |
| E01 空白项目导入验证（P0） | 需本地交接包内的 `.wprefab` 与 `editor/` 快照，公开仓库没有 |
| 内容扩展（第 6 只宠 / 第 2 名训练师） | 建议先把物种/zone/数值外置成数据表，否则 5 处联动改 |
| A01 转向与待机动作 | 需编辑器动画资源；同时补 `models/*.js` 的生成脚本，消除 6 份复制 |
| 工具链修复 | `finish` 支持新增编号、`build.ps1` 出 Node 跨平台版、声明 `three`、修 `.progress.lock` 残留 |
| R01 参赛包 | 需先确认活动格式与截止要求 |

## 7. 验证方式与未验证范围（本报告自身证据）

| 项 | 环境 | 结果 |
| --- | --- | --- |
| 依赖安装 | Node v22.23.4 / npm 10.9.9 | `npm ci --ignore-scripts` 成功（5 个包） |
| 回归 | fengari-node-cli 0.1.0 | `npm test` → `PASS roster, rare unlock, retreat, assist, capture, switch, habitats, trainer victory, respawn, full book, level, cooldown` + `12 entries verified` |
| 生成物一致性 | git | `npm test` 后 `git status` 干净，`build/Journey.lua` 与 `src` 四文件按换行拼接**逐字节相同** |
| 平台依赖实测 | fengari | 去掉 `DouyinPlayerService` → 165 行 nil 报错；`Wild4` 返回 nil → 145 行 nil 报错 |
| 模型去重 | diff | `model-bud/mist/star/ranger` 与 `creature.js` 仅差 `k` 与空行；`echo/reef` 互差 `k` |
| 未验证 | — | 真实造世界编辑器、真机横竖屏、双设备联机、`build.ps1`（无 PowerShell）、`lua` 直跑（本机无 lua）、`three` 地图预览（未安装且无入口） |

## 8. 一句话给下一位接手者

先跑 `npm ci --ignore-scripts && npm test` 建立基线（应得 PASS + 12 entries），然后从 **T1 运行时适配层**动手——它同时解锁竖屏回归、双机验证和存档三件事，也是把这份"只在作者机器上能玩"的原型变成"别人能接手"的项目的最短路径。
