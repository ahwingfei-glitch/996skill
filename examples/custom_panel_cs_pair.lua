-- =========================================================================
-- 996引擎 服务端 Lua + 客户端新框架 (5.40.1+) 双端通信模板
-- 协议约定：
--   MSG_S2C_SYNTH = 2001  (p1=1 打开界面, p1=2 合成结果提示)
--   MSG_C2S_SYNTH = 2002  (p1=目标装备Idx)
-- =========================================================================

-- =========================================================================
-- PART 1: 服务端代码 (Mir200\Envir\Market_Def\QFunction-0.lua, GBK编码)
-- =========================================================================
--[[
local MSG_S2C_SYNTH = 2001
local MSG_C2S_SYNTH = 2002

-- NPC 或命令调用此函数通知客户端打开合成面板
function open_synth_panel(actor)
    sendluamsg(actor, MSG_S2C_SYNTH, 1, 0, 0, "10001")
end

-- 接收客户端 SL:SendLuaNetMsg 请求（服务端必须做全量校验！）
function handlerequest(actor, msgID, p1, p2, p3, str)
    if msgID == MSG_C2S_SYNTH then
        if getbagblank(actor) < 1 then
            sendluamsg(actor, MSG_S2C_SYNTH, 2, 0, 0, "背包已满")
            return
        end
        if querymoney(actor, 2) < 500 or not checkitems(actor, "金刚石#5", 0, 0) then
            sendluamsg(actor, MSG_S2C_SYNTH, 2, 0, 0, "材料或元宝不足")
            return
        end
        if not takeitem(actor, "金刚石", 5) then
            sendluamsg(actor, MSG_S2C_SYNTH, 2, 0, 0, "扣除材料失败")
            return
        end
        if not changemoney(actor, 2, "-", 500, "装备合成", true) then
            giveitem(actor, "金刚石", 5, 0) -- 异常回滚
            return
        end
        giveitem(actor, "屠龙", 1, 0)
        sendluamsg(actor, MSG_S2C_SYNTH, 2, 1, 0, "合成成功：获得【屠龙】！")
    end
end
]]

-- =========================================================================
-- PART 2: 客户端入口注册 (dev\GUILayout\GUIUtil.lua, UTF-8编码)
-- =========================================================================
--[[
SL:RegisterLuaNetMsg(2001, function(msgID, p1, p2, p3, msgData)
    if p1 == 1 then
        SL:Require("GUILayout/MySynthPanel", true)
        MySynthPanel.main(tonumber(msgData) or 10001)
    elseif p1 == 2 then
        SL:ShowSystemTips(msgData or "")
        if MySynthPanel and MySynthPanel.refresh then
            MySynthPanel.refresh()
        end
    end
end)
]]

-- =========================================================================
-- PART 3: 客户端面板实现 (dev\GUILayout\MySynthPanel.lua, UTF-8编码)
-- =========================================================================
MySynthPanel = {}

function MySynthPanel.main(targetItemIdx)
    if GUI:GetWindow(nil, "MySynthWin") then
        GUI:Win_CloseByID("MySynthWin")
    end

    local sw = SL:GetMetaValue("SCREEN_WIDTH")
    local sh = SL:GetMetaValue("SCREEN_HEIGHT")
    local win = GUI:Win_Create("MySynthWin", 0, 0, sw, sh, false, false, true, true)
    MySynthPanel._win = win

    local bg = GUI:Image_Create(win, "Img_bg", sw / 2, sh / 2, "res/public/1900000600.png")
    GUI:setAnchorPoint(bg, 0.5, 0.5)
    GUI:Win_SetDrag(win, bg)

    GUI:ItemShow_Create(bg, "Item_target", 180, 200, {
        index     = targetItemIdx,
        count     = 1,
        look      = true,
        bgVisible = true,
    })

    MySynthPanel._txtInfo = GUI:Text_Create(bg, "Txt_info", 180, 135, 16, "#FFFF00", "")
    GUI:setAnchorPoint(MySynthPanel._txtInfo, 0.5, 0.5)

    local btnDo = GUI:Button_Create(bg, "Btn_synth", 180, 75, "res/public/1900000611.png")
    GUI:setAnchorPoint(btnDo, 0.5, 0.5)
    GUI:Button_setTitleText(btnDo, "立即合成")
    GUI:addOnClickEvent(btnDo, function()
        SL:SendLuaNetMsg(2002, targetItemIdx, 0, 0, "")
    end)

    local btnClose = GUI:Button_Create(bg, "Btn_close", 340, 280, "res/public/1900000510.png")
    GUI:addOnClickEvent(btnClose, function()
        GUI:Win_CloseByID("MySynthWin")
    end)

    -- 注册事件并在关闭时清理（注意背包事件引擎拼写为 CAHNGE）
    SL:RegisterLUAEvent(LUA_EVENT_MONEYCHANGE, "MySynth_money", MySynthPanel.refresh)
    SL:RegisterLUAEvent(LUA_EVENT_BAG_ITEM_CAHNGE, "MySynth_bag", MySynthPanel.refresh)
    SL:RegisterLUAEvent(LUA_EVENT_CLOSEWIN, "MySynth_close", function(id)
        if id == "MySynthWin" then MySynthPanel.onClose() end
    end)

    MySynthPanel.refresh()
end

function MySynthPanel.refresh()
    if not MySynthPanel._txtInfo then return end
    local yb  = SL:GetMetaValue("MONEY", 2) or 0
    local mat = SL:GetMetaValue("ITEM_COUNT", "金刚石") or 0
    GUI:Text_setString(MySynthPanel._txtInfo, string.format("元宝:%d/500  金刚石:%d/5", yb, mat))
end

function MySynthPanel.onClose()
    SL:UnRegisterLUAEvent(LUA_EVENT_MONEYCHANGE, "MySynth_money")
    SL:UnRegisterLUAEvent(LUA_EVENT_BAG_ITEM_CAHNGE, "MySynth_bag")
    SL:UnRegisterLUAEvent(LUA_EVENT_CLOSEWIN, "MySynth_close")
    MySynthPanel._win     = nil
    MySynthPanel._txtInfo = nil
end
