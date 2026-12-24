# NPC 脚本、SUI 界面与客户端新框架 (5.40.1+) 联动指南

## 1. NPC 注册 (`cfg_npclist.xls`)

| 列名 | 说明与注意点 |
|---|---|
| `id` | NPC 唯一编号（动态 `createnpc` 不可与之冲突） |
| `sScript` | 脚本路径（相对 `Mir200\Envir\Market_Def\`，如 `盟重/地图传送`）。**高危红线（TXT NPC）**：引擎加载时会自动拼接 **`-<sMapName>.txt`**！例如 `sScript=道观/流派导师`、`sMapName=1` 时，实际文件名必须叫 `道观\流派导师-1.txt`；若同一 NPC 放在比奇(`0`)与道观(`1`)，必须同时建 `-0.txt` 和 `-1.txt`，否则点击完全打不开！ |
| `sMapName` | 所在地图号（**坑：大小写必须与前后端一致，否则小地图不显示名称**） |
| `sX` / `sY` | 坐标 |
| `sName` | NPC 显示名称 |
| `sFlag` | 朝向（`4` 正面） |
| `sAppr` | 外观模型 ID |
| `BronBuffID` | 头顶常驻特效 ID |
| `SavePrc` | 商店保存模式：`0` 走 M2 默认、`1` 不保存、`2` 保存 |

---

## 2. 服务端 Lua NPC 脚本 (`Envir\Market_Def\*.lua`，GBK 编码)

### 核心规则
- 入口函数固定为 `function main(actor)`。
- 界面通过 `say(actor, msg)` 下发 SUI 标签字符串；关闭用 `close(actor)`。
- **按钮回调传参**：`link=@函数名,参数1,参数2`（逗号分隔，**全小写**，对应 `function 函数名(actor, p1, p2)`）。

### 常用 SUI 标签与 HUD/OK 框
```lua
function main(actor)
    local msg = [[
        <Img|x=0|y=0|width=520|height=340|img=public/bg_npc_01.png|bg=1|move=1|reset=1>
        <Button|x=490|y=10|nimg=public/1900000510.png|pimg=public/1900000511.png|link=@exit>
        <Text|x=200|y=25|size=20|color=250|text=高级地图传送员>
        <RText|x=40|y=75|size=16|color=255|text=当前等级：<]] .. getbaseinfo(actor, 6) .. [[/FCOLOR=251>  需要 50 级 + 1000 元宝>
        <ItemShow|x=40|y=120|itemid=10001|itemcount=1|showtips=1|bgtype=1>
        <Button|x=180|y=250|nimg=public/1900000611.png|size=18|color=255|text=立即传送|link=@enter_boss_map,d507,100,100>
    ]]
    say(actor, msg)
end

function enter_boss_map(actor, mapid, x, y)
    if getbaseinfo(actor, 6) < 50 then
        sendmsg(actor, 1, '{"Msg":"等级不足50级！","FColor":249,"BColor":0,"Type":9}')
        return
    end
    if querymoney(actor, 2) < 1000 then
        sendmsg(actor, 1, '{"Msg":"元宝不足！","FColor":249,"BColor":0,"Type":9}')
        return
    end
    if changemoney(actor, 2, "-", 1000, "传送扣元宝", true) then
        mapmove(actor, mapid, tonumber(x), tonumber(y), 2)
        close(actor)
    end
end
```

### Lua 版 NPC 商店写法
```lua
pricerate = 100
itemstype = { 1, 2, 5, 6, 43 }                       -- 允许买卖修理的 StdMode
goods = { { "草鞋", 15, 10 }, { "木剑", 25, 5 } }   -- {物品名, 数量, 刷新间隔}
function main(actor)
    say(actor, "欢迎光临\\<买/@buy>\\<卖/@sell>\\<修理/@repair>")
