# 996 引擎目录架构、配置表总览与 M2 热重载

## 1. 服务端目录结构 (`Mir200\`)

服务端脚本编码统一为 **GB2312 / GBK**。

```text
Mir200\
├── !Setup.txt                 # M2 核心参数配置
├── SkillConfig.conf           # M2 技能设置
├── GlobalVal.ini              # 全局持久变量存储 (G0-G499 / A0-A499)
├── map\                       # 服务端地图文件 (.map)
├── Notice\                    # 登录公告 (Notice.txt / linenotice.txt)
└── Envir\                     # 脚本与配置核心根目录 (Lua include 相对此目录)
    ├── Data\                  # 全量 Excel 配置表 (cfg_*.xls)
    ├── MapQuest_def\          # QManage.lua / QManage.txt (开服/登录/定时器) 及地图触发脚本
    ├── Market_Def\            # QFunction-0.lua / QFunction-0.txt (全局触发) 及所有 NPC 脚本
    ├── Market_Prices\         # NPC 商店价格缓存
    ├── Market_Saved\          # NPC 商店保存的买卖物品 (由 cfg_npclist.SavePrc 控制)
    ├── Market_Upg\            # 沙巴克武器升级数据
    ├── MonItems\              # TXT 怪物爆率文件 (<怪物名>.txt，ANSI/GBK)
    ├── MonIcons\ / NpcIcons\  # 怪物/NPC 顶戴花翎配置
    ├── Npc_def\               # 沙巴克城门等特殊 NPC 脚本
    ├── QuestDiary\            # 公共脚本库 (#CALL 与 include 公共模块存放处)
    ├── Robot_def\             # 机器人定时脚本 (RobotManage.txt / AutoRunRobot.txt)
    ├── UserData\              # 毒药武器等配置
    ├── MapInfo.txt            # 地图注册与地图参数配置
    ├── MapEvent.txt           # 地图坐标事件触发
    ├── MiniMap.txt            # 小地图映射
    ├── Robot.txt              # 机器人注册表
    ├── Adminlist.txt          # GM 权限名单
    ├── DummyNameList.txt      # 假人名字库
    └── MonDropLimitList.txt   # 怪物爆率上限控制
```

---

## 2. 客户端目录结构 (`dev\`，新框架 5.40.1+)

