// 进度数据源。通过 npm run finish 更新模块。
const journey = {
  date:"2026-12-19", version:"01 · 芽铃村",
  items:[
    ["W01","芽铃村与斜俯视镜头","编辑器实测","P1","出生点、村屋、蓝阶和跟随镜头。部分装饰可穿过。","补建筑碰撞，沿村口到晶洞检查遮挡。","map.js","build/village.png"],
    ["W02","栖息地与野外刷新","编辑器实测","P1","林地、回声洞和沉星湾都有可见野宠。水下区由台阶进入。","调整深水行动和水面过渡，复测垂直距离。","src/03_roam.lua","build/cave.png","build/sea.png"],
    ["P01","物种、属性与稀有解锁","模拟通过","P1","五种原创伙伴。图鉴达到三种后星翎鸟在星光林现身。","在编辑器复测解锁前后的西北林地。","src/01_catalog.lua","tests/core.lua"],
    ["B01","回合对战和收服","编辑器实测","P1","攻击、格挡蓄力、收服或治疗、撤退。露角兽剩四点体力时稳收。","补低概率失败与第三回合重击的边界测试。","src/02_encounter.lua","build/battle.png","build/full.png"],
    ["P02","图鉴、换队与跟随","编辑器实测","P1","三人队伍可切领队。露角兽收服和换领队已试，满队替换需复核。","复测第四种伙伴加入后换入、换回。","src/04_controls.lua","tests/verification.md"],
    ["B02","成长与训练师阿岚","模拟通过","P1","每三点经验升一级，最高十级。村西挑战可得芽铃徽章。","实机验证胜利、徽章和挑战冷却。","src/02_encounter.lua","tests/core.lua"],
    ["M01","附近玩家助战","模拟通过","P0","开战时附近有同伴，收服率增加十五个百分点，受到的伤害降低两点。","双机同房检查范围内外加成和双方图鉴隔离。","src/01_catalog.lua","tests/core.lua"],
    ["U01","横竖屏操作面板","待复测","P0","横屏按钮已操作，竖屏真机与最新版完整回归待测。","复测点击、文本截断及启动时的空引用日志。","src/Panel.lua","ui/1920x1080.html","ui/1170x2532.html","tests/verification.md"],
    ["D01","跨局存档","模拟通过","P1","state 收敛为单一表，05_save.lua 按玩家分键写档并带版本号与校验；重启、旧版本、损坏数据、双玩家隔离与内存回落五组用例通过。","在编辑器确认键值存储接口并接入 JourneyStorage，退出重进验证图鉴、领队、经验与徽章，再换账号确认分键。","src/05_save.lua","src/01_catalog.lua","tests/verification.md"],
    ["A01","立体像素模型","已构建","P2","五只伙伴和一名训练师已有模型，玩家沿用编辑器角色。","为同伴添加转向和待机动作，测试低端设备。","creature.js","fliers.js","assemble.js","models/model-bud.js"],
    ["E01","原生预制体与交接","已构建","P0","原生预制体已在本地验证，公开源码含模型脚本、自动回归和进度回写工具。","在空白造世界项目验证导入、资源权限和出生点。","tools/build.ps1","tests/verification.md","README.md"],
    ["R01","活动适配与提交","待开发","P2","当前为造世界原生原型，未制作本作参赛 HTML，未发布。","确认活动一的格式、工具和截止要求，再决定适配。","README.md","tests/verification.md"],
    ["T1","运行时适配层与单机降级","模拟通过","P0","适配层收敛 Players、Camera、Time 与节点查找，无服务时空转并在回归中报出缺失名称；缺 Wild4、Buddy4、Buddy5 只跳过该节点。","编辑器单机预览进村开战，再临时移除 Wild4 与 Buddy4 复测日志与玩法可用性。","src/00_platform.lua","tests/core.lua","tests/verification.md"],
    ["T2","竖屏界面与点击结算","模拟通过","P0","竖屏竖排通过无头 Chrome 排版检查（6/6 行不出框，字号随屏宽缩放），横屏排布未变；Press 去抖与面板重复绑定已由回归覆盖，变异验证能发现双结算。","编辑器竖屏进村开战复测连点、遮挡与信息条两行；真机复测触摸去抖阈值。","ui/1170x2532.html","build/ui-portrait.png","build/ui-landscape.png","tests/verification.md"]
  ]
}
if(typeof module!=="undefined") module.exports=journey
