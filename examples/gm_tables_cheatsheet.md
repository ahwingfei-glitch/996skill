# 996 引擎高频配置表行模板速查 (`Mir200\Envir\Data\cfg_*.xls`)

## 1. `cfg_equip.xls` — 新增一把战士神兵
| 字段 | 示例值 | 说明 |
|---|---|---|
| `Idx` | `10801` | 唯一装备 ID（避开 1~100 货币段） |
| `Name` | `赤月屠龙` | 装备名 |
| `Stdmode` | `5` | 武器（5/6） |
| `Shape` | `1` | 外观形状 |
| `Weight` | `60` | 重量 |
| `DuraMax` | `35000` | 持久 35（1000=1点） |
| `Attribute` | `0#3#15\|0#4#45\|3#25#5` | `职业#属性ID#值`（0战/1法/2道/3全） |
| `Need` / `NeedLevel` | `0#4` / `50#1` | 需 50 级且 1 转 |
| `Article` | `13` | 掉落提示（`1`禁丢 `2`禁交易 `14`死亡不爆） |
| `Looks` | `1080` | 背包图标 ID（`dev\res\item\`） |
| `ShowName` | *(留空)* | **不用时必须留空，严禁填 `0`** |
| `pickset` | `1#1#1#1` | 类别1、显名、自动拾取、挂机拾取 |

## 2. `cfg_item.xls` — 新增双击触发道具（如双倍爆率卷轴）
| 字段 | 示例值 | 说明 |
|---|---|---|
| `Idx` | `20101` | 唯一道具 ID（>100） |
| `Name` | `双倍爆率卷轴` | 道具名 |
| `Stdmode` | `31` | 双击触发类道具 |
| `Anicount` | `101` | 触发 `QFunction-0.lua` 的 `function stdmodefunc101(actor, item)` |
| `OverLap` | `99` | 最大叠加数（聚灵珠 Stdmode=49 必须留空） |
| `Article` | `1\|2` | 禁丢、禁交易 |

## 3. `cfg_buff.xls` — 新增自定义 Buff（ID 必须 `>= 10000`）
| 字段 | 示例值 | 说明 |
|---|---|---|
| `ID` | `10001` | 自定义 Buff 从 `10000` 起 |
| `name` | `双倍爆率` | 显示名称 |
| `param` | `43#100` | 爆率 +100%（按 `cfg_att_score` ID） |
| `time` | `1800#0#2` | 1800秒、单位秒(`0`)、离线暂停保存(`2`) |
| `group` | `10001` | 同组互斥/叠加控制（`0`=永远叠加） |
| `uniqueType` | `2#0` | 重置时间(`2`)、不叠加属性(`0`) |
| `DelFlag` | `0` | 死亡/切图不清除 |

## 4. `cfg_monster.xls` & `cfg_mongen.xls` — 新增世界 BOSS 与刷怪
- **`cfg_monster.xls`**：`IDX=9001`, `Name=赤月魔尊`, `Race=81`, `Appr=300`, `Lvl=80`, `HP=500000`, `DC=120`, `DCMAX=220`, `WALK_SPD=600`, `ATTACK_SPD=1000`, `Desc=35`（防麻痹1+防毒2+防诱惑32）, `boIsBoss=901`（BOSS 且记掉落日志）, `DropSet=BOSS_COMM`。
- **`cfg_mongen.xls`**（按 1~10 列）：`d507 | 100 | 100 | 赤月魔尊 | 5 | 1 | 3600 | 249 | [@boss_spawn] | 1`（第 10 列=`1` 死亡后 3600 秒刷新，第 6 列数量必须为 `1`）。

## 5. `cfg_mapinfo.xls` & `cfg_npclist.xls` & `cfg_newtask.xls`
- **`cfg_mapinfo.xls`**：`MapId=3 | EventPosX=330 | EventPosY=320 | Range=1 | EventParameters=d507 | PosX=100 | PosY=100 | mapconnect=10`（踩点触发 `mapconnect10`）。
- **`cfg_npclist.xls`**：`id=501 | sScript=盟重/高级传送员 | sMapName=3 | sX=332 | sY=328 | sName=高级传送员 | sFlag=4 | sAppr=7`。
- **`cfg_newtask.xls`**：`ID=101 | TaskTitle=除暴安良 | Pickinfo=击杀白野猪 | Haveinfo=击杀白野猪：%s / %s | Completeinfo=点击领奖 | order=1`。