客户端脚本编码统一为 **UTF-8**，文件名**区分大小写**。`dev\` 优先覆盖官方 `cache\`，未修改的官方资源无需复制。

```text
dev\
├── GUILayout\
│   ├── GUIUtil.lua            # 客户端进游戏自动执行入口 (注册全局网络消息/事件/Require)
│   └── <CustomModule>.lua     # 自定义界面逻辑 (使用 SL: / GUI: 接口)
├── GUIExport\                 # Ctrl+F9 内置编辑器导出的纯布局 Lua 文件
├── scripts\
│   └── game_config\           # 从服务端 Data\ 导出的前端 Lua 配置表 (cfg_*.lua)
├── res\
│   ├── item\ & item\item_big\ # 背包图标 (大背包 60x60)
│   ├── item_ground\           # 地面掉落图标
│   ├── buff_icon\             # Buff 图标
│   ├── skill_icon\            # 技能图标 (skill_icon / skill_icon_a / skill_icon_c)
│   ├── private\ & public\     # 自定义/通用 UI 素材
│   └── MonImg\                # 怪物头像
├── anim\                      # 模型与特效 (player/monster/npc/weapon/wings/effect/shield...)
├── scene\                     # 地图资源 (map/Mmap/Tilesc/smtiles/SmObjectsc)
└── mp3\                       # 音乐音效 (由 cfg_sound / cfg_model_info.Sound 引用)
```

**客户端开发热键**：`Ctrl+F9` 新框架界面编辑器、`Ctrl+F2` 节点调试、`Ctrl+F4` 模型特效预览、`Ctrl+F6` 配置表预览、`Ctrl+F11` TXT 界面编辑器、`Shift+Esc` 重启游戏。

---

## 3. 55 张官方配置表分类索引 (`Mir200\Envir\Data\`)

| 领域 | 配置表 |
|---|---|
| **装备与道具** | `cfg_equip`（装备）、`cfg_item`（道具/货币）、`cfg_att_score`（属性）、`cfg_custpro_caption`（自定义属性标题）、`cfg_suit`（旧套装）、`cfg_suitex`（新套装）、`cfg_goodattset`（小极品）、`cfg_luck`（幸运强化）、`cfg_weaponlv`（沙巴克炼制）、`cfg_box`（宝箱） |
| **回收与经济** | `cfg_reclaim`（回收道具）、`cfg_sell_type`（回收分类标题）、`cfg_pick_set`（拾取/回收类别）、`cfg_store`（商城）、`cfg_auction_type`（拍卖行） |
| **怪物与掉落** | `cfg_monster`（怪物）、`cfg_mongen`（刷怪）、`cfg_monitems`（+`1~5` 分表，掉落）、`cfg_monattack`（自定义怪物 AI 技能）、`cfg_monster_intro`（打宝界面展示）、`cfg_dropset`（掉落组冷却） |
| **地图与 NPC/任务** | `cfg_mapinfo`（传送门）、`cfg_startpoint`（安全区）、`cfg_mapbginfo`（动态背景特效）、`cfg_npclist`（NPC）、`cfg_newtask`（新任务主表） |
| **技能与状态** | `cfg_magic`（技能）、`cfg_magiccustom`（自定义技能）、`cfg_magicinfo`（技能动作）、`cfg_skill_present`（技能特效）、`cfg_buff`（状态 Buff） |
| **角色与外围** | `cfg_level`（等级经验）、`cfg_customjob`（多职业）、`cfg_yxjiadian`（加点）、`cfg_guildlevel` / `cfg_guildpractice`（行会）、`cfg_petlevel`（宠物）、`cfg_slavelvupatts`（召唤物）、`cfg_globalset`（结婚）、`cfg_kuafuval`（跨服同步变量） |
| **表现与系统** | `cfg_model_info`（模型）、`cfg_colour_style` / `cfg_colour_style_win32`（手机/PC 颜色字号）、`cfg_damage_number`（飘字）、`cfg_sound`（音效）、`cfg_chat_face`（表情）、`cfg_loginAnim`（创角特效）、`cfg_mail`（系统邮件）、`cfg_vui_redpoint`（红点）、`cfg_tipicon`（气泡）、`cfg_MsgHint`（提示字符串）、`cfg_ProhibitedWords`（违禁字）、`cfg_AntiRobotQuestion`（防脱机答题）、`cfg_hotkey`（热键）、`cfg_setup`（游戏设置）、`cfg_purity_color`（矿石纯度色） |

---

## 4. M2 关键设置与热重载速查

### 常用热重载 GM 命令（无需重启 M2）
| 命令 | 生效范围 |
|---|---|
| `@ReloadNpc` | 重载所有 NPC 脚本及 `QFunction-0` |
| `@ReloadMonItems` | 重载怪物爆率（`cfg_monitems` 或 `Envir\MonItems\`） |
| `@ReloadItemSQL` | 重载物品与装备表（`cfg_item`、`cfg_equip`） |
| `@ReloadMonsterSQL` | 重载怪物表（`cfg_monster`） |
| `@ReloadMagicSQL` | 重载技能表（注意：`cfg_magic.SkillFormula` 改动需重启 M2） |
| `@ReloadDiary` | 重载 `QuestDiary` 公共脚本 |
| `@ReloadAdmin` | 重载 `Adminlist.txt` |
| `@ReloadLineNotice` | 重载滚动公告 |
| `@ReloadGuildAll` | 重载所有行会 |

### 必须重启 M2 或注意的开关
- **需重启 M2**：修改 `cfg_magic.SkillFormula`、玩家视野范围、新增底层地图文件等。
- **推荐开启的安全开关**：`M2 -> 选项 -> 功能设置 -> 其他设置 -> 启用脚本变量检测`（防封包篡改）。
- **合并 QF/QM 开关**：`M2 -> 功能设置 -> 其他设置 -> lua设置`（可将 Robot 与 QM 触发合并到 QF）。
- **红点变量推送**：需在 `M2 -> 功能设置 -> 其他设置 -> 前端变量推送 / 红点配置` 注册，配合 `sendredvartoclient(actor)` 即时刷新。
- **安全区配置**：M2 界面上的安全区已废弃，**一律在 `cfg_startpoint.xls` 配置**。
