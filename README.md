# 像素旅伴 · 芽铃村

[离线进度查询](index.html)　[文字索引](PROGRESS.md)　[测试与复现](tests/verification.md)　[模块维护约定](AGENTS.md)

直接打开 index.html，输入编号、玩法或文件名，可以叠加状态与优先级。点编号定位，例如 index.html#M01。P0 优先处理，P2 可推迟。网页用于查询，游戏在造世界运行。

[复制 Agent 接手提示词](AGENT_PROMPT.md)　[模块更新记录](HISTORY.md)

公开仓库提供游戏源码、models 下的六份模型生成脚本、界面、测试和开发进度。原生预制体、editor 快照与归档地址 JSON 仅在本地交接包中提供，含账号关联的资源路径。公开版可以独立运行逻辑测试。下文的编辑器导入步骤需要本地包或重新归档的资源。

![芽铃村预览](build/village-small.png)

## 第一趟旅行

出生时芽尾狐随行。向前走到青芽林，看见露角兽后可观察或对战。用两次叶刃将体力降到 4，再收服并切换领队。东侧晶洞和北侧蓝阶下有不同伙伴。图鉴累计三种含初始伙伴后，西北星光林会出现星翎鸟。村口向西找阿岚挑战。寻踪可以查看建议目标。

第三回合及其倍数对手重击，提前格挡能减伤并蓄力，最多两层。攻击消耗全部蓄力。未收录的野宠剩余体力不超过四分之一时必定收服，击倒后要等待刷新。重复物种和训练师战可用一层蓄力恢复 12 点体力。野外胜利或收服给领队 2 点经验，训练师给 3 点。图鉴、队伍、经验与徽章按玩家写入本机存档，退出后保留；野宠刷新与当前对战仍只在本局。

## 源码与构建

- src/00_platform.lua 收敛 Players、Camera、Time 与节点查找，缺平台服务或缺节点时按名字报出并降级。01_catalog.lua 用统一的 state 表维护物种、栖息地、队伍与助战。02_encounter.lua 负责单回合与结算，03_roam.lua 负责行走、跟随与目标选择，04_controls.lua 负责面板状态和生命周期。05_save.lua 按玩家存取带版本号的存档，损坏数据回落新档，未接平台存储时退回内存。Panel.lua 对接按钮，一次点击只结算一回合。ui 目录包含横竖版，竖屏为两行信息条加 2×2 按钮，尺寸随屏宽缩放。
- map.js 为地图生成代码。creature.js 是 KIND 模板，bud、mist、star、ranger 对应常规模型。echo、reef 使用公共前段与 fliers.js。已生成的模型脚本与 GLB 见 editor/author/assets/models 各目录的 static 和 package。根目录各资源 JSON 保存归档引用，跨账号可能失效。
- assemble.js 是编辑器场景 SDK 函数体，依赖 scene 和 uris，读取对应 JSON 的 data.uri。父节点 n1 依赖当时场景。已有节点时避免重复执行。
- build/sprout.wprefab 为已导出的原生预制体。editor/author 是编辑快照，editor/project 保存场景、项目信息与本版脚本模块。快照用于核对和恢复参考，未包含完整编辑器缓存。

在本目录用 PowerShell 和 Node.js 构建与验证。首次安装开发依赖需联网。

```powershell
npm install
npm test
npm run ui
```

`npm run ui` 用本机 Chrome 渲染 ui 下的横竖版并检查信息条与按钮文字是否溢出，输出 build/ui-portrait.png 与 build/ui-landscape.png。

已有 Lua 5.3+ 时也可直接执行以下命令。

```powershell
./tools/build.ps1
lua tests/core.lua
node tools/index.cjs
```

## 回到造世界

1. 本机已有《像素旅伴》主场景。换机器时优先在空白项目试导入 build/sprout.wprefab，确认资源可用。芽铃村根位于 (128,110,128)，出生点 (128,111,116)，朝向 0。避免重复放置。跨机导入尚未验证。
2. 修改 src 后先在本地跑测试。要同步至编辑器，在对应工作区确认可编辑预制体目录及脚本头，再运行 ./tools/build.ps1 -AuthorRoot $AuthorRoot，其中 $AuthorRoot 指向实际工作区的 wprefabs/sprout。该操作覆盖两份可编辑脚本正文，保留编辑器标识。地图、模型、UI 改动需另行构建资源。
3. 用编辑器配套 CLI 对预制体执行 validate、build、archive，核对资源版本，在测试场景替换实例并保存，预览后重新 export。仅运行本地构建不会更新场景或导出包。不要直接覆盖正在运行的 scene.data。
4. 开始新物种时追加连续编号，设置 species、zones、BuddyN、WildN 和模型引用，保证 rules.duel 不与物种编号相撞。同步核对稀有等级判断、寻踪文案、跟随高度及自动测试。坐标相对村庄根，距离单位为米。

## 交付边界

造世界原生原型，尚未发布。水下区域可步行进入，未做自由潜泳。图鉴、队伍与徽章写入按玩家隔离的本地存档，助战读取附近玩家，未做同步战斗或玩家对战。存档键值接口尚待平台确认，当前只在同一进程内落盘，详见 05_save.lua 注释。活动提交另见 [活动帖](https://forum.trae.cn/t/topic/611218) 和 [创作指南](https://bytedance.larkoffice.com/wiki/IoDqwLUjeiLyEYkX5z3cKBAyncc)。本目录的 HTML 面板与索引不能作为游戏参赛包。
