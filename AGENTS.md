# 分模块接手

从 PROGRESS.md 按稳定编号定位模块。改玩法以 src 为准，改界面检查 ui 两种尺寸。生成文件、编辑器快照及压缩包不作为日常源码。共用状态和按钮顺序变化要联查邻接模块。

每次交接须依照 AGENT_PROMPT.md 执行 npm run finish -- 编号 状态 "结果" "下一步" tests/verification.md，自动更新 progress.js、PROGRESS.md、HISTORY.md。回归失败不得声称通过。编号保留，新增事项追加。字段顺序为编号、名称、状态、优先级、现状、下一步、源码、证据及附加链接。运行 node tools/index.cjs 刷新文字索引并检查文件。离线页面直接使用 progress.js。

改动玩法后运行 npm test，记录 tests/verification.md 中的验证环境、预期、实际与未测范围。模拟通过、编辑器实测、真机联机分开记录。重新导出时同步快照，记录版本与校验值。
