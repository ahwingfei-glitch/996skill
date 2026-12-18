-- =========================================================================
-- 996引擎 服务端 Lua NPC 示例：高级地图传送 + 个人镜像副本
-- 文件路径：Mir200\Envir\Market_Def\盟重\高级传送员.lua
-- 文件编码：GB2312 / GBK（切勿使用 UTF-8 保存到服务端！）
-- cfg_npclist.xls 配置：sScript = 盟重/高级传送员
-- =========================================================================

local MAP_CFG = {
    boss_map = {
        name    = "赤月魔穴",
        mapId   = "d507",
        x       = 100,
        y       = 100,
        needLv  = 50,
        costId  = 2,     -- 2 = 元宝 (以本服 cfg_item 为准)
        costNum = 1000,
    },
    solo_fb = {
        name    = "个人试炼秘境",
        baseMap = "d507",
        x       = 50,
        y       = 50,
        needLv  = 45,
        costId  = 1,     -- 1 = 金币
        costNum = 50000,
        timeSec = 1800,  -- 30分钟
        monName = "白野猪",
        monCnt  = 10,
    },
}

local function tip(actor, text, color)
    local msg = string.format('{"Msg":"%s","FColor":%d,"BColor":0,"Type":9}', text, color or 249)
    sendmsg(actor, 1, msg)
end

-- NPC 对话入口（固定函数名 main）
function main(actor)
    local lv   = getbaseinfo(actor, 6)
    local gold = querymoney(actor, 1)
    local yb   = querymoney(actor, 2)

    local ui = [[
        <Img|x=0|y=0|width=520|height=340|img=public/bg_npc_01.png|bg=1|move=1|reset=1>
        <Button|x=490|y=10|nimg=public/1900000510.png|pimg=public/1900000511.png|link=@exit>
        <Text|x=185|y=24|size=20|color=250|text=高级地图传送员>
        <RText|x=36|y=70|size=16|color=255|text=当前等级：<]] .. lv .. [[/FCOLOR=251>   金币：<]] .. gold .. [[/FCOLOR=250>   元宝：<]] .. yb .. [[/FCOLOR=253>>
        <RText|x=36|y=115|size=16|color=255|text=1. 【赤月魔穴】需要 50 级 + 1000 元宝（公共BOSS地图）>
        <Button|x=360|y=108|nimg=public/1900000611.png|size=16|color=255|text=进入赤月|link=@enter_public_map,boss_map>
        <RText|x=36|y=175|size=16|color=255|text=2. 【个人试炼秘境】需要 45 级 + 5万金币（30分钟镜像副本）>
        <Button|x=360|y=168|nimg=public/1900000611.png|size=16|color=255|text=开启副本|link=@enter_solo_fb>
    ]]
    say(actor, ui)
end

-- 进入公共地图（函数名必须全小写）
function enter_public_map(actor, key)
    local cfg = MAP_CFG[key]
    if not cfg then return end

    if getbaseinfo(actor, 6) < cfg.needLv then
        tip(actor, "等级不足 " .. cfg.needLv .. " 级！")
        return
    end
    if querymoney(actor, cfg.costId) < cfg.costNum then
        tip(actor, "货币不足，需要 " .. cfg.costNum .. "！")
        return
    end

    -- 必须先扣费并校验返回值，再传送
    if not changemoney(actor, cfg.costId, "-", cfg.costNum, "传送" .. cfg.name, true) then
        tip(actor, "扣费失败，请重试！")
        return
    end

    mapmove(actor, cfg.mapId, cfg.x, cfg.y, 2)
    tip(actor, "已进入【" .. cfg.name .. "】！", 250)
    close(actor)
end

-- 开启个人镜像副本
function enter_solo_fb(actor)
    local cfg = MAP_CFG.solo_fb
    if getbaseinfo(actor, 6) < cfg.needLv then
        tip(actor, "等级不足 " .. cfg.needLv .. " 级！")
        return
    end
    if querymoney(actor, cfg.costId) < cfg.costNum then
        tip(actor, "金币不足 " .. cfg.costNum .. "！")
        return
    end
    if not changemoney(actor, cfg.costId, "-", cfg.costNum, "开启" .. cfg.name, true) then
        return
    end

    -- 用玩家 UserID 生成唯一镜像地图号
    local copyId = "solo_fb_" .. tostring(getbaseinfo(actor, 2))
    if checkmirrormap(copyId) then
        delmirrormap(copyId)
    end
    -- 注意：baseMap 必须是基础地图，不能是镜像地图
    addmirrormap(cfg.baseMap, copyId, cfg.name, cfg.timeSec, "3", 0, 330, 330)
    mapmove(actor, copyId, cfg.x, cfg.y, 2)
    genmon(copyId, cfg.x + 5, cfg.y + 5, cfg.monName, 8, cfg.monCnt, 255)

    tip(actor, "个人副本已开启，限时 30 分钟！", 250)
    close(actor)
end
