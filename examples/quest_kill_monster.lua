-- =========================================================================
-- 996引擎 服务端 Lua 新任务系统完整示例（击杀怪物任务）
-- 1) cfg_newtask.xls 新增一行：
--    ID=101 | TaskTitle=除暴安良 | Pickinfo=前往盟重击杀白野猪
--    Haveinfo=击杀白野猪进度：%s / %s | Completeinfo=点击领取奖励！ | order=1
-- 2) 持久化变量规划：
--    U101 = 任务状态 (0=未接, 1=进行中, 2=可领奖, 3=已完成)
--    U102 = 当前击杀数量
-- 3) 以下代码可拆分放入 QuestDiary/task_101.lua 并在 QFunction-0.lua 中 include
-- 编码：GB2312 / GBK
-- =========================================================================

local TASK_ID      = 101
local TARGET_MON   = "白野猪"
local TARGET_COUNT = 10
local VAR_STATE    = "U101"
local VAR_COUNT    = "U102"
local FARM_MAP     = "d507"
local FARM_X, FARM_Y = 100, 100

-- 接取任务（可在 login 或 NPC 脚本中调用）
function accept_task_101(actor)
    if getplaydef(actor, VAR_STATE) ~= 0 then return end
    setplaydef(actor, VAR_STATE, 1)
    setplaydef(actor, VAR_COUNT, 0)
    newpicktask(actor, TASK_ID, 0, TARGET_COUNT)
    tasktopshow(actor, TASK_ID)
end

-- 登录恢复任务栏显示（放入 QManage.lua 的 login 中调用）
function restore_task_101_on_login(actor)
    local state = getplaydef(actor, VAR_STATE)
    local cur   = getplaydef(actor, VAR_COUNT)
    if state == 1 then
        newpicktask(actor, TASK_ID, cur, TARGET_COUNT)
    elseif state == 2 then
        newpicktask(actor, TASK_ID, TARGET_COUNT, TARGET_COUNT)
        newcompletetask(actor, TASK_ID)
    end
end

-- 击杀怪物推进度（放入 QFunction-0.lua 的 killmon 触发）
function killmon(actor, mon, killerType, killer, monName, mapID)
    if getplaydef(actor, VAR_STATE) ~= 1 then return end
    if monName ~= TARGET_MON then return end

    local cur = getplaydef(actor, VAR_COUNT) + 1
    if cur > TARGET_COUNT then cur = TARGET_COUNT end
    setplaydef(actor, VAR_COUNT, cur)
    newchangetask(actor, TASK_ID, cur, TARGET_COUNT)

    if cur >= TARGET_COUNT then
        setplaydef(actor, VAR_STATE, 2)
        newcompletetask(actor, TASK_ID)
        sendmsg(actor, 1, '{"Msg":"任务【除暴安良】已完成，点击任务栏领奖！","FColor":250,"BColor":0,"Type":9}')
    end
end

-- 点击任务栏处理（放入 QFunction-0.lua 的 clicknewtask 触发）
function clicknewtask(actor, taskID)
    if tonumber(taskID) ~= TASK_ID then return end
    local state = getplaydef(actor, VAR_STATE)

    if state == 1 then
        -- 进行中：传送打怪并自动挂机
        mapmove(actor, FARM_MAP, FARM_X, FARM_Y, 3)
        startautoattack(actor)
    elseif state == 2 then
        -- 可领奖：检查背包空格 -> 防重标记 -> 发奖 -> 删除任务栏
        if getbagblank(actor) < 2 then
            sendmsg(actor, 1, '{"Msg":"背包空格不足2格，请先清理！","FColor":249,"BColor":0,"Type":9}')
            return
        end
        setplaydef(actor, VAR_STATE, 3)
        gives(actor, "圣战戒指#1#0&金币#50000", "任务101奖励")
        newdeletetask(actor, TASK_ID)
        sendmsg(actor, 1, '{"Msg":"恭喜完成【除暴安良】，获得圣战戒指与5万金币！","FColor":250,"BColor":0,"Type":9}')
    end
end