end
```

### 常用 NPC / 界面扩展 API
- **动态 NPC**：`createnpc(map, x, y, tbl2json({Idx=9001, npcname="临时商人", appr=7, script="TempNpc"}))` / `delnpc(name, map)`
- **头顶叹号/问号**：`setnpceffect(actor, npcIdx, 5055, -1, -1)`（`5055` 叹号、`5056` 问号）/ `delnpceffect(actor, npcIdx)`
- **自动寻路/打开 NPC**：`opennpcshowex(actor, npcIdx, range)`
- **主界面自定义按钮**：`addbutton(actor, winId, btnId, suiStr)` / `delbutton(actor, winId, btnId)`（`winId`: `101`左上 `102`右上 `103`左下 `104`右下 `105~108`四边中 `7`背包 `110`任务栏）
- **二次确认框**：`messagebox(actor, "确认消耗1000元宝？", "@do_ok,1", "@do_cancel")`
- **气泡提示**：`addbutshow(actor, id, "首充礼包", "@diyfunc_firstpay")`（回调必须以 `diyfunc_` 开头）
- **打开官方系统面板**：`openhyperlink(actor, panelId, 1)`（`1`装备 `4`技能 `7`背包 `9~12`商城 `13`行会 `16`邮件 `24`小地图 `26`充值 `27`拍卖 `32`排行）

---

## 3. 何时使用 `say()` SUI vs 客户端新框架 `GUILayout`

| 维度 | 服务端 `say()` SUI 字符串界面 | 客户端新框架 `GUILayout` (5.40.1+) |
|---|---|---|
| **更新成本** | 纯服务端热重载（`@ReloadNpc`），免客户端补丁 | 需同步更新客户端 `dev\GUILayout\` / `GUIExport\` |
| **交互体验** | 每次点击走服务端并重绘，适合简单对话/传送/领取 | 完整控件树（`ListView`/分页/拖拽/特效/本地事件实时刷新） |
| **安全权威** | 逻辑全在服务端 | 客户端仅展示，**扣费与发奖必须在服务端 `handlerequest` 二次校验** |

---

## 4. 客户端新框架 (`dev\GUILayout\`，UTF-8 编码) 速查

### 双端通信协议（Lua 服务端 ↔ Lua 客户端）
- **服务端 → 客户端**：`sendluamsg(actor, msgID, p1, p2, p3, str)`（`str` 上限 16000 字节）
  - 客户端在 `dev\GUILayout\GUIUtil.lua` 注册：`SL:RegisterLuaNetMsg(msgID, function(msgID, p1, p2, p3, msgData) ... end, widget)`（同一 `msgID` 只能注册一个回调；传 `widget` 可随窗口关闭自动注销）。
- **客户端 → 服务端**：`SL:SendLuaNetMsg(msgID, p1, p2, p3, sendStr)`
  - 服务端在 `QFunction-0.lua` 接收：`function handlerequest(actor, msgID, p1, p2, p3, str)`。
- **JSON 避坑**：`SL:JsonEncode(tbl, false)` / `SL:JsonDecode(str, false)` 务必传 `false`，否则默认过滤器会拦截含 `_`、`index`、`set`、`end` 等字符的键名！

### 常用 `GUI:` 与 `SL:` 接口
- **窗口与布局**：`GUI:Win_Create(id, x, y, w, h, hideMain, hideLast, needVoice, escClose, isRevmsg, npcID)`、`GUI:LoadExport(parent, "dir/panel")`、`local ui = GUI:ui_delegate(parent)`、`GUI:Win_CloseByID(id)`、`GUI:Win_BindNPC(win, npcID)`。
- **高频控件**：`GUI:Image_Create`、`GUI:Button_Create` + `GUI:addOnClickEvent`、`GUI:Text_Create`、`GUI:RichText_Create`、`GUI:ListView_Create`、`GUI:ItemShow_Create(parent, id, x, y, {index=idx, count=1, look=true, bgVisible=true})`、`GUI:Effect_Create`。
- **元变量**：`SL:GetMetaValue("LEVEL" | "MONEY" | "MONEYEX" | "ITEM_COUNT" | "BAG_REMAIN_COUNT" | "MAP_ID" | "SCREEN_WIDTH" | "SCREEN_HEIGHT" | "IS_PC_OPER_MODE")`。
- **客户端事件**：`SL:RegisterLUAEvent(eventID, tag, cb)`（**关闭窗口时务必 `SL:UnRegisterLUAEvent` 防止泄漏**）。
  - 常用事件：`LUA_EVENT_MONEYCHANGE`、`LUA_EVENT_LEVELCHANGE`、`LUA_EVENT_PLAYER_EQUIP_CHANGE`、`LUA_EVENT_CHANGESCENE`、`LUA_EVENT_CLOSEWIN`、**`LUA_EVENT_BAG_ITEM_CAHNGE`**（注意引擎拼写为 `CAHNGE`！）。
