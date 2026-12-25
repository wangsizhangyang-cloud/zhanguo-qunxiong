# 战国群雄 · 架构示意图（Mermaid）

```mermaid
flowchart TB
    subgraph L1["① 史料层（证 / 推断 / 设）"]
        SRC1["《史记》《左传》《荀子》\n《商君书》《墨子》《战国策》"]
        SRC2["原始数据 CSV / JSON\n（兵将战三库）"]
    end

    subgraph L2["② 数据导出（资料库）"]
        EXP["_tools/export_godot_data.mjs\ndata/*.json（87 省 / 190 武将 / 18 兵种）"]
        CODEX["战国图鉴/兵种.html\n六维雷达图鉴（资料库站点）"]
    end

    subgraph L3["③ Godot 游戏系统"]
        SC["Statecraft\n内政 / 法律 / 政策\n外交承诺链 / 信誉"]
        FT["FocusTree\n国策树 16 节点\n诸子百家门槛 / 招揽游士"]
        WAR["Warfare\n军团 / 围城进度 / 强攻\n类克制 / 特色独占"]
        MV["MapView\n87 省地图 / 缩放平移\n悬停 tooltip"]
        SND["Sounds\n编钟/战鼓/鐃/埙/瑟/柝\n国风战曲 BGM"]
    end

    subgraph L4["④ 自动化测试（25 个无头回归）"]
        T1["test_focus / test_school\n国策与学派门槛"]
        T2["test_warfare / test_campaign\n战斗与围城"]
        T3["test_save / test_soak\n存档与 40 回合浸泡"]
        T4["test_map_input\n真实输入管线（GUI 路由）"]
    end

    subgraph L5["⑤ 部署"]
        CF["Cloudflare Worker\nworkers.dev"]
        GH["GitHub Pages 镜像\n+ 离线 exe 包"]
    end

    SRC1 --> SRC2 --> EXP
    EXP --> CODEX
    EXP --> SC & FT & WAR & MV
    SC --> FT
    SC --> WAR
    FT -->|"focus_mods"| SC
    SC & FT & WAR --> T1 & T2 & T3
    MV --> T4
    T1 & T2 & T3 & T4 -->|"ALL GREEN"| CF & GH
```
