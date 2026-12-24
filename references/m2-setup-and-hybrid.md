# M2 `!Setup.txt` 实战参数、TXT+Lua 混合架构与 Excel 批量改表规范

> 本文档提炼自真实线上 996 传3生产服架构，专门解决“文档与实服不一致”的高频实战问题。

## 1. 调服前必查三件套（防白忙活！）

在动手修改任何爆率、表或发 GM 命令前，**先核对服务端根目录下的 3 个文件**：

1. **`Mir200\!Setup.txt` → 确认爆率模式 (`MonItemMode`)**：
   - **`MonItemMode=1`**：服务端读取 **`Envir\MonItems\<怪物名>.txt`**（TXT 爆率），此时修改 `cfg_monitems.xls` **完全不会生效**！
   - **`MonItemMode=0`（或表格模式）**：服务端读取 `Envir\Data\cfg_monitems.xls`（及 `1~5` 分表）。
2. **`Mir200\Command.ini` → 确认真实 GM 命令名**：
   - 许多生产服会将 `@make`、`@ReloadNpc`、`@Mob`、`@Move` 改为中文或简写（例如 `Make=s`、`ReloadNpc=刷新NPC`、`Mob=产怪`、`ClearMon=清除怪物`）。
   - 给 GM 提供测试或热重载命令前，先核对 `Command.ini`！
3. **`Mir200\Envir\Market_Def\` → 确认脚本架构**：
   - **纯 Lua 服**：存在 `QFunction-0.lua`、`QManage.lua`，NPC 脚本为 `.lua`。
   - **TXT + Lua 混合服（线上非常常见）**：核心仍是 `QFunction-0.txt`、`QManage.txt`，但通过 `LuaFuncList.txt` + `LuaFunc-0.lua`（扩展执行命令）和 `LuaCondList.txt` + `LuaCond-0.lua`（扩展 `#IF` 检测条件）在 TXT 中调用 Lua 逻辑。

---

## 2. `Mir200\!Setup.txt` 高频 M2 参数速查

| 分节 | 参数键名 | 作用说明 |
|---|---|---|
| `[Server]` | `ServerName` / `TestLevel` / `TestGold` / `NonPKServer` | 区服名、测试初始等级/金币、是否非 PK 服 |
| `[Kuafu]` | `OpenKuafu` / `NewKuafu` / `KuafuIP` / `KuafuPort` | 跨服总开关与连接地址 |
| `[Setup]` | **`MonItemMode`** | 爆率模式切换（`1`=TXT `MonItems\`） |
| `[Setup]` | `MonDropRate` / `GlobalMonDropRate` / `GlobalGoldDropRate` / `GlobalMonGenRate` | 全局爆率、金币倍率、刷怪倍率 |
| `[Setup]` | `MaxLevel` / `BagOrgSize` / `BagAddSendMail` | 满级上限、初始背包格数、背包满自动发邮件 |
| `[Setup]` | `HomeMap` / `RedHomeMap` / `CastleHomeMap` | 回城地图、红名复活地图、沙城回城图 |
| `[BornMapPoint]` | `WarHomeMap` / `WizHomeMap` / `TaoHomeMap` | 三职业出生地图 |
| `[Setup]` | `DieScatterBag` / `KillByHumanDropUseItem` / `KillByMonstDropUseItem` / `HumMaxDropCount` / `HumBagMaxDropCount` | 死亡爆装备与爆背包开关及单次最大爆出数 |
| `[Setup]` | `InSafeDisableDrop` / `SafeZoneRunAll` / `ForBidMonsterSafeAreaPk` | 安全区禁丢、安全区穿人、禁止怪物安全区攻击 |
| `[Setup]` | `MaxLuckValue` / `UpgradeWeaponMaxPoint` / `UpgradeWeaponMaxCount` | 最高幸运值、武器升级点数/次数上限 |
| `[Setup]` | `GroupMembersMax` / `GuildMembersMax` | 组队/行会人数上限 |
| `[Setup]` | `PaimaiRate` / `BaiTanRate` / `StallRate` | 拍卖行/摆摊交易税率（%） |
| `[Setup]` | `boSaveLuaInstance` | 是否缓存 Lua 虚拟机实例 |
| `[arrHumDrop]` | `EquipQualityDropRate1..6` / `BagQualityDropRate1..6` | 按装备品质与红名状态控制死亡掉落概率 |

---

## 3. 真实 `cfg_*.xls` 文件结构特征与批量改表规范

线上 996 引擎的 `.xls`（Excel 97–2003 二进制格式）存在以下真实规律，手写脚本或人工改表时必须遵守：

1. **Sheet 名称不统一**：不同表的第一个工作表名可能是 `Sheet1`、`Sheet3`、`Sheet5`、`out`（`cfg_newtask`、`cfg_store`）、`cfg_newbuffer`（`cfg_buff`）、`cfg_mapinfo`、`temp`（`cfg_game_data`）——工具必须按**索引 `0`** 读取，切勿写死 `"Sheet1"`。
2. **多行 `//` / `///` 元数据表头**：
   - 表头通常占 2–4 行，第 0 列以 `//` 或 `///` 开头（如版本号 `//ver`、主键声明 `///key`、中文注释、英文字段名）。
   - 表格中间也可能穿插 `//比奇县` 这类分段注释行（常见于 `cfg_mongen.xls`、`cfg_mapinfo.xls`）——修改脚本必须跳过注释行，绝不可把注释行当数据覆盖。
