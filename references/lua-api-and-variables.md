# 服务端 Lua 5.3 核心 API、触发器、变量周期与系统速查

## 1. 变量类型与持久化周期（防丢失、防跨天 Bug 必查）

| 变量名 | 作用域与类型 | 存取 Lua API | 持久化与重置规则 |
|---|---|---|---|
| `U0~U254` | 个人整型（21亿） | `getplaydef` / `setplaydef` | **永久存库**（小退/下线落盘） |
| `B0~B99` | 个人大整型（19位） | `getplaydef` / `setplaydef` | **永久存库** |
| `T0~T254` | 个人字符串（≤8000字） | `getplaydef` / `setplaydef` | **永久存库（实时写库）** |
| `J0~J499` | 个人整型 | `getplaydef` / `setplaydef` | **每日 00:00 自动清零** |
| `Z0~Z499` | 个人字符串 | `getplaydef` / `setplaydef` | **每日 00:00 自动清零（实时写库）** |
| `N0~N99` / `S0~S99` | 个人临时整型/串 | `getplaydef` / `setplaydef` | 内存临时，**下线清零** |
| `N$名` / `S$名` | 个人命名临时变量 | `getplaydef` / `setplaydef` | 内存临时，**下线清零** |
| `P0~P99` | NPC 对话临时整型 | `getplaydef` / `setplaydef` | **关闭 NPC 窗口清零** |
| `M0~M99` | 地图临时整型 | `getplaydef` / `setplaydef` | **切换地图或下线清零** |
| `Flag [0~799]` | 个人布尔标识 (0/1) | `getflagstatus` / `setflagstatus` | **永久存库**（推荐用于一次性首领奖励） |
| `G0~G499` / `A0~A499` | 全局整型 / 字符串 | `getsysvar` / `setsysvar` | **永久存 `GlobalVal.ini`** |
| `I0~I99` | 全局临时整型 | `getsysvar` / `setsysvar` | 内存临时，**重启清零** |
| `HUMAN` / `GUILD` 自定义 | 命名整型/字符串 | `iniplayvar` → `getplayvar` / `setplayvar(..., save)` | **先初始化再使用**；`save=1` 落盘 |
| `GLOBAL` 自定义 | 全局命名整型/串 | `inisysvar(type, name, mergeMode)` → `getsysvarex` / `setsysvarex(..., save)` | 支持合区合并策略 `0~6`（0留主 1留从 2最大 3最小 4求和 5拼接 6清空） |

---

## 2. 模块加载、跨脚本调用与定时器

