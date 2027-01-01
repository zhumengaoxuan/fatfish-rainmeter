<div align="center">

<a href="https://zhumengaoxuan.github.io/fatfish-rainmeter/">
  <img src="https://raw.githubusercontent.com/zhumengaoxuan/fatfish-rainmeter/gh-pages/assets/banner.svg" alt="FatFishNote 肥鱼便签" width="100%" />
</a>

<br />

[![Release](https://img.shields.io/github/v/release/zhumengaoxuan/fatfish-rainmeter?label=Release&color=f5c97b&style=flat-square)](https://github.com/zhumengaoxuan/fatfish-rainmeter/releases/latest)
[![Rainmeter](https://img.shields.io/badge/Rainmeter-5.0%2B-74a6f8?style=flat-square)](https://www.rainmeter.net/)
[![Platform](https://img.shields.io/badge/Windows-10%20%2F%2011-5ec4a8?style=flat-square)](#安装)
[![Code License](https://img.shields.io/badge/Code-PolyForm%20NC%201.0-b396f5?style=flat-square)](LICENSE)
[![Stickers License](https://img.shields.io/badge/Stickers-MIT-5ec4a8?style=flat-square)](@Resources/img/NOTICE.txt)

<p>
  <strong>一张贴在桌面上的星夜玻璃便签板</strong><br />
  按日期分列 · 随手记 · 自动生成周期任务 · 常驻区与收藏库 · 全部本地纯文本
</p>

<p>
  <a href="https://zhumengaoxuan.github.io/fatfish-rainmeter/"><strong>🌐 在线交互展示页</strong></a>
  &nbsp;·&nbsp;
  <a href="https://github.com/zhumengaoxuan/fatfish-rainmeter/releases/download/v1.14/FatFishNote_v1.14.rmskin"><strong>⬇️ 下载 v1.14 (.rmskin)</strong></a>
  &nbsp;·&nbsp;
  <a href="#安装">快速安装</a>
  &nbsp;·&nbsp;
  <a href="#操作速查">操作速查</a>
  &nbsp;·&nbsp;
  <a href="@Resources/AI接口.md">AI 接口</a>
  &nbsp;·&nbsp;
  <a href="#版本记录">更新记录</a>
</p>

</div>

---

## ✨ 亮点一览

FatFishNote 是一块常驻桌面的 Rainmeter 便签板：**每一天是一列，便签是列里的卡片**。左侧为**常驻区**，不随日期翻页消失；右上角 **★** 打开**收藏库**，暂不用的便签收进去，需要时再拖出来。除天气与番剧表外不联网、不上传，所有数据均为本地纯文本。

| 能力 | 说明 |
|---|---|
| 📅 **按日期分列 & 折叠日历** | 默认显示三行周视窗（上周 / 本周 / 下周）与发光月份，点按钮/日历/滚轮以 0.42s 滑页展开全月；最多回看 4 天历史，历史页同样支持编辑、拖拽与新建 |
| 🎨 **星夜琥珀 · 四色玻璃主题** | **鼠尾草青绿** `#5EC4A8` · **暮色薰衣草** `#B396F5` · **静谧星海蓝** `#74A6F8` · **琥珀暖茶橙** `#F2B96E`；单击卡片顶部颜色条即刻循环切换 |
| 🧲 **精准拖拽 & 右键复制** | 按目标卡上半插前、下半插后，左键移动、右键复制，支持拖到板外扩展新列 / 新行；常驻区带进度条与原位虚线提示 |
| ⌨️ **全局热键快记** | 任意窗口下按 `Ctrl + Alt + M`（常驻区第一位）或 `Ctrl + Alt + N`（今天列末尾），自动置顶聚焦，回车保存 / Esc 取消 |
| 🖼️ **12 枚卡片插图 / 角标** | 正文非空时为右下角半透明大图（108px），为空时居中不透明（88px）；右键卡片打开同主题色玻璃贴图选择器，支持放入自定义 PNG 一键扫描 |
| 🔄 **自动周期便签** | 支持间隔天数 / 每月第 X 日 / 按月轮换 / 按日轮换四模式；手动改过正文、配色或贴图的自动便签会自动锁定，改规则不会覆盖 |
| 🎆 **37 点 LED 彩蛋 & 丝滑缩放** | 点击 ★ 星标触发 3/5/7/7/7/5/3 点阵脉动，点击空白背景触发三槽位并发 LED 烟花；右下角三条 45° 香槟金斜杠支持 `0.6×–2.5×` 缩放 |
| 📝 **本地纯文本 & AI 接口** | 全部存放在 `@Resources/` 下（GBK 纯文本），随时备份手改；附 [`AI接口.md`](@Resources/AI接口.md) 协议，支持程序通过 `ai_drop.txt` 投递 |

---

## 📦 安装

1. 安装 [Rainmeter 5.0+](https://www.rainmeter.net/)（依赖 `TextEdit` 插件，需 Windows 10 及以上）
2. 前往 [GitHub Releases](https://github.com/zhumengaoxuan/fatfish-rainmeter/releases/latest) 下载 **`FatFishNote_v1.14.rmskin`** 并双击按提示安装
3. 安装完成后便签板自动出现在桌面上：按 `Ctrl + Alt + N` 随手记一条，或从「拖出新便签」框拖出一张卡片

> **手动安装**：把 `FatFishNote` 文件夹放进 `文档\Rainmeter\Skins\`，在 Rainmeter 管理器中加载 `FatFishNote\FatFishNote.ini`。

---

## 🎮 操作速查

### 界面入口

| 区域 | 交互 |
|---|---|
| **★ 星标** | 打开 / 关闭收藏库，并触发 37 点 LED 点阵脉冲 |
| **FatFish便签（标题）** | 单击打开设置页「帮助」页签（悬停变暖金色） |
| **‹ › 翻页按钮** | 并排在日期列左侧，不能翻的方向自动隐藏；可往前多看最多 4 天 |
| **拖出新便签** | 拖出 = 新建便签到落点列；拖入已有便签 = 收进收藏库；**右键此区域 = 打开设置页**；悬停虚线顺时针流动 |
| **左上角日历** | 点击圆形按钮、日历任意处或滚轮上/下滚，平滑切换三周 / 全月视图 |
| **右下角三条香槟金斜杠** | 拖动缩放整块板子（`0.6×–2.5×`，吸附 60 / 75 / 100 / 125 / 150 / 200 / 250%） |

### 便签卡片与热键

| 操作 | 效果 |
|---|---|
| 左键拖拽 / 右键拖拽 | 移动（换日期 / 排序） / 复制副本（可拖到板外扩展新列 / 新行） |
| 拖进左侧常驻区 | 固定，不随日期翻页消失（超出可视行数出现进度条） |
| 双击标题 / 双击正文 | 改名 / 编辑内容 |
| 单击顶部颜色条 | 循环切换配色（青绿 → 紫 → 蓝 → 金橙） |
| 右键单击卡片 | 打开同主题色玻璃贴图选择器（4 档配色、4×3 缩略图、无图、重新扫描） |
| 悬停点右上角 `×` | 删除卡片 |
| `Ctrl + Alt + M` / `Ctrl + Alt + N` | 全局快记：插到常驻区第一位 / 加到今天列末尾 |

> 收藏库点击条目可恢复到今天，拖条目到格子取消收藏，拖进「拖出新便签」或右键可删除（删除记录追加至 `favorites_deleted.txt`）。

### 设置页（四个页签）

右键「拖出新便签」/ 右下三杠，或单击标题「FatFish便签」打开：

- **天气**：输入城市名保存，或点预设城市即时生效（默认北京）
- **自动便签**：周期循环 / 间隔单发 / 日期单发 / 月内循环；左键选中编辑，右键启用 / 停用
- **森空岛**：每日签到开关与「立即检测一次」（需本机配置 `@Resources\skland.local.txt`）
- **帮助**：固定头尾的滚动说明页（手势 / 热键 / 路径 / 最近更新），含「界面悬停提示」开关（默认关闭）

---

## 🔧 进阶与数据文件

所有数据都在 `Skins\FatFishNote\@Resources\` 下，纯文本（GBK），**修改前建议先备份**：

| 文件 | 内容 |
|---|---|
| `notes.txt` | 所有便签（日期、标题、正文、来源、主题、是否固定、插图名） |
| `favorites.txt` / `favorites_deleted.txt` | 收藏库 / 删除回收记录 |
| `autonote.txt` | 自动便签规则 |
| `city.txt` | 天气城市配置 |
| `anime.txt` | 当日番剧缓存 |
| `ai_drop.txt` | 外部程序 / AI 投递入口（协议见 [`@Resources/AI接口.md`](@Resources/AI接口.md)） |

修改完外部文件后可执行 `!CommandMeasure NoteLua "reloadNotes()"` 立即生效。

<details>
<summary><strong>自动便签规则、自定义贴图与番剧便签</strong></summary>

<br />

- **自动便签锁定**：手动改过正文 / 配色 / 贴图的自动便签会自动锁定，改规则重建不会覆盖；贴图面板右上角点「已锁定 · 解锁」可解除。指令接口：
  ```text
  !CommandMeasure NoteLua "autoWrite('modes=monthly;cycle=2;dday=1;dname=交周报;dtext=整理本周进度')"
  !CommandMeasure NoteLua "autoDump()"
  ```
- **加自己的贴图**：把约 160px 透明底 PNG 放进 `@Resources\img\`（建议小写英文/数字/下划线命名）→ 右键 →「扫描贴图」即可加入循环；删除同理。
- **番剧便签**：每天首次刷新抓取 `yuc.wiki` 当季番剧表（最多 4 条，超出显示「等 N 部」），缓存于 `@Resources\anime.txt`。在 `autonote.txt` 加 `anime=0` 可关闭；右键菜单「刷新番剧」可手动刷新。

</details>

<details>
<summary><strong>常见问题（FAQ）</strong></summary>

<br />

- **节气多天显示同一个名字，是 bug 吗？**
  不是。界面显示的是约 15 天的节气区间，插件返回「第 N 天」，界面去掉了后缀。
- **热键没反应？**
  可能被其他软件占用。在 `FatFishNote.ini` 修改 `HotKey=` 后刷新皮肤即可。
- **按热键后输入框闪一下就没了？**
  确认 `@Resources\focus.ps1` 存在，且未被安全软件拦截抢前台。
- **英文长串不换行？**
  皮肤会自动给纯 ASCII 超长串插入断点，中文默认按字换行。
- **收藏库上限 / 便签清理规则？**
  收藏库上限 50 条；超过 5 天的普通便签会被清理，常驻区不受影响。

</details>

---

## 📋 版本记录

- **v1.14**：卡片外观回滚到主题色条 + 顶部柔光样式（撤销棱镜玻璃卡片实验）；顶部日历/农历跑马灯改为左起连续滚动，并按重复实测周期取模，消除回绕小跳变。
- **v1.13**：同列拖动预览与落点一致，常驻区支持上半插前/下半插后与原位虚线框并修复扩展板面重复显示；收藏星标恢复主题香槟金；缩放仅更新可见组并引入 `setOpt`/可见性/差量更新缓存；确立 PolyForm NC 1.0 + MIT 混合许可。
- **v1.12**：收藏星标 37 点圆形 LED 点阵脉冲（3/5/7/7/7/5/3）；空白背景三槽位并发 37 点 LED 烟花彩蛋；特效拆分为 `fx-favled.inc`、`fx-bgled.inc`。
- **v1.11**：默认三周折叠日历与发光月份（0.42s 滑页展开全月）；三条 45° 圆头香槟金缩放手柄；新增固定头尾滚动「帮助」页签并精简原生 ToolTip。

<details>
<summary><strong>展开更早版本记录（v1.10 → v1.0）</strong></summary>

<br />

| 版本 | 内容 |
|---|---|
| v1.10 | 设置页改为「天气 / 自动便签 / 森空岛」三页签并按内容伸缩；贴图选择器重做为同主题色玻璃卡片（4×3 大缩略图）；修复拖新便签到新列与悬浮框闪帧问题 |
| v1.9 | 翻页箭头并排日期列左侧且自动隐藏不可用方向；历史页解锁全部编辑/拖拽/新建；NewZone 虚线支持悬停顺时针履带流动 |
| v1.8 | 右上角时钟放大 1.5×，接入 22 枚透明天气图标（WMO 码映射）；顶部颜色条加粗可点击换色；悬停才显示删除按钮 |
| v1.7 | 四套星夜主题色（青绿 / 紫 / 蓝 / 金橙）；缩放上限 2.5× 并全程显示百分比；今日标记改香槟金胶囊 |
| v1.6 | 常驻区（拖入固定、滚动、进度条）；热键快记（`Ctrl+Alt+M/N`）；番剧便签；卡片插图角标 |
| v1.5 | 收藏库：拖入收藏、拖出恢复/删除、拖拽新增日期列、落点格高亮 |
| v1.4 | 收藏库基础功能；便签列表分页；拖动排序 |
| v1.2 | 自动便签、主题配色、跑马灯 |
| v1.0 | 初版：日期列便签板 |

</details>

---

## 💬 反馈与隐私说明

遇到问题请提交 Issue，并附上：**Rainmeter 版本** + **`Rainmeter.log` 相关报错行** + **截图与操作顺序**。

- 公开仓库与安装包不包含个人便签、收藏、自动便签规则、城市坐标、签到/番剧缓存与个人绝对路径；`docs/`、`city.txt`、`skland.local.txt` 等已在 `.gitignore` 中仅本地保留。
- 安装后默认城市为北京，可在设置页切换；森空岛签到桥接为可选功能，未配置 `@Resources\skland.local.txt` 时自动跳过。
- 发布包由 `tools/build_rmskin.py` 从白名单素材构建并自动扫描敏感路径与个人词条。

## 📄 许可

本项目采用**混合许可**：

- **原创代码与自创素材**（主皮肤、Lua 脚本、`fx-*.inc`、`settings/`、`imgpicker/` 与构建脚本等）：**PolyForm Noncommercial License 1.0.0**（源码可用，非商业用途；商用需另行取得作者许可）。详见 [`LICENSE`](LICENSE)。
- **第三方贴图**：`@Resources/img/` 下的 PNG 来自 [dsh-pet v0.3.7](https://github.com/PC2005-cloud/dsh-pet)（© 2026 PC2005-cloud），采用 **MIT License**，不适用上述非商业限制，详见 [`@Resources/img/NOTICE.txt`](@Resources/img/NOTICE.txt)。
- Rainmeter 本体、系统字体等第三方组件依其各自许可。
