# 音频素材来源与授权（assets/audio）

全部素材来自 **Pixabay**（Pixabay Content License：可商用、可修改、无需署名）。
下载后经 ffmpeg 处理：裁剪、峰值/响度归一（SFX -3dBFS 峰值；BGM loudnorm -16 LUFS）、
BGM 尾首交叉淡化（acrossfade 4–5s）做成无缝循环、128kbps 立体声 MP3（SFX 单声道 160k）。
处理日期：2026-12-22。原始下载文件与处理脚本见工作区外暂存（本目录只存成品）。

## BGM（ Pixabay Music ）

| 文件 | 原曲 | 作者 | 页面 ID |
|---|---|---|---|
| bgm_warStates.mp3 | 出征 (The March) | shanghaistoneman | 388728 |
| bgm_menu.mp3 | Chinese Dynasty | Roman_Sol | 449721 |
| bgm_siege.mp3 | Desolate Chinese Epic Ambient | XunLang_Studio | 529515 |
| bgm_victory.mp3 | 从军行 (Enlist) | shanghaistoneman | 273067 |

## SFX（ Pixabay Sound Effects ）

| 文件 | 原素材 | 作者 | 页面 ID | 用法（证/推断/设） |
|---|---|---|---|---|
| bell_end_turn.mp3 | Bianzhong bell sound effect | PROFESSIONALSFX | 526859 | 编钟·回合（乐器=证）|
| bell_alert.mp3 | 同上，升调 ×1.22 | PROFESSIONALSFX | 526859 | 编钟·警报（设）|
| drum_attack.mp3 | Taiko Drum | SoundReality | 367656 | 战鼓·进攻（设）|
| drum_siege.mp3 | War Drum Loop | freesound_community | 103870 | 战鼓·围城（设）|
| drum_lose.mp3 | Hit Drum | SoundReality | 652192 | 低沉鼓·战败（设）|
| nao_move.mp3 | gong-014 | freesound_community | 69323 | 鐃·行军（设）|
| nao_win.mp3 | Gong Boom | SoundReality | 644160 | 鐃·克城（设）|
| tuo_click.mp3 | UI Click Wooden | Chisper | 634791 | 柝·点击（设）|
| tuo_select.mp3 | Woodblock Sample 2 | 48442864 | 320883 | 柝·选中（设）|
| xun_recruit.mp3 | ocarina 1 | freesound_community | 39537 | 埙·征兵（埙音色=证，此采样为埙的同类陶制吹奏 ocarina，推断贴合）|
| xun_build.mp3 | Ocarina (C) | freesound_community | 83818 | 埙·内政（推断）|
| qin_diplomacy.mp3 | kayageum1_C3 | freesound_community | 91074 | 瑟·外交（瑟=古筝/伽倻琴类拨弦，推断贴合）|
| qin_focus.mp3 | 同上，升调 ×1.15 | freesound_community | 91074 | 瑟·聚焦（设）|

## 代码接线

`scripts/sounds.gd` 的 `SFX` / `MUSIC` 字典；换曲调用 `Sounds.play_music("menu" | "siege" | "victory")`，
默认 `Sounds.play_music()` = 主战曲（主地图循环）。

## 备用素材（未入包，避免撑大 pck）

- Suzhou Drum China（44.7s 鼓乐段落，freesound_community，32517）
- guzheng solo（85s 古筝旋律，freesound_community，22676）
- 石壕吏（Press-gang）shanghaistoneman 286286（3:31）
- Lovely Chinese Guzheng Bowed（11min，太长，弃）