- **加载公共模块**：`local cfg = include("QuestDiary/my_cfg.lua")`（相对 `Envir\`）。
- **跨 VM 调用**：`callfunbynpc(actor, vmId, ms, "func", param)`（`QF=999999999`、`QM=999999996`）。
- **调用 TXT 命令/检测**：`callscriptex(actor, "stop")`、`callcheckscriptex(actor, "checkitem", "木剑", 1)`、`gmexecute(actor, "ReloadNpc")`。
- **延迟回调**：`delaygoto(actor, ms, "func,p1,p2", delOnChangeMap)` / `cleardelaygoto(actor, "func")`；全局延迟 `grobaldelaygoto(ms, "func,p1")`（放 QM）。
- **个人定时器**：`setontimer(actor, id, sec, runTimes, kf)` → 回调 QM 的 `ontimer<id>(actor)`；关闭 `setofftimer(actor, id)`。
- **全局定时器**：`setontimerex(id, sec)` → 回调 QM 的 `ontimerex<id>()`；关闭 `setofftimerex(id)`。
- **机器人事件**：`addscheduled("任务名", "RUNONDAY", "20:00:00", "@act_start")`（支持 `SEC`/`MIN`/`HOUR`/`DAY`/`RUNONDAY`/`RUNONWEEK`）；删除 `delscheduled("任务名")`。

---

## 3. 核心触发器速查（全小写！）

### `QManage.lua` (QM)
`startup(sysobj)`、`login(actor)`、`ontimer<X>(actor)`、`ontimerex<X>()`、`loadguild(...)`

### `QFunction-0.lua` (QF)
- **客户端消息**：`handlerequest(actor, msgID, p1, p2, p3, str)`
- **战斗与伤害**：`attackdamage(self, target, hiter, magId, dmg, model)`（返回新伤害）、`struckdamage`、`crittrigger`、`reboundhurt`、`beginmagic`（返回 `false` 拦截施法）、`magselffunc<X>`、`magtagfunc<X>`
- **击杀与死亡**：`killmon(self, mon, killerType, killer, monName, mapID)`、`onkillmob(self, mon)`、`killplay(self, play)`、`playdie(self, hiter)`、`nextdie`（返回 `false` 阻止复活）、`playlevelup(actor)`、`getexp(actor, exp)`
- **道具与穿戴**：`stdmodefunc<X>(self, item)`、`beforeeatitem`、`addbag(self, item)`、`takeonbeforeex` / `takeonex` / `takeoffex`、`groupitemonex`（套装）、`pickupitemex`、`dropitemfrontex`、`checkdropuseitems`
- **经济与交互**：`recharge(actor, gold, prodId, moneyId, isReal)`、`moneychange<X>(actor)`、`clicknpc(actor, npcId, sScript)`（返回 `true` 拦截 TXT）、`buyshopitem`、`canpaimaiitem`
- **时间与地图**：`setday`（当日首次登录）、`resetday`（0 点跨天在线+登录）、`resethour`、`resetweek`、`entermap`、`leavemap`、`playoffline`、`playreconnection`、`mirrormapend(sysobj, mapid)`、`buffchange(actor, buffid, groupid, model)`

---

## 4. 角色、货币、Buff、消息、邮件、红点与跨服 API

### 角色基础信息 (`getbaseinfo` / `setbaseinfo`)
常用 ID：`-1`是否玩家、`0`是否死亡、`1`名称、`2`UserID、`3`MapID、`4/5`X/Y、`6`等级、`7`职业(0战1法2道)、`8`性别、`9/10`HP/MaxHP、`11/12`MP/MaxMP、`13/14`Exp/MaxExp、`34`背包物品数、`36`行会名、`39`转生等级、`43`爆率倍率、`46`PK值、`48`是否安全区、`51`扩展属性(param3=attID)、`56`名字颜色。

### 货币与属性
```lua
local gold = querymoney(actor, 1)                -- 1金币 2元宝... (1~100)
changemoney(actor, 2, "-", 500, "功能消耗", true)
consumebindmoney(actor, "元宝", 500, "优先扣绑元") -- 按 cfg_item.Reserved 组扣费
changelevel(actor, "+", 1)
changeexp(actor, "+", 100000, false)
renewlevel(actor, 1, 0, 50)                      -- 转生+1, 保留等级, 给50属性点
addattlist(actor, "vip_buff", "=", "3#1#100|3#4#50", 1) -- 附加命名属性组
delattlist(actor, "vip_buff")
```

### Buff 系统（自定义 ID 必须 `>= 10000`）
```lua
addbuff(actor, 10001, 1800, 1, nil, {[43]=100})  -- 30分钟自定义Buff
if hasbuff(actor, 10001) then
    local remain = getbuffinfo(actor, 10001, 2)  -- 1层数 2剩余时间 3施法者 4附加属性
    delbuff(actor, 10001)
end
-- 坑：严禁在 bufftriggerhpchange 内直接 delbuff，需用 delaygoto 延迟删除！
```

### 消息、邮件与红点
```lua
-- scope: 1自己 2全服 3行会 4地图 5组队 | Type: 1聊天框 4顶部滚屏 5屏幕滚屏 9飘字提示
sendmsg(actor, 1, '{"Msg":"操作成功！","FColor":250,"BColor":0,"Type":9}')
sendmail(getbaseinfo(actor, 2), 1001, "系统奖励", "请查收您的奖励！", "圣战戒指#1&元宝#500")
sendredvartoclient(actor)                        -- 强制推送红点变量到前端
```

### 跨服关键限制
- 跨服 QF **不可修改**玩家物品、基础属性与称号；无背包掉落、交易、拍卖、邮件。
- 数据不会自动回传本服：通过 `cfg_kuafuval.xls` 同步 `U`/标识/自定义变量，或用 `kfbackcall(id, uid, p1, p2)` 回调本服 `kfsyscall<id>`、`bfbackcall` 回调跨服 `bfsyscall<id>`。

### 常用测试 GM 命令
`@make <物品>`、`@changemoney <ID> + <数>`、`@Mob <怪名> <数>`、`@ClearMon <地图|*> * 0`、`@Move <地图>`、`@PositionMove <地图> <X> <Y>`、`@Level <级>`、`@GameMaster`、`@Superman`、`@ClearBag`。