3. **改表安全铁律**：
   - **必须先备份**：修改任何 `.xls` 前，先生成带时间戳的备份副本（如 `cfg_equip.xls.bak_YYYYMMDD_HHMMSS`）。
   - **保留 `.xls` 格式**：使用 `xlrd` 读取 + `xlutils.copy` 写回 `.xls`（切勿保存成 `.xlsx` 改后缀，M2 无法识别）。
   - **使用内置工具**：直接运行 [xls_tool.py](../scripts/xls_tool.py) 进行表结构检查、关键词搜索、红线校验与带自动备份的安全修改。

---

## 4. 实服高频踩坑避雷清单（来自生产服实测）

1. **TXT NPC 脚本必须带 `-<地图号>.txt` 后缀**：
   - `cfg_npclist.xls` 填 `sScript=目录/流派导师`、`sMapName=1` 时，实际文件必须是 `Market_Def\目录\流派导师-1.txt`。缺少 `-地图号` 后缀会导致 NPC 点击无任何反应。
2. **TXT 脚本与 Lua API 货币命令严禁混用**：
   - **TXT 脚本**：`MONEY 元宝 + 100`、`MONEY 元宝 - 50`、`CHECKMONEY 元宝 ? 50`（按货币中文名）。
   - **Lua 脚本**：`changemoney(actor, 2, "+", 100, "原因", true)`、`querymoney(actor, 2)`（按数字 ID）。
   - 在 TXT 中误写 `CHANGEMONEY 2 + 100` 会直接触发 M2 `脚本错误2`。
3. **TXT `While ... EndWhile` 内禁止写 `#IF` / `#ACT`**：
   - `While` 块位于 `#ACT` 内部，直接嵌套 `#IF` 会破坏循环；正确写法是在 `While` 内 `GOTO @子标签`，把 `#IF` / `#ACT` 写在子标签中。
4. **严格个人归属刷地上物品优先用 Lua `gendropitem(..., 4)`**：
   - TXT `THROWITEM` 在部分 M2 版本中 `参数8=0` 会把丢弃者本人也锁成不可拾取；通过 `LuaFunc-0.lua` 调用 `gendropitem(mapId, actor, x, y, tbl2json(items), tbl2json(data), range, 4)`（`owner=4` 仅归属自己）最稳妥。
5. **克隆独立测试服必须修正 3 处硬编码路径**：
   - 复制 `MirServer3` 到新目录（如 `MirServer3_V2`）后，务必同步替换 `Config.Json`、`DBServer\dbsrc.ini`、`Mir200\!Setup.txt` 中的旧路径，否则启动后仍会误读原版 `Envir\`。
