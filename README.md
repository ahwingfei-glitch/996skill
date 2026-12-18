# 996skill — 996 传奇引擎 GM 技术助理技能包

面向 **996 传奇引擎（服务端 Lua 5.3 / TXT 脚本、全量 Excel 配置表、客户端新框架 5.40.1+）** 的 AI Agent Skill，系统化沉淀自 646 份官方 ShowDoc 文档，旨在成为 GM 与传奇脚本开发者的可靠技术助理。

## 核心能力

- **怪物与爆率配置**：`cfg_monster`、`cfg_mongen`、`cfg_monitems`（含分表/分组规则）以及 `MonItems/*.txt`（`#CHILD`、`RANDOM`、`#CALL`、精准爆率）。
- **装备与道具体系**：`cfg_equip`、`cfg_item`、`cfg_att_score`、`cfg_suitex`、`cfg_goodattset`（小极品）、`cfg_reclaim`（回收）、`cfg_store`（商城）及 0–55 装备部位与属性 API。
- **NPC 脚本与交互界面**：Lua NPC（`main` / `say` / SUI 标签 / 商店）、HUD 按钮、OK 框、以及客户端新框架 `GUILayout` + `SL:SendLuaNetMsg` ↔ `handlerequest` 双端联动。
- **任务与地图/副本开放**：`cfg_newtask` 任务全生命周期开发、`MapInfo.txt` 参数、`cfg_mapinfo` 传送门、`cfg_startpoint` 安全区、动态镜像副本（`addmirrormap`）。
- **底层机制与防坑指南**：GBK/UTF-8 编码规范、变量持久化周期（`U/B/T/J/Z/N/S/G/A/I/HUMAN/GLOBAL`）、定时器与机器人脚本、Buff（`10000+`）、邮件、红点、跨服与 M2 热重载。

## 996 引擎前后端与配置协作全景

```mermaid
flowchart LR
    subgraph Excel["配置表中心 (Mir200\\Envir\\Data)"]
        T1["cfg_monster / cfg_mongen / cfg_monitems"]
        T2["cfg_equip / cfg_item / cfg_att_score / cfg_suitex"]
        T3["cfg_npclist / cfg_newtask / cfg_mapinfo / cfg_startpoint"]
        T4["cfg_buff / cfg_magic / cfg_store / cfg_reclaim"]
    end

    subgraph Server["服务端 Mir200 (Lua 5.3 / TXT, GBK编码)"]
        QM["MapQuest_Def\\QManage.lua<br/>startup / login / ontimer"]
        QF["Market_Def\\QFunction-0.lua<br/>killmon / stdmodefunc / handlerequest"]
        NPC["Market_Def\\*.lua<br/>main / say / link=@func"]
        MI["MonItems\\*.txt & MapInfo.txt"]
    end

    subgraph Client["客户端 dev (新框架 5.40.1+, UTF-8编码)"]
        CFG["scripts\\game_config\\*.lua<br/>前端导表"]
        GUI["GUILayout\\GUIUtil.lua & *.lua<br/>SL / GUI / GUIExport"]
        RES["res\\ & scene\\ & anim\\"]
    end

    Excel -->|M2 热重载| Server
    Excel -->|导表工具| CFG
    NPC -->|say SUI / sendluamsg| GUI
    GUI -->|SL:SendLuaNetMsg| QF
    CFG --> GUI
    RES --> GUI
```

## 目录结构

```text
996skill/
├── SKILL.md                           # 技能主入口（YAML 元数据、铁律、SOP、按需索引）
├── README.md                          # 项目说明与安装指南
├── references/                        # 分主题深度技术手册（Progressive Disclosure）
│   ├── architecture-and-tables.md     # 前后端目录、全量55张表索引、M2设置与热重载
│   ├── m2-setup-and-hybrid.md         # !Setup.txt 参数速查、TXT+Lua混合架构与批量改表规范
│   ├── monster-and-drops.md           # 怪物表、刷怪表、表格/TXT爆率与怪物 Lua API
│   ├── equipment-and-items.md         # 装备/道具/属性/套装/小极品/回收/商城与物品 API
│   ├── npc-and-ui.md                  # NPC 表、Lua NPC/商店、SUI、客户端 GUILayout 联动
│   ├── quest-and-maps.md              # 新任务系统、地图参数、传送门、安全区与镜像副本
│   └── lua-api-and-variables.md       # 触发器、定时器、变量周期表、Buff/邮件/红点/跨服/GM命令
├── scripts/                           # 可执行辅助工具
│   └── xls_tool.py                    # cfg_*.xls 结构解析、搜索、红线校验与自动备份改表工具
└── examples/                          # 开箱即用的脚本与配置模板
    ├── npc_teleporter_and_shop.lua    # 地图传送 + 商店 NPC 完整 Lua 模板
    ├── quest_kill_monster.lua         # 击杀怪物任务完整前后端流程模板
    ├── custom_panel_cs_pair.lua       # 服务端 handlerequest + 客户端 GUILayout 双端模板
    ├── drop_table_examples.txt        # TXT 爆率（#CHILD/#CALL/精准爆率）与表格行示例
    └── gm_tables_cheatsheet.md        # 高频 cfg_*.xls 配置表字段速查与行模板
```

## 安装与使用

### 方式一：工作空间安装（推荐团队共享）
将本仓库克隆到你的项目 `.agents/skills/` 目录下：

```bash
git clone https://github.com/ahwingfei-glitch/996skill.git .agents/skills/996skill
```

### 方式二：全局安装（本机所有项目可用）
将本仓库克隆到全局配置目录：

```bash
git clone https://github.com/ahwingfei-glitch/996skill.git ~/.gemini/config/skills/996skill
```

安装后，直接向 AI 提问即可自动触发，例如：
- “帮我新增一个世界 BOSS「赤月魔尊」，刷在赤月巢穴，按死亡后 60 分钟刷新，并配置 1/5 概率掉圣战套装之一。”
- “帮我写一个 Lua 传送 NPC，检查等级 ≥ 50 且消耗 1000 元宝，传进自定义镜像副本并刷 10 只怪。”
- “帮我创建一个双击后给 30 分钟双倍爆率 Buff 的消耗品，并给出 `cfg_item`、`cfg_buff` 和 `QFunction-0.lua` 代码。”
