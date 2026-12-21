# 灯火哨站 · 余烬 1.0.0

你需要在七天内守住灯塔。潜入地下采矿，将矿物运回塔底升级装备，在敌袭前返回穹顶。每晚的最后一场战斗会迎来一名大罪首领。

## GitHub 源码版

仓库不含 Engine 和 Windows 目录。请使用 Godot 4.8 标准版导入 Game/project.godot，按 F5 运行。也可以把编辑器放到 Engine/Godot.exe 后使用下方脚本。

## 在 Windows 上运行完整发行包

1. 把压缩包完整解压到可写文件夹，保留 `Game` 和 `Engine` 目录。
2. 双击根目录的 **`Run.cmd`**。它用随包附带的 Godot 4.8 直接运行源码，无需安装编辑器、Python 或 .NET SDK。
3. 第一次运行时输入名字，确认后选择外观，按回车完成。进入主菜单后用左右键选择起始配件，按空格启程。
4. 如果想直接检查战斗，主菜单按 **F4**，选择「怪物演练」「波次挑战」或「七罪挑战」。按 F4 返回演练菜单，Esc 回到主菜单。

建议使用 Windows 10 或 11 的 64 位版本、键盘和鼠标。项目使用 Godot 的兼容渲染器。按 F1 查看操作，F2 调整音量、字体和漫画闪光，F3 开关首日引导。更多玩法见 [游玩说明](游玩说明.txt)。

## 打开源码并调试

- 双击 **`Editor.cmd`**，等待首次资源导入结束，在 Godot 中按 **F5** 运行整个项目，按 **F8** 停止。
- 使用自己的 Godot 4.8 标准版时，在项目管理器选择「导入」，选中 [Game/project.godot](Game/project.godot)，打开后按 F5。
- 主场景是 [Game/start.tscn](Game/start.tscn)。它实例化 `outpost.tscn` 并开启角色创建。选中其他场景按 F6 只会运行当前场景，可能跳过取名和开场。
- 修改脚本后保存并重新运行即可。源码版和 Windows 成品版各自读取本地记录，便于独立测试。

如果系统限制双击命令脚本，可以在 README 所在目录打开 PowerShell，任选一条命令。

~~~powershell
# 直接运行项目
.\Engine\Godot.exe --path .\Game

# 打开编辑器
.\Engine\Godot.exe --editor --path .\Game
~~~

## 目录与代码入口

| 路径 | 内容 |
| --- | --- |
| [Game/outpost.gd](Game/outpost.gd) | 场景初始化、输入、采矿与守塔的状态切换 |
| [Game/mine.gd](Game/mine.gd)、[Game/ore.gd](Game/ore.gd)、[Game/vault.gd](Game/vault.gd) | 地层生成、矿物物理、异界洞穴 |
| [Game/balance.gd](Game/balance.gd)、[Game/siege.gd](Game/siege.gd) | 波次编排、激光炮、命中与伤害 |
| [Game/roster.gd](Game/roster.gd)、[Game/attacks.gd](Game/attacks.gd)、[Game/ordnance.gd](Game/ordnance.gd) | 怪物行为、招式、弹道与特效 |
| [Game/sins.gd](Game/sins.gd)、[Game/sin_art.gd](Game/sin_art.gd) | 七罪首领的阶段、攻击与演出 |
| [Game/gadgets.gd](Game/gadgets.gd)、[Game/workshop.gd](Game/workshop.gd) | 配件选择、升级与修复 |
| [Game/dream.gd](Game/dream.gd)、[Game/folio.gd](Game/folio.gd)、[Game/soundscape.gd](Game/soundscape.gd) | 剧情、漫画与音频 |
| `Game/art`、`Game/audio`、`Game/music`、`Game/score`、`Game/echo` | 游戏运行所需的图像和声音 |
| `Engine/Godot.exe` | 随包提供的 Godot 4.8 标准版，Windows x64 |
| [Windows/Launch.cs](Windows/Launch.cs)、`Windows/Lamplight.ico` | 成品版启动器源码和图标，仅供参考。运行本工程无需编译启动器 |

## 可选的自动检查

在 README 所在目录打开 PowerShell。以下命令会等待检查完成并显示结果。加上 `--quit-after` 可在断言中断后退出。检查日志中应有对应的通过信息，且没有 `SCRIPT ERROR`。

~~~powershell
.\Engine\Godot.exe --headless --path .\Game --script res://release_test.gd --quit-after 350 -- --test 2>&1 | Out-Host
.\Engine\Godot.exe --headless --path .\Game --script res://roster_test.gd --quit-after 350 -- --test --practice 2>&1 | Out-Host
~~~

第一项覆盖 468 组攻击检查，第二项覆盖 67 种怪物。把第一条命令里的脚本名换成 `brain_test.gd`、`boss_test.gd` 或 `waves_test.gd`，可以分别检查克苏鲁之脑、七罪和两个世界的波次。

## 常见问题

- 找不到项目时，检查是否已完整解压，以及 `Game/project.godot` 是否存在。脚本与两个目录要保持原有相对位置。
- 导入后运行时，Godot 可能对 `art/lamplight.png` 显示直接读取图片的导出提示。已验证本地启动正常。正式版通过自定义打包流程保留原始资源，直接使用 Godot 默认导出设置的结果未经验证。
- 本项目保存角色、设置、引导和剧情进度，退出后无法接续当前战局。源码版在编辑器的「项目」菜单中可打开用户数据目录。游玩说明中的 `LamplightOutpost/Playtest` 路径仅用于成品版。

## 素材与许可

这是非官方课程项目。第三方游戏素材的权利归各自权利人所有，使用范围见 [素材说明](素材说明.txt)。随附 [Godot 许可及第三方声明](Godot-LICENSE.txt)。


