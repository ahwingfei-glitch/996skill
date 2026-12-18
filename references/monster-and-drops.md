# 怪物配置、刷怪与爆率完全指南

## 1. 怪物表 (`cfg_monster.xls`)

### 核心字段
| 列名 | 说明与关键取值 |
|---|---|
| `IDX` | 怪物唯一编号 |
| `Name` | 怪物名称（与 `cfg_mongen`、`cfg_monitems`、`MonItems\<名>.txt` 严格匹配） |
| `Race` | AI 类型：`81` 常规主动怪、`98` 被动怪、`11/12` 无敌守卫、`51/52/82/90/105` 可挖取、`100` 骷髅、`114` 神兽、`216` 拾取小精灵、`220` 不可移动蛋/柱、`227` 异界之门传送怪、`999` 自定义 AI（联动 `cfg_monattack`）、`110/311/312` 沙巴克城门 |
| `RaceImg` / `Appr` | 外观与模型资源 ID（联动 `cfg_model_info`） |
| `Lvl` / `Exp` | 等级、击杀经验 |
| `Undead` | `0` 活物（默认可诱惑，除非 `Desc` 含 `32`）；`1` 不死系（可被圣言术秒杀） |
| `CoolEye` | 破隐身概率（%） |
| `Attribute` | 扩展属性 `3#属性ID#值\|...`（与 `HP/DC/MC` 累加；支持 `cfg_att_score` ID: `1..4,9..17,21..29,34,63,64,68,71,74,75,79..82,84,85,90`） |
| `WALK_SPD` / `ATTACK_SPD` | 移动/攻击间隔（最低 `100`ms，越小越快；**实际攻击间隔取 `max(ATTACK_SPD, WALK_SPD)`**） |
| `Desc` | 抗性位掩码：`1` 防麻痹、`2` 防毒、`4` 防暴击、`8` 防吸血、`16` 强制受物理伤害、`32` 防诱惑 |
| `Color` | 名字颜色 `普通色#等级差#高等级色`（0~255） |
| `RehealthCd` | 回血控制：`-1` 不回血；`3000#800` 每 3 秒回 8‰；`3000` 每 3 秒按 M2 默认比例；留空走 M2 默认（道士绿毒暂停回血） |
| `ViewRange` | 警戒视野（默认 `8`） |
| `DropType` | 归属模式：`0` 归属者、`1` 自由拾取、`2` 行会归属、`3` 无归属有保护计时 |
| `Through` | 穿人穿怪：`0` 阻挡、`1` 穿人、`2` 穿怪、`3` 互穿 |
| `boIsBoss` | `0` 普通怪（会被智能清怪）；`1~899` BOSS（免疫控制且不智能清怪）；`900~999` BOSS 且记掉落日志；`>1000` 普通怪但不智能清怪 |
| `GuardRange` | 拉脱距离：`X` 跑回出生点，`100+X` 直接瞬移回出生点 |
| `McType` | 攻击元素 `1~7`（火冰雷风圣暗幻）；**坑：配置了 `McType` 且 `MC/MCMAX` 有值时，`DC/DCMAX` 会被忽略！** |
| `FireMAC`..`PhantomMAC` | 强/弱元素：`>=1` 强元素，`<=-1` 弱元素 |
| `Behaviortype` | 行为位掩码：`1` 不攻击玩家、`2` 不可选为目标、`4` 优先打玩家目标、`8` 优先打攻击玩家者、`16` 优先打人而非宝宝、`32` 重叠不攻击（Race=999）、`64` 守卫打宝宝、`128` 无弯腰动作 |
| `ai` | `Race=999` 专用：`技能ID1#ID2\|移动模式#最小瞬移距#瞬移率\|逃跑距`（移动模式：`1` 不动、`2` 石化、`3` 瞬移追击、`4` 100% 瞬移、`5` 钻出、`6` 钻入钻出、`9` 原地钻地、`10` 祖玛雕像） |
| `DropSet` | 绑定 `cfg_monitems.DROPSET` 公共掉落组 |
| `killmonX` | 击杀触发：`-1` 不触发；留空触发 `killmon`；填 `X` 触发 `killmon<X>` |

---

## 2. 刷怪表 (`cfg_mongen.xls`)

按列位置 1–15 配置：
1. `Map`：地图号
2. `X`、3. `Y`：坐标（**填 `0` `0` 表示全图随机刷新，忽略范围**）
4. `MonsterName`：怪物名
5. `Range`：刷新半径
6. `Count`：刷怪数量
7. `RespawnSec`：刷新秒数（支持全局变量如 `<$STR(G2)>`，需在 `startup` 调用 `reflashvarmon("G2")` 生效）
8. `MinimapColor`：小地图圆点颜色（0~255）
9. `TriggerQF`：刷怪触发 QF 标签（如 `[@boss_spawn]`；Lua 回调参数为 `(sysobj, monobj)`）
10. `RespawnByDeath`：`0` 按开服时间循环刷新；`1` 按**死亡后倒计时**刷新（**坑：设 `1` 时第 6 列 `Count` 必须为 `1`！**）
11. `TombNpcID#Scale`、12. `TombX`、13. `TombY`：BOSS 死亡墓碑倒计时 NPC 及坐标
14. `PortalParams`（`Race=227` 异界之门）：`重启延迟#目标地图#X#Y#开启分钟#随机范围`（需第 10 列=`1`）
15. `PortalTriggerQF`：`1` 触发 `[@GateMonMove<MonIDX>]`（常量 `<$GATEMOVE_MAP/X/Y>`）

