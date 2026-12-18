# 任务系统与开放地图/副本完全指南

## 1. 新任务系统 (`cfg_newtask.xls` + Lua API)

### 配置表结构 (`cfg_newtask.xls`)
| 列名 | 说明 |
|---|---|
| `ID` | 任务唯一编号 |
| `TaskTitle` | 任务标题（显示在左侧任务栏） |
| `Pickinfo` | 未接取/刚接取描述 |
| `Haveinfo` | 进行中描述（支持 `%s` 占位符，由 `newpicktask` / `newchangetask` 按序填入） |
| `Completeinfo` | 可交付/已完成描述 |
| `EffectId` | 任务状态特效：`0#特效ID#X#Y\|1#特效ID#X#Y\|2#特效ID#X#Y`（0未接/1进行/2完成） |
| `order` | 排序权重 |

### 服务端 Lua API 与触发器
```lua
-- 任务生命周期操作
newpicktask(actor, taskId, 0, 10)          -- 接取任务，替换 Haveinfo 中的第1、2个 %s
newchangetask(actor, taskId, curCnt, 10)   -- 刷新任务进度
newcompletetask(actor, taskId)             -- 标记任务为可提交/完成态
newdeletetask(actor, taskId)               -- 从任务栏移除任务
tasktopshow(actor, taskId)                 -- 置顶指定任务（仅支持同时置顶1个）
```
- **QF 触发器（`QFunction-0.lua`，全小写）**：
  - `picktask(actor, taskID)` — 接取任务后触发
  - `clicknewtask(actor, taskID)` — **玩家点击任务栏触发**（通常在此实现自动寻路找 NPC `opennpcshowex` 或传送地图并开启挂机 `mapmove` + `startautoattack`）
  - `changetask(actor, taskID)` — 刷新进度时触发
  - `completetask(actor, taskID)` — 达成完成态时触发
  - `deletetask(actor, taskID)` — 删除任务时触发
- **持久化建议**：任务状态与计数必须存入持久变量（`U0-U254` 或 `HUMAN` 自定义变量），切勿存 `N`/`N$` 临时变量，并在 `login(actor)` 时按需恢复进度显示。

---

## 2. 开放新地图完整清单

### 第 1 步：放置地图资源
- 服务端：`Mir200\map\<地图文件>.map`
- 客户端：`dev\scene\map\`（地图）与 `dev\scene\Mmap\`（小地图，同步更新 `Mir200\Envir\MiniMap.txt`）

### 第 2 步：注册 `Mir200\Envir\MapInfo.txt`
常用地图参数：
| 参数 | 作用 |
|---|---|
| `SAFE` | 整张地图为安全区 |
| `FIGHT` / `FIGHT2` / `FIGHT3(0\|1)` | PK 不红名/活动战场模式 |
| `RUNMON(1)` / `RUNHUMAN(1)` | 允许穿怪 / 穿人 |
| `EXPRATE(150)` | 地图经验倍率（150 = 1.5 倍） |
| `ONKILLMON` | 开启该地图击杀触发 `onkillmob(actor, mon)` |
| `HITMON(@label)` | 攻击该地图怪物时触发 |
| `CHECKQUEST(Q001)` | 进入地图执行 `MapQuest_def\Q001.txt` |
| `NORECONNECT(3:330:330:5)` | 下线重连强制回传到指定地图坐标 |
| `NODROPUSEITEMS` | 死亡不爆身上装备 |
| `DELDROPITEM` | 死亡不爆背包物品 |
| `NOGUAJI` | 禁止自动挂机 |
| `CAMP` | 开启阵营模式（配合 `setcamp`） |
| `INCHP` / `DECHP` / `INCMONEY` / `DECMONEY` | 定时增减血量或货币（泡点地图） |

### 第 3 步：安全区 (`cfg_startpoint.xls`) 与传送门 (`cfg_mapinfo.xls`)
- **安全区 (`cfg_startpoint.xls`)**：`MapID`, 四角坐标 `X1/Y1`（左上）、`X2/Y2`（左下）、`X3/Y3`（右下）、`X4/Y4`（右上）, `Type=4`, 中心点 `CenterX/CenterY`。
- **传送门 (`cfg_mapinfo.xls`)**：
  - `MapId`、`EventPosX/Y`、`Range` → 传送至 `EventParameters`（目标地图）、`PosX/Y`。
  - 若需要等级/门票校验，在 `mapconnect` 填 `1~999`，踩点时**不直接传送**，改为触发 QF 的 `mapconnect<ID>(actor)`（可用 `<$MAPCONNECTID>`、`<$MAPINTOID>`、`<$MAPINTOX>`、`<$MAPINTOY>`）。
- **动态背景特效 (`cfg_mapbginfo.xls`)**：**坑：`mapId` 必须全小写！** `imgPath` 与 `imgPath2` 必须为 PNG 且宽高一致。

---

## 3. 地图与镜像副本 (MirrorMap) Lua API

```lua
-- 玩家移动
map(actor, "3")                                   -- 随机落点传送
mapmove(actor, "3", 330, 330, 3)                  -- 指定坐标+半径传送
gotonow(actor, 330, 330)                          -- 客户端自动寻路
gohome(actor)                                     -- 回到最近安全区
movemapplay(actor, fromMap, toMap, x, y, range)   -- 将整张地图玩家全部传送

-- 创建个人/组队镜像副本（oldMap 必须是基础地图，不能是另一个镜像地图！）
local copyId = "fb_" .. getbaseinfo(actor, 2)     -- 用玩家 UserID 拼接唯一副本号
if checkmirrormap(copyId) then
    delmirrormap(copyId)
end
addmirrormap("D507", copyId, "个人试炼副本", 1800, "3", 0, 330, 330)
mapmove(actor, copyId, 50, 50, 2)
genmon(copyId, 55, 55, "白野猪", 8, 10, 255)

-- 副本倒计时查询与结束回调 (QFunction-0.lua)
local leftSec = mirrormaptime(copyId)             -- 查询剩余秒数
mirrormaptime(copyId, 600)                        -- 重设剩余秒数
function mirrormapend(sysobj, mapid)
    -- 镜像地图到期自动销毁时触发，可用于清理关联数据
end

-- 地图定时器与动态传送门
setenvirontimer(copyId, 1, 5, "@fb_tick," .. copyId) -- 每5秒回调 function fb_tick(sysobj, mapid)
setenvirofftimer(copyId, 1)
addmapgate("回城门", copyId, 50, 50, 2, "3", 330, 330, 1800)

-- 地图查询（注意 getplaycount 无人时返回 "0"，务必判断 type == "table"！）
local players = getplaycount(copyId, true, true)
local pCount = (type(players) == "table") and #players or 0
local monCnt = getmoncount(copyId, -1, true)
local rx, ry = getmaprandxy(copyId)
local canWalk = gridattr(copyId, rx, ry, 1)       -- 1可行走 2安全区 3攻城区域
```
