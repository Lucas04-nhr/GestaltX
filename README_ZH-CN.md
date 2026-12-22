<p align="center">
  <img src="GestaltX/Assets.xcassets/AppIcon.appiconset/AppIcon.png" alt="GestaltX" width="112" height="112">
</p>

<h1 align="center">GestaltX</h1>

[![Version](https://img.shields.io/badge/version-1.3.0-blue)](https://github.com/huamidev/GestaltX)
[![Platform](https://img.shields.io/badge/iOS-27.x-black?logo=apple)](#兼容性)
[![SwiftUI](https://img.shields.io/badge/Swift-SwiftUI-orange?logo=swift)](https://github.com/huamidev/GestaltX)
[![License](https://img.shields.io/badge/license-GPLv3-blue)](LICENSE)

[English](README.md) · [简体中文](README_ZH-CN.md) · [日本語](README_JA.md) · [한국어](README_KO.md)

适用于 iPhone 和 iPad 的 MobileGestalt 编辑工具，由 [huamidev](https://github.com/huamidev) 开发。

> [!NOTE]
> **本仓库为非官方分支。** 上游项目为 [huamidev/GestaltX](https://github.com/huamidev/GestaltX)，GestaltX 的一切功劳归原作者所有。本分支跟随上游 tag，并加入以下改动：
>
> - **重新整理了备份、恢复、导入与导出。** 这些操作现在统一在“备份”页完成，详见[备份、导入与导出](#备份导入与导出)。
> - **检查非官方设定。** 在“工具”页列出不属于本机官方设定的值，并可暂存修正，详见[检查非官方设定](#检查非官方设定)。
> - **按机型适配预设。** 本机已原生支持的功能预设会自动隐藏，“型号号码”可选本机对应的美版型号，检查也会覆盖车祸检测 SOS、开关机提示音和 PWM。改编自 [Erosion-CN](https://github.com/Kianuni/Erosion-CN)，详见[按机型适配预设](#按机型适配预设)。
> - **容器缓存清理。** 在“工具”页按体积扫描应用缓存，确认后可单项或批量清理。参考 [Erosion-CN](https://github.com/Kianuni/Erosion-CN)，复用现有签名 App Group 访问接口，详见[容器缓存清理](#容器缓存清理)。
> - **CI。** 使用 App 及其 Share Extension 的 entitlements 对 IPA 进行 ad-hoc 签名，以便 AltStore 和 SideStore 在重签时能够注册 App Group。
>
> 与上述改动相关的问题请在本仓库反馈，其他问题请反馈至[上游仓库](https://github.com/huamidev/GestaltX/issues)。

## 功能

| 分类       | 预设与工具                                                                                                                                                           |
| ---------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 显示       | 灵动岛功能标记与布局、全天候显示、AOD 色彩、高亮度 AOD、AOD 翻页组件、HDR 照片显示、壁纸视差、液态玻璃低性能渲染，以及实验性的 PWM 与 DisplayPort 标记               |
| 设备       | 机型名称、开关机提示音、充电上限、轻点唤醒、相机控制设置、操作按钮设置、车祸检测 SOS、音频混音、FaceTime 空间音频                                                    |
| iPad       | Apple Pencil 设置、台前调度功能标记、iPad 应用兼容性                                                                                                                 |
| 智能       | 独立的地区代码选项、Apple 智能功能标记、端侧 Siri、音频智能、个人翻译、照片消除、手写合成、常听 Hey Siri 及销售地区选项；国行设备可尝试开启 AI                       |
| 高级       | Apple 内部功能标记、需单独确认启用的系统全局 InternalBuild 标记、内部存储视图、内部设置包、安全研究设备标记                                                          |
| 字段编辑   | 读取、搜索、添加、编辑与删除 `CacheExtra` 字段；可将备份作为本地文稿打开并编辑；支持字符串、整数、浮点数、布尔值、数据、日期、数组和字典                             |
| 更改管理   | 启动自动读取、手动重新读取、暂存更改前后对比、写入验证、逐项还原                                                                                                     |
| 备份       | 首次读取自动备份、每次写入前备份、手动备份本机文件、原值记录；从“文件”或分享面板导入；恢复到本机、作为本地文稿打开、重命名、导出和删除；用一个文件导出和导入全部备份 |
| 日志与注销 | 实际漏洞利用过程日志、手动 NeoSpring 注销                                                                                                                            |
| 自定义     | 系统设置锁屏文字、壁纸包（`.tendies` 与 `.zip`）、应用启动图、用于自定义通知声音的应用音频库、用于捕获声音的设备配对                                                 |
| 扩展工具   | 容器缓存扫描、体积排行、Bundle ID 搜索、选择与确认清理                                                                                                               |

通常只需修改地区代码即可尝试启用 AI，无需更改销售地区。“地区代码”选择“美国”时仅将 `RegionCode` 设为 `LL`，保留销售地区后缀，也可选择中国大陆、香港、台湾、日本或英国。销售地区与地区代码可以一起应用：后缀按销售地区设置，代码按地区代码设置。

_之前修改过销售地区的用户，请先改回设备原本的销售地区并应用。_

停用预设或点击该项“还原”，会恢复已记录的原值及类型；原本不存在的字段会被删除。旧版修改若缺少原值记录，请仅对确认是后来添加的字段使用“移除新增字段”。

预设修改的是功能标记，实际效果取决于设备与系统。国行设备可通过 Apple 智能与地区选项尝试启用 AI，实际可用性还取决于机型、系统版本及 Apple 服务。

## 兼容性

支持 **iOS / iPadOS 27.x**。**iOS / iPadOS 26.x 不支持本机 MobileGestalt 访问。** 基于 [worse_query](https://github.com/forcequitOS/worse_query)。SystemGroup 访问需要 iOS 27，功能可用性因设备与系统而异，同时支持本地 plist 编辑。

签名所用的证书及描述文件必须提供至少一个可用的 App Group。主应用和内置分享扩展必须签入至少一个**相同的 App Group**，重签时请保留分享扩展。两者均会在运行时读取实际签名中的 App Group。发布的 IPA 使用 ad-hoc 签名嵌入这些 entitlements，便于 SideStore、AltStore 在重签时识别，不使用开发者证书。

> **LiveContainer：** 在 **iOS 27.3 及以上**，除非给 LiveContainer 额外签入一个未使用的 App Group，否则不要在 LiveContainer 内使用 GestaltX；GestaltX 会阻止 MG 访问以保护宿主证书与 App Group 数据。在 iOS 27.2 及以下，GestaltX 可以使用 LiveContainer 的活动 App Group 走 legacy 路线，仅临时替换 `Library/Caches`，不会触碰容器根目录或证书。完整功能仍建议独立安装。

## 下载

请在 [Releases](https://github.com/Lucas04-nhr/GestaltX/releases) 下载 IPA。
部分用户反馈，iOS 27 上使用 Safari 下载的文件可能不完整。
如果提示文件损坏或无法解压，可重新下载几次；仍有问题时换用其他浏览器。
目前尚未确认具体原因。

## 备份、导入与导出

备份、导入、恢复和导出都在“**备份**”页完成，每个操作只做一件事：

| 操作             | 作用                                                                                                                                                                                                                                                              |
| ---------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **创建备份**     | 保存本机当前的 MobileGestalt 文件，与当前打开的是哪个文稿无关。此外，GestaltX 会在首次读取时和每次写入前自动备份。                                                                                                                                                |
| **从“文件”导入** | 确认后，将 plist 以“**已导入**”的形式加入备份列表。导入不会打开该文件，也不会写入本机，暂存的更改会保留。                                                                                                                                                         |
| **恢复**         | 将备份写入本机。GestaltX 会先重新读取本机文件。备份必须属于本机，且系统缓存布局（`CacheUUID`、`CacheVersion` 和 `CacheData` 长度）一致，因此 iOS 更新前的备份会被拒绝。写入前会先备份当前文件，写入后读回验证。恢复前请先应用或放弃暂存的更改，完成后请重启设备。 |
| **打开**         | 将备份作为本地文稿载入，以便在“**MG 控制**”中查看或编辑。保存本地文稿只会更改 GestaltX 内的副本，不会更改本机文件，也不会更改备份列表。                                                                                                                           |
| **重命名**       | 在备份上左滑或长按即可命名。只会更改名称，不会更改备份内容；导出的文件也会使用这个名称。                                                                                                                                                                          |
| **导出**         | 将备份以原始 plist 分享，内容与保存时完全一致，可在本机重新导入，也可在其他 App 中打开。                                                                                                                                                                          |
| **导出全部备份** | 将所有备份（连同名称）、原值记录和 GestaltX 设置保存为一个文件。删除 GestaltX 前请先导出，重新安装后在“备份”页点击**从“文件”导入**，或在“文件”中用 GestaltX 打开该文件即可恢复，现有备份会保留。分享面板不支持这个文件。                                          |

“工具”页的“**导出 plist**”会以原始 plist 导出当前文稿最近一次读取或保存时的内容。暂存的更改不会被导出，请先应用或放弃。

### 导入

在“备份”页点击**从“文件”导入**，或在“文件”及其他 App 中选中 MobileGestalt plist，点击**分享**，再选择 **GestaltX**。分享扩展会通过共同的 App Group 将文件交给主应用；如未自动打开，请返回 GestaltX。应用会在启动和回到前台时检查分享过来的文件。

GestaltX 导入和导出的都是原始 MobileGestalt plist，不加密、不签名也不核验，因此文件可在其他 App 中使用，也不会因密钥丢失而无法导入。

GestaltX 不会核验导入文件的来源。**请务必确认来源，不要恢复来源不明的文件。** 恢复时仍会拒绝设备标识与本机不一致或系统缓存布局不同的备份。

旧版本导出的 plist 附带本机凭证，仍可导入：GestaltX 会取出其中的原始 plist。旧版本保存在钥匙串中的密钥（包括 iCloud 钥匙串中的副本）会被删除。

旧版本生成的本地文件备份仍可打开和导出，但不能恢复到本机。

归档不签名。所有备份都会连同名称和类型一起加入，旧版本导出的归档也一样。原值记录只在本机还没有原值记录、且其设备标识与本机一致时才会恢复。

## 检查非官方设定

“工具”页的“**检查非官方设定**”会列出当前文稿中不属于本机官方设定的值。检查本身不会做任何修改。本机的真实机型标识符由系统（`hw.machine`）直接提供，不来自 MobileGestalt 缓存，所以即使缓存中的产品类型被改过，也能得到正确结果。

- **非官方**：已开启的 Apple 内部标记和安全研究设备标记；在 iPhone 上开启的 iPad 专属功能；机型官方不支持的功能，例如 iPhone 13 上的灵动岛或车祸检测 SOS，或 iPhone 14 及 2024 年以前发布的 iPad 上的充电上限；缓存中与真实机型不一致的产品类型。
- **可能非官方**：与真实机型不一致的机型名称（仅检查 iPhone），中国大陆机型上开启的 Apple 智能，在名单之外的机型上开启的开关机提示音或 PWM（这两份名单没有 Apple 官方依据），以及与销售地区后缀不一致的地区代码。
- **未检查**：在本机上没有可靠参考依据的项目，这些项目不会被报告。参考表中没有的机型只检查内部标记和一致性。

点击“**暂存修正**”会为勾选的项目暂存官方值：布尔标记改为关闭并保留原有数字类型，iPad 应用兼容改回仅 iPhone 应用，产品类型、机型名称或地区代码改为正确的值。“非官方”的项目默认勾选，“可能非官方”的项目需要手动勾选。修正只会暂存，需要像其他更改一样确认后再应用，因此写入前会自动备份，写入后会读回验证。

此检查无法判断出厂时的地区代码和销售地区，因为它们保存在 MobileGestalt 之外；也无法判断 GestaltX 预设未涵盖的键。

## 按机型适配预设

“工具”页的预设与检查使用同一张参考表，并同样通过 `hw.machine` 获取真实机型标识符。

- **隐藏已原生支持的功能。** 本机官方已支持的功能，其预设会被隐藏，例如 iPhone 15 上的灵动岛，因为开启它不会带来任何变化。当该预设有暂存的更改，或其值与原值不同时，会重新显示。打开“预设”末尾的“**显示本机原生支持的功能**”可以列出全部预设。参考表中没有的机型不会隐藏任何预设。
- **本机美版型号。** “智能”页的“型号号码”会额外列出本机硬件对应的美版（LL/A）型号，例如 iPhone 15 Pro 对应 A2848。先按原始型号查找，找不到时再按硬件机型查找。如果本机已经是美版型号，或已列出的选项已包含该型号，则不显示此项。

车祸检测 SOS、开关机提示音和 PWM 的机型名单，以及美版型号对照表，改编自 [Erosion-CN](https://github.com/Kianuni/Erosion-CN)。参考表还收录了 iPhone 18 全系列（支持全部功能），以及 iPad Air (M4) 和 iPad Pro (M5)（支持 Apple 智能和充电上限）。iPhone 17e 尚未加入参考表，因此不会被检查。

## 容器缓存清理

进入“**工具 > 扩展工具 > 容器缓存清理**”，点击“**扫描缓存**”。无需先打开 MobileGestalt 文稿。列表按 Bundle ID 展示应用数据容器，并按缓存体积降序排列；默认隐藏系统组件，Safari 除外。可选择当前可见结果，执行单容器或确认后的批量清理，不会自动勾选应用。

仅处理 `Library/Caches`、`tmp` 和 `Library/WebKit/WebsiteData/CacheStorage` 中的内容，保留这些根目录及其权限。不处理 `Documents`、`Library/Preferences`、GestaltX 自身容器和部分关键系统容器。删除前重新检查容器标识符，以目录句柄相对访问且不跟随符号链接，跳过硬链接、套接字、命名管道及其他特殊文件。失败会被报告，残留项和失败项会保留在列表中。

请先关闭所选应用并备份重要数据。清理无法撤销，离线内容可能丢失，应用可能需要重新下载数据或登录。限定目录无法保证每个应用的行为。该工具不是完整的系统存储清理器，不提供文件浏览器，也不会修改 MobileGestalt。

普通目录枚举不可用时，使用 Erosion-CN 中 Taj C 的 `pathleak` 的可取消、有上限改编版本。默认扫描 1500 万个 inode，可调整为 100 万至 3000 万；可能遗漏超出范围的容器。访问权限仍取决于系统支持及可用的签名 App Group，模拟器不会执行设备扫描。体积和累计删除量为文件逻辑字节数，不保证等量释放磁盘空间，打开的文件、APFS 克隆及快照可能继续占用存储。

macOS 独立安全回归测试：

```sh
xcrun swiftc -parse-as-library GestaltX/ContainerCache.swift GestaltX/Localization.swift tests/ContainerCacheTests.swift -o /tmp/GestaltXContainerCacheTests && /tmp/GestaltXContainerCacheTests
```

## 语言支持

GestaltX 跟随 iOS 的语言设置，默认及回退语言为英语。波斯语已适配从右向左布局。

| 语言                 | 语言代码     |
| -------------------- | ------------ |
| English（英语）      | `en`         |
| 简体中文             | `zh-Hans`    |
| 繁體中文（台灣）     | `zh-Hant-TW` |
| 繁體中文（香港）     | `zh-Hant-HK` |
| Tiếng Việt（越南语） | `vi`         |
| Русский（俄语）      | `ru`         |
| فارسی（波斯语）      | `fa`         |
| 한국어（韩语）       | `ko`         |
| Español（西班牙语）  | `es`         |
| 日本語（日语）       | `ja`         |
| Türkçe（土耳其语）   | `tr`         |

## 鸣谢

- [forcequitOS / Taj C — worse_query](https://github.com/forcequitOS/worse_query)
- [neonmodder123](https://github.com/neonmodder123)
- [skadz108](https://github.com/skadz108)
- [rooootdev — NeoSpring](https://github.com/rooootdev/neospring)
- [Nouvborne — Ketamine](https://github.com/Nouvborne/Ketamine)
- [PoomSmart — MGKeys](https://github.com/PoomSmart/MGKeys)
- [leminlimez — Nugget](https://github.com/leminlimez/Nugget)
- [rooootdev — mond](https://github.com/rooootdev/mond)
- [frs0n — GestaltEdit](https://github.com/frs0n/GestaltEdit)
- [Kianuni — Erosion-CN](https://github.com/Kianuni/Erosion-CN), based on [jailbreakdotparty / lunginspector — Erosion](https://github.com/jailbreakdotparty/Erosion)

## 免责声明

本项目仅供安全研究与学习交流，请仅在本人持有或已获授权的设备上使用。

修改前请备份数据。修改 MobileGestalt 可能导致系统不稳定，严重时需要恢复设备。使用者须自行承担所选修改及其带来的风险。

## 许可证

[GNU GPL v3](LICENSE) · Copyright © 2026 huamidev。

## Star History

<a href="https://www.star-history.com/#huamidev/GestaltX&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=huamidev/GestaltX&amp;type=Date&amp;theme=dark" />
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=huamidev/GestaltX&amp;type=Date" />
    <img width="480" alt="GestaltX Star 增长历史" src="https://api.star-history.com/svg?repos=huamidev/GestaltX&amp;type=Date" />
  </picture>
</a>
