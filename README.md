<div align="center">

<img src="Support/AppIcon/Tuck-preview-light.png" width="128" alt="Tuck 图标">

<h1>Tuck</h1>

<p><b>把桌面上的东西，轻轻收进一块玻璃里。</b><br>免费开源的 macOS 桌面分区工具：液态玻璃、只在菜单栏、不动你的原文件。</p>

<p><b>中文</b> · <a href="README.en.md">English</a></p>

[![版本](https://img.shields.io/github/v/release/3520566741-YCLi/tuck-for-mac?style=flat-square&label=%E7%89%88%E6%9C%AC&color=2f6fe0)](https://github.com/3520566741-YCLi/tuck-for-mac/releases/latest)
[![下载](https://img.shields.io/github/downloads/3520566741-YCLi/tuck-for-mac/total?style=flat-square&label=%E4%B8%8B%E8%BD%BD&color=139a63)](https://github.com/3520566741-YCLi/tuck-for-mac/releases/latest)
[![许可](https://img.shields.io/github/license/3520566741-YCLi/tuck-for-mac?style=flat-square&label=%E8%AE%B8%E5%8F%AF)](LICENSE)
![macOS](https://img.shields.io/badge/macOS-14%2B%20%C2%B7%20%E6%B6%B2%E6%80%81%E7%8E%BB%E7%92%83%E9%9C%80%2026%2B-111?style=flat-square&logo=apple)
![依赖](https://img.shields.io/badge/%E7%AC%AC%E4%B8%89%E6%96%B9%E4%BE%9D%E8%B5%96-0-7259e0?style=flat-square)
[![Stars](https://img.shields.io/github/stars/3520566741-YCLi/tuck-for-mac?style=flat-square&label=Star&color=c27a0c)](https://github.com/3520566741-YCLi/tuck-for-mac/stargazers)

<h3><a href="https://github.com/3520566741-YCLi/tuck-for-mac/releases/latest">⬇︎ 下载最新版 Tuck</a></h3>

<a href="#画廊"><img src="docs/images/hero-light.jpg" width="900" alt="Tuck：桌面上的玻璃分区"></a>

<p><a href="#它能做什么">功能</a> · <a href="#画廊">画廊</a> · <a href="#安装">安装</a> · <a href="#常见问题">常见问题</a> · <a href="#参与贡献">参与贡献</a> · <a href="#-版本历史--releases">版本历史</a></p>

</div>

## 最近更新

**v2.5.0**（2026-12-11）：**文件夹图标和访达一模一样**（由系统来画：新样式、有内容时的白色纸张边、颜色标签的颜色、「自定义文件夹」的符号和表情），**图标和文字大小可调**，**右键菜单对齐访达**（含「自定义文件夹…」「标签…」「从 iPhone 导入」「快速操作」），修好了桌面上的东西从分区拖回桌面拖不出来。怎么用见下方 [新功能怎么用](#新功能怎么用v25)，全部版本见 [版本历史](#-版本历史--releases)。

## 新功能怎么用（v2.5）

**图标和文字大小**
- 在哪：分区标题栏右边的**调色板按钮** › 最下面「**图标与文字**」。
- 两根滑杆：图标 28–96pt、文件名字号 9–16pt；列表视图的字和小图标也跟着变。「套用到所有分区」一键统一，「恢复默认」回到 44pt / 11pt。

**文件夹颜色、符号、表情（和访达同步）**
- 在哪：分区里**右键文件夹**，点颜色圆点；或点「**自定义文件夹…**」（macOS 26 起）选颜色、符号或表情，左上角的图标跟着实时变，点「完成」才写进去。
- 存在文件夹本身（访达颜色标签 + 访达同款属性），访达里改的这里也会变；拖回桌面、拷到别处都还在。Tuck 只在你点了才写，从不改文件夹里的内容。

**右键菜单和访达一样**
- 图标右键：打开方式、显示简介、重新命名、压缩、复制、制作替身、快速查看、拷贝、共享、标签…、快速操作、自定义文件夹…
- 空白处右键：新建文件夹、显示简介、粘贴项目、显示方式、排序方式 / 整理方式、查看显示选项、**从 iPhone 导入**（拍照 / 扫描文稿 / 速绘，存进关联文件夹，同名不覆盖）。

**拖回桌面**
- 本来在桌面上的文件 / 文件夹，从分区里拖到桌面空白处松手 = 拿出分区，回到桌面上显示。按住 ⌥ 是复制一份，原来的留在分区里。

## 新功能怎么用（v2.3）

**每个分区单独调质感**
- 在哪：分区标题栏右边的**调色板按钮**（和调颜色、透明度是同一个面板）。
- 质感：清透 / 磨砂 / 暗色；折射：关闭 / 边缘拉伸 / 光栅；边缘：细边 / 高光 / 厚边。点哪个就只改这个分区，鼠标停在选项上有说明。
- 菜单栏原来的「玻璃质感」总设置去掉了：升级后每个分区保持原来的样子，新建的分区默认 清透 + 边缘拉伸 + 细边。菜单栏「玻璃效果」里只留「动态壁纸也折射」「光随屏幕角度变化」两个开关。

**下载分区**
- 在哪：菜单栏 Tuck 图标 › 新建分区 › **下载分区…**
- 会在「Tuck 分区」文件夹（个人文件夹里，可拖到访达侧栏）建一个真实文件夹，比如 `~/Tuck 分区/下载`；里面的文件都显示在这个分区里，最新的排最前，下载中的临时文件不显示。
- Tuck 永远不会删这个文件夹；删掉分区也不会删里面的文件。

**新下载自动移进分区**（默认关，v2.4 起任何保存方式都算）
- 在哪：菜单栏 Tuck 图标 › **新下载自动移进分区** › 选一个下载分区，或点「新建下载分区并移到这里…」。
- 打开后，新存到「下载」文件夹或桌面上的文件，不管是浏览器下载（Safari、Chrome、Edge、Firefox、Arc 等）、网页里「另存为」，还是别的软件保存的，约 2 秒后会被**移进**这个分区的文件夹，原处不再保留，不会一份文件两个地方。不用改浏览器设置。这是 Tuck 唯一会移动文件的地方，只有你打开它才会移。
- 只收打开之后新建、而且已经写完的文件：下载途中的临时文件（.download、.crdownload、.part、.opdownload 等）、Office 的 ~$ 锁文件、还被软件打开着在写的文件都先不碰；原来就有的文件、从别处挪过来的老文件、你从分区拖回桌面的文件都不碰。
- 截图默认不收：同一菜单里勾上「**截图也收**」才收，还可以选「截图放进」哪个下载分区（默认和其它文件放一起）。
- 第一次打开会先说明一次，然后系统问能不能读「下载」文件夹，点「允许」。不小心点了不允许：系统设置 › 隐私与安全性 › 文件与文件夹 › Tuck › 打开「下载文件夹」，再回菜单选一次分区。
- 放回去：菜单栏「**撤销上次移动**」（⌘Z）把刚移进来的放回原处，或者直接把文件从分区拖出去。重名会自动加编号，绝不覆盖；分区里删除 = 移到废纸篓；退出 Tuck 时文件留在分区文件夹里，不会丢。

## 它是什么

想象桌面上放了几个**透明的玻璃收纳盒**：

- 盒子浮在桌面图标上面、普通窗口下面；
- 把文件拖进盒子，盒子里出现它的**入口**，原文件**留在原地不动**，只是在桌面上被悄悄藏起来；
- 盒子可以一下**收成一颗玻璃胶囊**，要用时再点开；
- 关掉 Tuck，桌面一切恢复原样；就算 Tuck 崩溃，一个 2MB 的小看门狗也会把藏起来的图标放回来。

## 它能做什么

| | 功能 | 一句话 |
|---|---|---|
| 🪟 | **液态玻璃分区** | 系统原生 Liquid Glass（macOS 26+，旧系统自动换成毛玻璃）。**每个分区单独选**质感：清透 / 磨砂 / 暗色（分区标题栏的调色板）。 |
| 🔍 | **会折射的玻璃** | 像真玻璃一样弯折背后的壁纸：**边缘拉伸**（默认）或**光栅玻璃**（长虹竖棱）；边缘可选细边 / 高光 / 厚边，MacBook 上高光**随屏幕开合角度**滑动。 |
| 💊 | **收起成胶囊** | 点标题左边的箭头，从下往上收成玻璃胶囊，弹簧动效；再点恢复原尺寸。 |
| 📁 | **三种分区** | 普通分区只存入口 · 应用分区放常用 App · 文件分区关联一个真实文件夹。 |
| 🫥 | **桌面不重复** | 放进分区的桌面文件，在桌面上自动隐藏；拿出来或退出 Tuck 就恢复。 |
| 🖱️ | **像访达一样用** | 选中、双击打开、空格快速查看、⌘O / ⌘A / ⌘C；拖进文件夹、拖到 App 上打开。**右键菜单和访达一样**：打开方式、简介、改名、副本、替身、压缩、标签、服务，删除只进废纸篓、可 ⌘Z。 |
| 🗂️ | **「Tuck 分区」入口** | 个人文件夹里按分区列出原文件的替身，别的软件「打开 / 上传」时也找得到被收起的文件。 |
| 📥 | **下载分区** | 新建分区 › 下载分区：「Tuck 分区」里的真实文件夹，里面的文件都在分区里显示，访达侧栏也点得到。 |
| ⬇️ | **新下载自动移进分区** | 菜单「新下载自动移进分区」：任何浏览器下载完的文件（「下载」或桌面）自动移进下载分区，不用改浏览器设置；可撤销，默认关。 |
| 🔀 | **拖动排序** | 像手机桌面一样让位；在文件夹正中停一下就放进去。 |
| 🔤 | **自动排序** | 排序方式：名称 / 种类 / 日期 / 大小，可倒序，每个分区各自记住；只改显示顺序，绝不改名、不动文件。 |
| 👀 | **偷看** | 按 `⌃⌥D`，分区临时浮到所有窗口最上层。 |
| 🪶 | **几乎不占资源** | 闲置 0% CPU（只在文件夹变化时唤醒），日常约 22MB 内存，没有任何第三方依赖，不联网。 |

## 画廊

> 全部是 Mac 上的真实截图，分区里是演示文件。

#### 夜里自动跟着深色
<img src="docs/images/hero-dark.jpg" width="860" alt="夜里">

#### 三种玻璃质感
| B 磨砂 | C 暗色 |
|:---:|:---:|
| <img src="docs/images/glass-frosted.jpg" alt="B 磨砂"> | <img src="docs/images/glass-dark.jpg" alt="C 暗色"> |

#### 收起成胶囊 · 菜单栏
| 展开与胶囊 | 菜单栏菜单 |
|:---:|:---:|
| <img src="docs/images/collapse.jpg" alt="展开与胶囊"> | <img src="docs/images/menu.png" width="360" alt="菜单栏菜单"> |

#### 会折射的玻璃 <sup>v2.2</sup>
| 边缘拉伸（默认） | 光栅玻璃 |
|:---:|:---:|
| <img src="docs/images/refraction-edge.jpg" alt="边缘拉伸"> | <img src="docs/images/refraction-fluted.jpg" alt="光栅玻璃"> |

#### 「Tuck 分区」入口 <sup>v2.2</sup>
<img src="docs/images/tuck-zones-folder.jpg" width="640" alt="上传时从「Tuck 分区」找被收起的文件">

#### 每个分区单独调质感 · 下载分区 <sup>v2.3 / v2.4</sup>
| 每个分区单独选质感 / 折射 / 边缘 | 新下载、另存为自动进「下载」分区 |
|:---:|:---:|
| <img src="docs/images/glass-per-zone.jpg" alt="每个分区单独调质感"> | <img src="docs/images/download-zone.jpg" alt="下载分区"> |

#### 文件夹和访达一模一样 · 图标大小随你 <sup>v2.5</sup>
| 系统画的文件夹：白边、颜色、符号、表情 | 图标与文字大小 |
|:---:|:---:|
| <img src="docs/images/finder-icons.jpg" alt="和访达一样的文件夹"> | <img src="docs/images/icon-text-size.jpg" alt="图标与文字大小"> |

#### 自定义文件夹 <sup>v2.5</sup>
<img src="docs/images/customize-folder.jpg" width="860" alt="自定义文件夹">

> v2.5 这三张是离屏画的：图标、面板都是 Tuck 真实界面，分区的玻璃外框是示意。

## 安装

### 直接下载（推荐）

1. 在 [Releases 最新版](https://github.com/3520566741-YCLi/tuck-for-mac/releases/latest) 下载 `Tuck-x.y.z.zip`，解压；
2. 把 `Tuck.app` 拖进「应用程序」；
3. 第一次打开：在「应用程序」里**右键 Tuck → 打开**（没有付费开发者签名，系统会提示一次）；
4. 菜单栏出现四宫格图标 → **新建分区**，把桌面文件拖进去。

所有旧版本都保留在 [Releases](https://github.com/3520566741-YCLi/tuck-for-mac/releases)，想回退随时能下。版本号按[语义化版本](https://semver.org/lang/zh-CN/)。

### 从源码构建 / 交给你的 AI

需要完整的 Xcode 26。也可以直接把仓库交给你的 AI 编程助手，让它照着 [AI_SETUP.md](AI_SETUP.md) 装。

```sh
git clone https://github.com/3520566741-YCLi/tuck-for-mac.git && cd tuck-for-mac
swift test --disable-sandbox --cache-path .spm-cache   # 跑测试
./scripts/package-app.sh --install                      # 打包并装到 /Applications
```

## 常见问题

<details><summary><b>会不会动我的文件？</b></summary>

普通分区和应用分区**只存入口，绝不移动原文件**。桌面上的隐藏只是给文件打一个访达隐藏标记（和 `chflags hidden` 一样），文件不改名、不移动、不改内容。只有你主动建的「文件分区」才会把拖进来的文件移进它关联的文件夹，而且同名冲突默认是「取消」，替换掉的旧文件进废纸篓，可以撤销。
</details>

<details><summary><b>Tuck 崩溃了，桌面图标会不会一直藏着？</b></summary>

不会。Tuck 启动时会带起一个约 2MB 的看门狗进程，Tuck 意外退出时它会把 Tuck 藏起来的桌面图标恢复。它只恢复 Tuck 自己藏的，你原本就隐藏的文件不碰。
</details>

<details><summary><b>为什么分区不在 Dock 里？</b></summary>

Tuck 只在菜单栏，所有设置都在那个四宫格图标里。从启动台再次打开 Tuck 会弹出菜单栏菜单。
</details>

<details><summary><b>旧系统能用吗？</b></summary>

macOS 14 起能用，液态玻璃需要 macOS 26；旧系统会自动换成系统毛玻璃。
</details>

<details><summary><b>要给什么权限？会不会偷看屏幕？</b></summary>

默认**什么权限都不要**，也不联网。只有你在菜单里打开「动态壁纸也折射」时才会请求一次「录屏」权限：系统动态 / 航拍壁纸不把画面交给 App，Tuck 只截壁纸那一层（截不到任何窗口、桌面图标和文件），只在内存里用、不存盘。用普通图片壁纸就不需要它。因为没有付费开发者签名，每次升级 Tuck 后系统可能要你重新允许一次。
</details>

<details><summary><b>个人文件夹里多出来的「Tuck 分区」是什么？</b></summary>

被收进分区的桌面文件在桌面上是隐藏的，这个隐藏对所有软件都生效，所以别的软件的「打开 / 上传」窗口里也看不到它们。「Tuck 分区」按分区列出指向原文件的替身，上传时点进去就能选到原文件。删掉里面的替身不会删到原文件；不需要的话在菜单栏关掉「在个人文件夹放『Tuck 分区』入口」。
</details>

<details><summary><b>会开机自启吗？</b></summary>

默认不会。需要的话在菜单栏打开「登录时自动启动」。
</details>

<details><summary><b>某个文件的图标后面有块黑底？</b></summary>

Tuck 显示的是系统给的图标。有的应用（比如把 PDF 默认交给某些第三方软件打开时）提供的图标本身带不透明底色，访达里看也是一样的。
</details>

## 路线图

- [ ] 分区标签页（一个分区里分几页）
- [ ] 按规则自动整理新文件（可选，默认关闭）
- [ ] 更多玻璃色调

## 参与贡献

欢迎提 issue 和 PR，先看 [CONTRIBUTING.md](CONTRIBUTING.md)。安全问题请按 [SECURITY.md](SECURITY.md) 私下报告。

## 致谢

产品行为参考了 Windows 上的 [DesktopFramesPlus](https://github.com/limbo666/DesktopFramesPlus)（MIT）。Tuck 用 Swift / AppKit 为 macOS 重新实现，没有复制它的代码。详见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

## 📦 版本历史 / Releases

| 版本 | 日期 | 这一版改了什么 | 下载 |
|---|---|---|---|
| **v2.5.0** `最新` | 2026-12-11 | 文件夹图标和访达一模一样（白边、颜色、符号、表情）、自定义文件夹、图标和文字大小可调、右键菜单对齐访达、修拖回桌面 · [详细](CHANGELOG.md#v250--2026-12-11) | [下载](https://github.com/3520566741-YCLi/tuck-for-mac/releases/tag/v2.5.0) |
| **v2.4.0** | 2026-11-26 | 另存为 / 别的软件保存的新文件也自动进下载分区、截图可选、外观面板白天可读 · [详细](CHANGELOG.md#v240--2026-11-26) | [下载](https://github.com/3520566741-YCLi/tuck-for-mac/releases/tag/v2.4.0) |
| **v2.3.0** | 2026-11-24 | 每个分区单独调质感、下载分区、新下载自动移进分区（所有浏览器） · [详细](CHANGELOG.md#v230--2026-11-24) | [下载](https://github.com/3520566741-YCLi/tuck-for-mac/releases/tag/v2.3.0) |
| **v2.2.0** | 2026-11-24 | 更真的液态玻璃、自动排序、会折射的玻璃（边缘拉伸 / 光栅，动态壁纸也行）、新边缘光效 + 光随屏幕角度、访达同款右键菜单、「Tuck 分区」入口、英文界面 · [详细](CHANGELOG.md#v220--2026-11-24) | [下载](https://github.com/3520566741-YCLi/tuck-for-mac/releases/tag/v2.2.0) |
| **v2.1.0** | 2026-11-08 | 第一次公开发布：液态玻璃分区三种质感、收成胶囊、桌面自动隐藏、像访达一样操作、崩溃看门狗 · [详细](CHANGELOG.md#v210--2026-11-08) | [下载](https://github.com/3520566741-YCLi/tuck-for-mac/releases/tag/v2.1.0) |

所有版本都一直保留在 [Releases](https://github.com/3520566741-YCLi/tuck-for-mac/releases)，每个版本页的 **Assets** 里有安装包。

## 许可证

[MIT](LICENSE)