---

## 3. 爆率配置（两种模式，按 M2 开关选择）

### 模式 A：表格爆率 (`cfg_monitems.xls`)
支持超 65,535 行拆表：`cfg_monitems.xls`（主表必备）+ `cfg_monitems1.xls` ~ `cfg_monitems5.xls`。

| 列名 | 规则与注意点 |
|---|---|
| `IDX` | 行唯一编号 |
| `MON_NAME` | 怪物名称（精确匹配） |
| `START_LV` / `END_LV` | 角色等级区间限制 |
| `ITEM_ID` | 物品 ID（**优先于物品名**；留空按物品名匹配） |
| `PERCENT` | 分数概率 `1/N`（**优先级高于 `PERCENT10000`**） |
| `PERCENT10000` | 万分比 `N`（表示 `N/10000`，仅在 `PERCENT` 为空时生效） |
| `AMOUNT` | 数量：`N` 或区间 `Min#Max` |
| `GROUPING` | `0`/留空 = 独立计算；**相同非零分组编号 = 打乱顺序遍历，命中 1 件即停止**（适合“套装 N 选 1”） |
| `START_DATE`/`END_DATE` | 生效日期（`YYYY.MM.DD` 或 `-` `/`） |
| `START_TIME`/`END_TIME` | 生效时段（`h:mm:ss`） |
| `CHUFA` | QF 触发标签；**高危坑：填了 `CHUFA` 后该行不会掉落物品，仅触发脚本！** |
| `DROPSET` | 掉落组名（对应 `cfg_monster.DropSet`，实现多怪复用同一爆率组） |
| `ISOVERLAP` | `0`/`1` 是否叠加掉落（对金币无效） |

### 模式 B：TXT 爆率 (`Mir200\Envir\MonItems\<怪物名>.txt`，ANSI/GBK)
1. **标准行**：`1/10 圣战戒指` 或 `1/1 金币 10000`
2. **随机组 `#CHILD ... RANDOM`**（忽略内部概率，等概率必选 1 件）：
   ```text
   #CHILD 1/5 RANDOM
   (
   1/1 圣战头盔
   1/1 圣战项链
   1/1 圣战手镯
   1/1 圣战戒指
   )
   ```
3. **条件子组 `#CHILD 1/2`**（先判外层 1/2，通过后再按内层各自概率独立判定）。
4. **复用公共库 `#CALL`**：
   - 在 `MonItems\赤月恶魔.txt` 写：`#CALL [\\爆率系统\通用药水.txt] @高级药水`
   - 在 `QuestDiary\爆率系统\通用药水.txt` 中用 `{ ... }` 包裹标签内容。
5. **精准爆率（脚本拦截与条件块）**：
   - QF 拦截：`1/10 屠龙|@check_tulong_drop` → 脚本读取 `<$CURRTEMNAME>`，调用 `ALLOWDROP 1` 放行 / `ALLOWDROP 0` 拦截（仅玩家击杀触发，守卫不触发）。
   - 变量条件块：`#CASE N10|1 RANDOM` 或 `#IF [N20 > 100, N20 < 110|1] RANDOM`（`|1` 表示触发后清零变量；不支持自定义变量）。

---

## 4. 怪物与爆率常用 Lua API

```lua
-- 刷怪
local monList = genmon(mapid, x, y, "白野猪", 5, 3, 255)
genmonex(mapid, x, y, "赤月魔尊", 3, 1, 0, 249, "世界BOSS·赤月魔尊", 0)
reflashvarmon("G2") -- 刷新使用变量作为间隔的 cfg_mongen

-- 清怪
killmonsters(mapid, "白野猪", 0, false)          -- count=0 清全部, drop=false 不爆
killmonbyobj(actor, mon, true, true, true)       -- 击杀指定怪物对象
killmapmon(mapid, x, y, -1, "*", false, true)    -- range=-1 全图

-- 爆率与额外掉落（通常在 QFunction-0.lua 的 killmon 中调用）
monitems(actor, 1)                               -- 额外触发一次当前怪物爆率
monitemsex(actor, "祖玛教主", 1, 0)               -- 按指定怪物爆表补爆（最多20次）
additemtodroplist(actor, mon, "屠龙|麻痹戒指")    -- 必掉指定物品（一次性）

-- 个人爆率倍率读取与设置 (getbaseinfo/setbaseinfo ID=43)
local rate = getbaseinfo(actor, 43)
setbaseinfo(actor, 43, rate + 100)

-- 怪物查询与控制
local cnt = getmoncount(mapid, -1, true)         -- -1所有怪, true忽略宝宝
local rangeCnt = checkrangemoncount(mapid, "白野猪", x, y, 10)
local monName = getbaseinfo(mon, 1, 0)           -- 0去数字显示名, 1原始DB名
local monIdx = getbaseinfo(mon, 55)              -- 怪物 IDX
```
