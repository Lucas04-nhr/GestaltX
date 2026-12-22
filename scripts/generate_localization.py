from pathlib import Path
import json
ROOT = Path(__file__).resolve().parents[1]
TRANSLATIONS = '''
Extended Tools	扩展工具
Container Cache Cleaner	容器缓存清理
Estimated Cache Data	预计缓存数据量
Total Deleted File Data	累计删除文件数据量
Include System Containers	显示系统组件容器
Inode Scan Limit	Inode 扫描上限
%lld million	%lld 百万
Scan Caches	扫描缓存
Clean Selected	清理所选
Scanning Containers	正在扫描容器
Cleaning Caches	正在清理缓存
Incomplete scan: %lld access or read errors.	扫描不完整：%lld 项访问或读取错误。
No Cache Results	暂无缓存结果
Clean Caches	清理缓存
Some cache paths could not be read.	部分缓存路径无法读取。
Container Caches	容器缓存
Deselect All	取消全选
Select All	全选
Search Bundle ID	搜索 Bundle ID
Clean Caches?	清理缓存？
Clean cache data in %lld containers (estimated %@)? Only Library/Caches, tmp and WebKit CacheStorage are targeted. Close the selected apps first. Cached offline content may be lost; apps may need to download data or sign in again. This cannot be undone.	清理 %lld 个容器的缓存数据（预计 %@）？仅处理 Library/Caches、tmp 和 WebKit CacheStorage。请先关闭所选应用。离线缓存内容可能丢失，应用可能需要重新下载数据或登录。此操作无法撤销。
Deleted file data: %@. Errors: %lld. Skipped links or special files: %lld.	已删除文件数据：%@。错误：%lld 项。跳过链接或特殊文件：%lld 项。
Container scanning requires a supported physical device.	容器扫描需要受支持的真实设备。
Container discovery failed. Check device access and try again.	容器发现失败，请检查设备访问权限后重试。
The container identifier could not be read.	无法读取容器标识符。
This container is protected and cannot be cleaned.	此容器受到保护，无法清理。
The container changed since scanning. Scan again before cleaning.	容器在扫描后已发生变化，请重新扫描后再清理。
Invalid application container path.	应用容器路径无效。
The application container could not be opened.	无法打开应用容器。
Device file access was denied. Check the OS version and App Group signing.	设备文件访问被拒绝，请检查系统版本和 App Group 签名。
Enter the notification sound's exact filename, including its extension.	请输入通知铃声的完整文件名，包含扩展名。
A file with this name already exists. Select it from the list to replace it.	同名文件已存在，请从列表中选择后替换。
App Sound Library	App 通知音库
Not every sound listed is the current notification sound. Preview the sounds before replacing one.	列表中的音频不一定是当前通知音，可先试听，确认后再替换。
Audio replaced.	已替换音频。
Share Log	分享日志
No Notification Sounds	未找到通知音
Play Current Audio	试听当前音频
Choose Audio	选择音频
Play Replacement	试听替换音频
Original audio restored.	已恢复原始音频。
Some folders could not be read or the scan limit was reached.	部分目录无法读取，或已达到扫描上限。
Choose notification audio shorter than 30 seconds and smaller than 32 MB.	请选择短于 30 秒且小于 32 MB 的通知音频。
This audio format is not supported.	不支持此音频格式。
This format cannot be converted. Import audio with the same format, sample rate and channel count.	此格式暂不支持转换，请导入格式、采样率及声道数相同的音频。
The app replaced this file. Its existing backup was kept.	该文件已被 App 更新，现有备份已保留。
The original backup is invalid or belongs to another file. It was kept unchanged.	原始备份无效或属于其他文件，已保持不变。
Save Current Launch Image	保存当前启动图
Allow GestaltX to add photos in Settings, then try again.	请在“设置”中允许 GestaltX 添加照片，然后重试。
The launch image was saved to Photos.	启动图已保存到相册。
App Launch Images	应用启动图
No Launch Images	暂无启动图
Only apps with readable launch images are listed. iOS may refresh these images.	仅显示能读取启动图的 App。iOS 可能会重新生成这些图片。
Choose Photo	选择照片
Shown briefly while the app opens. Close the selected app before applying.	仅在 App 启动时短暂显示。应用前请先关闭目标 App。
The original launch images will be backed up before applying.	应用前会备份原始启动图。
Only launch images changed by GestaltX will be restored.	仅还原由 GestaltX 修改的启动图。
Launch image saved. Close and reopen the app to see it.	启动图已保存，请关闭并重新打开该 App 查看。
Restored. Launch images refreshed by iOS were left unchanged.	已还原；iOS 重新生成的启动图保持不变。
No launch images found. Open the app once, close it, then read again.	未找到启动图。请先打开该 App 一次，关闭后重新读取。
The app was reinstalled. Its saved launch images cannot be restored.	该 App 已重新安装，无法还原之前保存的启动图。
This image could not be used. Choose another image.	无法使用这张图片，请选择其他图片。
Importing…	正在导入…
Share one file at a time.	一次仅分享一个文件。
Choose a MobileGestalt plist or a wallpaper pack.	请选择 MobileGestalt plist 或壁纸包。
Open GestaltX to confirm importing the wallpaper pack.	打开 GestaltX 以确认导入壁纸包。
Import this wallpaper pack? It will be added to Wallpaper Settings.	导入这个壁纸包？导入后将添加到“壁纸设置”。
A shared file is waiting. Save or discard your current changes, then import it.	有分享的文件等待导入，请先保存或放弃当前更改。
Import a .tendies or .zip wallpaper pack. You can also share it to GestaltX.	导入 .tendies 或 .zip 壁纸包，也可通过分享发送到 GestaltX。
Applied	已应用
Customization	个性化
Import Wallpaper	导入壁纸
No Wallpapers	暂无壁纸
Only wallpapers added by this pack will be removed.	仅移除此包添加的壁纸。
Open Wallpaper Gallery	打开壁纸图库
Remove this wallpaper pack?	删除这个壁纸包？
Some files could not be restored. The backup has been kept.	部分文件未能恢复，备份已保留。
System Settings	系统设置
The app could not be opened. Open it manually.	未能打开应用，请手动打开。
The archive contains unsafe paths or links.	压缩包包含不安全的路径或链接。
The archive is invalid or exceeds the size limit.	压缩包无效或超过大小限制。
The device container could not be located. Read again.	未能定位设备容器，请重新读取。
The files changed. Read again before applying.	文件已变化，请重新读取后再应用。
The original files could not be backed up.	未能备份原始文件。
This adds new wallpapers without replacing your existing ones.	将添加新壁纸，保留现有壁纸。
This pack contains no compatible wallpapers.	此包中没有兼容的壁纸。
This wallpaper was changed outside GestaltX. It was not removed.	壁纸已被其他方式修改，未执行移除。
Wallpaper added. Open the wallpaper gallery to select it. If it does not appear, restart PosterBoard or respring.	壁纸已添加，请打开图库选择。若未出现，可重新启动 PosterBoard 或执行注销。
Wallpaper Settings	壁纸设置
WAPI	WAPI
Disable WAPI	关闭 WAPI
Disabling may show a Wi-Fi entry instead of WLAN. Restart to apply.	关闭后可能改为显示 Wi-Fi（而非 WLAN），部分网络选项可能随之变化。重启后生效。
Restore Original	恢复原值
Special Thanks	特别鸣谢
Supported	支持
Unsupported	不支持
Welcome	欢迎
Welcome to GestaltX	欢迎使用 GestaltX
MobileGestalt Editor	MobileGestalt 编辑工具
Disclaimer	免责说明
I Understand, Continue	我已了解，继续
System access and available features vary by OS version, device and signing.	系统文件访问和功能可用性因系统版本、设备与签名而异。
Changing MobileGestalt may cause system instability, missing features or a boot loop. Recovering the device may require a restore.	修改 MobileGestalt 可能导致系统不稳定、功能异常或无法开机，严重时可能需要恢复设备。
Back up your device before making changes, and export a copy of the original plist.	修改前请备份设备，并导出一份原始 plist，请谨慎操作。
Capability flags cannot add missing hardware. Some changes require a device restart.	功能标记无法增加设备缺少的硬件，部分更改需要重新启动设备才能生效。
Use only devices you own or are authorized to manage. You are responsible for the changes you choose to apply.	仅在你拥有或获授权管理的设备上使用，并自行承担所选修改带来的风险。
This software is provided without warranty. Read the included license before use.	本软件不提供任何担保，使用前请阅读随附的开源许可证。
GitHub Repository	GitHub 仓库
Credits & Licenses	鸣谢与许可
License	许可证
Respring Technique	注销方法
Read Again	重新读取
A device restart may be required.	可能需要重新启动设备才能生效。
Restart the device after changing the region.	更改地区后需要重新启动设备。
Some changes require a device restart.	部分更改需要重新启动设备。
Restart required. Apple Intelligence also depends on device and region.	需要重新启动设备。Apple 智能还取决于机型与地区。
Restart the device, then reopen Settings. Pencil hardware support is still required.	重新启动设备后再打开“设置”，仍需要 Apple Pencil 硬件支持。
Respring first. Restart the device if the change does not appear.	先执行注销，若未生效则重新启动设备。
Write verified. Some features require a device restart.	写入已验证。部分功能需要重新启动设备才能生效。
Model	机型
Status	状态
Connected	已连接
Local File	本地文件
Not Loaded	未读取
Reading…	正在读取…
Read MobileGestalt	读取 MobileGestalt
Import Plist	导入 plist
Actions	操作
Apply Changes	应用更改
Respring Required	需要注销
Log	日志
Experimental settings. Back up before applying.	实验性设置，请在应用前备份。
No Backups	暂无备份
A backup is created before each write.	每次写入前会自动备份。
This will attempt to restart SpringBoard using NeoSpring.	将通过 NeoSpring 尝试重新启动 SpringBoard。
GitHub Projects	GitHub 项目
GNU GPL v3	GNU GPL v3
Date	日期
Enter an ISO 8601 date, such as 2026-11-09T12:00:00Z.	请输入 ISO 8601 日期，例如 2026-11-09T12:00:00Z。
Tools	工具
Backups	备份
About	关于
GestaltX	GestaltX
OK	好
Cancel	取消
Apply	应用
Done	完成
Close	关闭
More	更多
Ready	就绪
Enable	启用
Disable	停用
Disable (Restore Original)	停用（恢复原值）
Remove Added Fields	移除新增字段
Disabling restores the recorded original values. Use Remove Added Fields only for fields you know were originally absent.	停用会恢复已记录的原值。确认原本不存在的字段，才使用“移除新增字段”。
Original values could not be read. No system changes were made.	无法读取原值记录，未修改系统文件。
The original-value record belongs to a different device.	原值记录属于其他设备。
Original values could not be saved and verified. No system write was started.	无法保存并验证原值记录，未开始写入系统文件。
The selected added fields must be removed before applying.	请先移除选中的新增字段，再应用更改。
Device identity fields cannot be changed in the system plist. Open a local file to edit these fields.	不能更改系统 plist 中的设备身份字段。如需编辑这些字段，请打开本地文件。
Keep Current	保持当前值
Display	显示
Device	设备
iPad	iPad
Intelligence	智能
Advanced	高级
String	字符串
Integer	整数
Real	浮点数
Boolean	布尔值
Data	数据
Array	数组
Dictionary	字典
Make your device your own.	让设备更合你意。
Capabilities	功能设置
Choose what to change.	选择你想调整的功能。
Connect or open a plist to start editing.	连接设备或打开 plist，开始编辑。
Quick Actions	快捷操作
Keep a copy. Refresh when ready.	先留一份备份，准备好后再刷新。
Back Up	备份
Export Plist	导出 plist
Respring	注销
Changes are verified. Respring when you are ready.	更改已验证，准备好后可执行注销。
Session Log	操作日志
Open Plist…	打开 plist…
Connect to Device	连接设备
Pending Changes	待应用更改
%lld fields changed	已更改 %lld 个字段
Review	查看更改
On Device	本机模式
Local Document	本地文稿
Your Device	你的设备
Not Connected	未连接
%lld fields	%lld 个字段
Live snapshot	当前快照
Open the system cache, or work with a plist from Files.	读取系统缓存，或编辑“文件”中的 plist。
Connecting…	正在连接…
Connect	连接
Open File	打开文件
Refresh	刷新
System-cache access depends on OS and signing. Upstream lists SystemGroup access for iOS 27; iOS 26 can use local files.	系统缓存的访问取决于系统版本与签名。上游仅列明 iOS 27 可访问 SystemGroup；iOS 26 可编辑本地文件。
Dynamic Island Layout	灵动岛布局
A different layout can affect the status bar and keyboard. Keep a backup.	更改布局可能影响状态栏与键盘，请保留备份。
Device Identity	设备标识
Change Model Name	更改机型名称
Model Name	机型名称
Sales Region	销售地区
Region Code	地区代码
Usually, changing the region code is enough. There is no need to change Sales Region.	通常只需修改地区代码，无需更改销售地区。
* If you previously changed Sales Region, restore your device's original sales region and apply it first.	* 之前修改过销售地区的用户，请先改回设备原本的销售地区并应用。
Changing the sales-region suffix may cause verification tools to report a mismatch with factory information.	更改销售地区后缀可能导致验机工具提示与出厂信息不匹配。
Changing a region flag does not guarantee Apple Intelligence or region-restricted services.	更改地区标记并不保证可用 Apple 智能或受地区限制的服务。
Experimental	实验性
Presets	预设
Selections are staged until you review and apply them. Capability flags do not add missing hardware.	所选更改会先暂存，查看后再统一应用。功能标记无法增加设备缺少的硬件。
iPadOS CacheData conversion is not enabled for these OS builds.	这些系统版本尚未开放 iPadOS CacheData 转换。
Unverified byte-offset patches are excluded. Use supported presets or inspect individual fields.	未接入未经验证的偏移补丁。你可以使用已有预设或查看具体字段。
Review Changes	查看更改
No Document Open	尚未打开文稿
Connect or open a plist in Tools to browse its fields.	在“工具”中连接设备或打开 plist，即可查看字段。
%lld bytes	%lld 字节
Raw system fields. Review the key and type before saving.	这里是原始系统字段，保存前请核对键名与类型。
Search keys and values	搜索键名与值
Add Field	添加字段
Delete	删除
Delete this field?	删除这个字段？
The deletion is staged. The device file changes only after you apply.	删除操作会先暂存，应用后才会修改设备文件。
Key	键名
Field Key	字段键名
Value	值
Type	类型
Use an XML plist fragment, including the array or dict tags. Nested data and numeric types are preserved.	请输入包含 array 或 dict 标签的 XML plist 片段。嵌套的数据与数字类型会被保留。
Data values use Base64 encoding.	数据值使用 Base64 编码。
Edit Field	编辑字段
Stage	暂存
Write to this device	写入本机
Save local document	保存本地文稿
A backup is created before writing. The result is read back and compared.	写入前会创建备份，写入后会回读并比较内容。
This edits the opened file in GestaltX. Export it to save a copy; the system file is not changed.	仅编辑 GestaltX 中打开的文件。请导出以保存副本，系统文件不会被修改。
Apply to Device	应用到设备
Save Local Changes	保存本地更改
Discard Changes	放弃更改
Apply these changes?	应用这些更改？
Incorrect system values can affect device behavior. A verified backup will be kept. No respring is triggered automatically.	错误的系统值可能影响设备运行。应用会保留经过验证的备份，且不会自动执行注销。
The current local document will be backed up before saving your edits.	保存更改前会先备份当前本地文稿。
Before	更改前
After	更改后
Not present	不存在
Create Backup	创建备份
Device backups stay linked to this installation. Imported files are kept separate.	本机备份与本次安装关联，导入文件的备份会单独保存。
Your Safety Net	多一份保障
Backups appear here before each write. You can also make one anytime.	每次写入前会自动备份，你也可以随时手动备份。
Device Backup	本机备份
Local File Backup	本地文件备份
Open	打开
Export	导出
Restore	恢复
Initial backup	首次备份
Original values snapshot	修改前原值快照
Revert	还原
Original values restored.	已还原原值。
Restore this backup?	恢复这个备份？
The current document is backed up first. Device restores are verified after writing.	会先备份当前文稿。本机恢复会在写入后进行验证。
Delete this backup?	删除这个备份？
This removes the local backup permanently. It does not change the device file.	本地备份将被永久删除，设备文件不会被修改。
No activity yet.	暂无操作记录。
Clear	清空
Respring now?	立即注销？
NeoSpring will attempt to restart SpringBoard. Save your work first. It may not work on every OS build.	NeoSpring 将尝试重新启动 SpringBoard，请先保存其他应用中的工作。部分系统版本可能不适用。
Dynamic Island, Always-On and Liquid Glass	灵动岛、全天候显示与液态玻璃
Charging, buttons and device identity	充电、按键与设备标识
Stage Manager and app compatibility	台前调度与应用兼容性
Region and generative model capabilities	地区与生成式模型功能
Internal features and research settings	内部功能与研究设置
Dynamic Island	灵动岛
Enable the alternate Dynamic Island capability.	启用备用灵动岛功能标记。
Always-On Display	全天候显示
Display behavior depends on the panel. May increase power use and burn-in risk.	显示效果取决于屏幕硬件，可能增加耗电与烧屏风险。
AOD Vibrancy	全天候显示色彩
Adjust Always-On rendering capabilities.	调整全天候显示的渲染功能标记。
Liquid Glass Low-Power Rendering	液态玻璃低性能渲染
Use the low-performance rendering capability on iOS 26 and later.	在 iOS 26 及以后版本启用低性能渲染标记。
Boot & Shutdown Chime	开关机提示音
Expose the startup and shutdown sound capability.	显示开关机提示音功能。
Charge Limit	充电上限
Show charging limit settings. Actual charging control depends on hardware.	显示充电上限设置，实际充电控制仍取决于硬件。
Tap to Wake	轻点唤醒
Expose tap-to-wake on devices where it is hidden.	在隐藏此功能的设备上显示轻点唤醒选项。
Camera Control	相机控制
Show Camera Control settings. Does not add a physical button.	显示相机控制设置，不会为设备增加实体按钮。
Action Button	操作按钮
Show the Action Button settings page.	显示操作按钮设置页面。
Apple Pencil	Apple Pencil
Expose Apple Pencil settings. Hardware support is still required.	显示 Apple Pencil 设置，仍需要硬件支持。
Stage Manager	台前调度
Expose Stage Manager support. Layout behavior varies by device.	显示台前调度功能，布局效果因设备而异。
iPad App Compatibility	iPad 应用兼容性
Allow iPad app compatibility types on iPhone.	允许 iPhone 使用 iPad 应用兼容类型。
Apple Intelligence Capability	Apple 智能功能标记
Set the generative models capability. Availability also depends on hardware, region and Apple services.	设置生成式模型功能标记，可用性仍取决于硬件、地区与 Apple 服务。
Apple Internal Features	Apple 内部功能
Expose internal menus. Some system services may behave differently.	显示内部菜单，部分系统服务的行为可能发生变化。
Internal Storage View	内部存储视图
Show internal storage categories. Experimental on iPad.	显示内部存储分类，在 iPad 上属于实验性功能。
Security Research Device	安全研究设备
Change the SRD capability flag. This does not turn the device into an Apple SRD.	更改 SRD 功能标记，不会将设备变成 Apple 官方安全研究设备。
United States	美国
Hong Kong	中国香港
Japan	日本
China (Mainland)	中国大陆
Taiwan	中国台湾
United Kingdom	英国
Connect to your device or open a plist.	连接设备或打开 plist。
Checking device access…	正在检查设备访问权限…
Device connected	设备已连接
Device access unavailable	无法访问设备
Local file opened	已打开本地文件
Changes verified on device	本机更改已验证
Local changes saved	本地更改已保存
Changes verified on device. Respring to refresh supported features.	本机更改已验证，可执行注销以刷新受支持的功能。
Local changes saved. Export the plist to keep a copy.	本地更改已保存，请导出 plist 以保留副本。
Backup saved	备份已保存
Backup restored and verified.	备份已恢复并通过验证。
This backup already matches the device. No changes were made.	此备份已与设备一致，未作任何更改。
Backup opened as a local document.	已将备份打开为本地文稿。
Manual backup	手动备份
Before editing	编辑前备份
Before applying	应用前备份
Before restoring	恢复前备份
Enter a valid whole number.	请输入有效的整数。
Enter a finite decimal number.	请输入有限的十进制数。
Use true or false for a Boolean value.	布尔值请输入 true 或 false。
Enter valid Base64 data.	请输入有效的 Base64 数据。
Enter an XML plist array or dictionary fragment.	请输入有效的 XML plist 数组或字典片段。
Choose a MobileGestalt plist with a CacheExtra dictionary.	请选择包含 CacheExtra 字典的 MobileGestalt plist。
The edited document is not a valid property list.	编辑后的文稿不是有效的属性列表。
MobileGestalt access was denied. Check the OS version and App Group signing.	MobileGestalt 访问被拒绝，请检查系统版本与 App Group 签名。
The backup could not be verified. No system write was started.	备份验证失败，未开始写入系统文件。
This backup does not belong to this device. Open it as a local file instead.	此备份不属于当前设备，请将其作为本地文件打开。
MobileGestalt changed since it was loaded. Refresh before applying your edits.	MobileGestalt 已在加载后发生变化，请刷新后再应用更改。
The write did not match the readback.	写入内容与回读结果不一致。
The original file could not be restored.	无法恢复原始文件。
Write verification and recovery failed. Keep the backup and recover the device file before trying again.	写入验证与恢复均失败。请保留备份，恢复设备文件后再尝试。
The write failed. The previous file was restored and verified.	写入失败，之前的文件已恢复并通过验证。
Device access is unavailable in the Simulator. Open a plist to explore GestaltX.	模拟器无法访问设备文件，你可以打开 plist 体验 GestaltX。
The signed app has no usable App Group. Enable its App Group capability and sign it again.	当前签名没有可用的 App Group，请启用对应能力后重新签名。
Choose a plist smaller than 16 MB.	请选择小于 16 MB 的 plist。
Enter a field key.	请输入字段键名。
Load a document first.	请先加载文稿。
That key already exists. Edit the existing field instead.	此键名已存在，请直接编辑已有字段。
Enter a model name before applying.	请先输入机型名称再应用。
A little more possibility.	多一点可能。
More Projects by huamidev	huamidev 的更多项目
Supported OS	支持系统
Languages	语言
Compatibility	兼容性
Credits	鸣谢
worse_query sandbox escape	worse_query 沙盒逃逸原语
Original WebKit respring technique	原始 WebKit 注销方法
Swift implementation of the respring technique	注销方法的 Swift 实现
NeoSpring project and respring research	NeoSpring 项目与注销研究
GPL-licensed respring adaptation	采用 GPL 许可的注销适配实现
MobileGestalt key research	MobileGestalt 键名研究
MobileGestalt preset research	MobileGestalt 预设研究
MobileGestalt workflow reference	MobileGestalt 工作流参考
Open Source	开源许可
Third-Party Notices	第三方声明
GestaltX is independent software. It is not affiliated with Apple or the credited projects.	GestaltX 是独立软件，与 Apple 及鸣谢项目没有隶属关系。
worse_query	worse_query
Available paths and MobileGestalt presets vary by device and OS build.	可访问的路径及 MobileGestalt 预设因设备与系统版本而异。
Read Upstream Compatibility	查看上游兼容性说明
MobileGestalt Access	MobileGestalt 访问
iOS 27: access is checked on the device.	iOS 27：通过本机实际探测访问权限。
iOS 26: SystemGroup access is not claimed by upstream. Local plist editing is available.	iOS 26：上游未声明支持 SystemGroup 访问，可编辑本地 plist。
A correctly provisioned App Group is required. Export and backup are available for any document you can open.	需要正确配置并签名 App Group。能够打开的文稿均可导出与备份。
NeoSpring	NeoSpring
NeoSpring attempts a SpringBoard refresh using WebKit. Its effectiveness varies by OS build. Some MobileGestalt changes may still need a manual device restart.	NeoSpring 使用 WebKit 尝试刷新 SpringBoard，效果因系统版本而异。部分 MobileGestalt 更改仍可能需要手动重新启动设备。
License text could not be loaded.	无法加载许可文本。
Respring did not finish.	注销未完成。
Refreshing SpringBoard…	正在刷新 SpringBoard…
This OS build may not support the technique. You can close this screen and try a manual restart later.	当前系统版本可能不支持此方法。你可以关闭此页面，稍后手动重新启动设备。
Your device may briefly return to the Lock Screen.	设备可能会短暂返回锁定屏幕。
The cache layout or values do not match this preset.	缓存布局或数值与此预设不符。
The original value belongs to a different cache layout. A matching backup is needed to restore it.	原值属于不同的缓存布局，需要匹配的备份才能恢复。
This preset changes unrelated cache bytes.	此预设更改了无关的缓存字节。
Unable to resolve this device's MobileGestalt cache layout.	无法解析此设备的 MobileGestalt 缓存布局。
Importing Plist…	正在导入 plist…
Share one MobileGestalt plist at a time.	请每次分享一个 MobileGestalt plist 文件。
Sign GestaltX and its share extension with the same App Group, then try again.	请为 GestaltX 和分享扩展签入同一个 App Group 后重试。
The shared plist could not be read. Share it again.	无法读取分享的 plist，请重新分享。
A shared plist is waiting. Save or discard your current changes, then import it.	有分享的 plist 等待导入，请先保存或放弃当前更改。
Save or discard your current changes before opening another plist.	请先保存或放弃当前更改，再打开另一个 plist。
Import	导入
Open GestaltX to confirm importing the plist.	请打开 GestaltX 确认导入 plist。
Additional Options	附加选项
MG Control	MG 控制
Read MobileGestalt in Tools, or share this device's plist to GestaltX.	在工具中读取 MobileGestalt，或将本机 plist 分享到 GestaltX。
This plist uses a different system cache layout and cannot be restored.	此 plist 的系统缓存布局与本机不符，无法恢复。
Restore Imported Plist	恢复导入的 plist
The current device file will be backed up before restoring. Restart the device afterward.	恢复前会备份当前设备文件，完成后请重启设备。

Apply or discard staged changes before exporting. Backups are in the Backups tab.	请先应用或放弃暂存的更改，再导出。备份请在“备份”页查看。
Apply or discard your staged changes before restoring a backup.	请先应用或放弃暂存的更改，再恢复备份。
Create Backup saves this device's current MobileGestalt file. Only restore imported files whose source you know.	“创建备份”会保存本机当前的 MobileGestalt 文件。只恢复你确认来源的导入文件。
Import a plist from Files in the Backups tab, or share it to GestaltX. After you confirm, the file is saved to Backups, where you can restore it to this device or open it for editing.	可在“备份”页从“文件”导入 plist，也可以将其分享到 GestaltX。确认后，文件会保存到备份列表，之后可恢复到本机，或打开进行编辑。
Import from Files	从“文件”导入
Imported	已导入
Local file backups can be opened or exported, but not restored to this device.	本地文件备份只能打开或导出，不能恢复到本机。
Read MobileGestalt in Tools, or open a backup as a local document.	请在“工具”中读取 MobileGestalt，或将备份作为本地文稿打开。
Read MobileGestalt on this device before restoring a backup.	请先在本机读取 MobileGestalt，再恢复备份。
Restore this backup to this device?	将这个备份恢复到本机？
Restore writes a backup to this device. Open loads it as a local document for viewing and editing, and never changes the device.	“恢复”会将备份写入本机。“打开”会将备份作为本地文稿载入，供查看和编辑，不会更改本机文件。
Saved to Backups. Restore it from the Backups tab.	已保存到备份列表，可在“备份”页恢复到本机。
The current device file is backed up first. The restored file is read back and verified. Restart the device afterward.	会先备份本机当前文件，恢复后会读回并验证。完成后请重新启动设备。
Save this plist to Backups?	要将此 plist 保存到备份列表吗？
Make sure you know where this file came from. Do not restore files from unknown sources.	请务必确认此文件的来源，不要恢复来源不明的文件。

%@ does not officially support this feature.	%@ 官方不支持此功能。
Apple Intelligence is not officially available on mainland China models.	中国大陆机型官方不提供 Apple 智能。
Check Unofficial Settings	检查非官方设定
Current Value	当前值
Model Identifier	机型标识符
No unofficial settings were found in the checked items.	在已检查的项目中未发现非官方设定。
Not Checked	未检查
Not Official	非官方
Possibly Not Official	可能非官方
Product Type	产品类型
Read-only. The open document is compared with this device's actual model, which comes from the system rather than the MobileGestalt cache.	只读检查。会将当前文稿与本机的真实机型比对，机型由系统直接提供，而非来自 MobileGestalt 缓存。
The cached product type is %@, but this device reports %@.	缓存中的产品类型为 %1$@，但本机实际为 %2$@。
The model name is %@, but this device is %@.	机型名称为 %1$@，但本机实际为 %2$@。
The region code %@ does not match the sales-region suffix %@.	地区代码 %1$@ 与销售地区后缀 %2$@ 不一致。
These items have no reliable reference for this device, so they are never reported.	这些项目在本机上没有可靠的参考依据，因此不会被报告。
This feature is only official on iPad.	此功能仅在 iPad 上为官方设定。
This flag is only enabled on Apple internal or research devices.	此标记仅在 Apple 内部设备或安全研究设备上开启。
This model is not in the reference table. Only internal flags and consistency are checked.	此机型不在参考表中，仅检查内部标记和一致性。
Unknown	未知

Change to %@	改为 %@
Change the region code to %@	将地区代码改为 %@
Stage %lld Fixes	暂存 %lld 项修正
Fixes are staged first. Review and apply them like any other change. A backup is created before writing. Possibly unofficial items are not selected by default.	修正会先暂存，像其他更改一样确认后再应用，写入前会自动备份。“可能非官方”的项目默认不勾选。

Rename	重命名
Rename Backup	重命名备份
Backup Name	备份名称
Save	保存
Leave the name empty to show the backup's type instead.	名称留空时显示备份类型。
This backup could not be found. Refresh the list and try again.	找不到这个备份，请刷新列表后重试。

Import Backup Archive	导入备份归档
This archive contains %lld backups and GestaltX settings. Add them to Backups? Existing backups are kept.	此归档包含 %lld 个备份及 GestaltX 设置。要添加到备份列表吗？现有备份会保留。
Export All Backups	导出全部备份
Export All Backups saves every backup, the original-value record and GestaltX settings in one file. Import it from Files after reinstalling to bring them back.	“导出全部备份”会把所有备份、原值记录和 GestaltX 设置保存为一个文件。重新安装后从“文件”导入即可恢复。
Added %lld backups. %lld were already in the list.	已添加 %lld 个备份，%lld 个已在列表中。
%lld entries could not be read and were skipped.	有 %lld 个条目无法读取，已跳过。
The original-value record was restored.	已恢复原值记录。
The current original-value record was kept.	已保留当前的原值记录。
This backup archive could not be read.	无法读取此备份归档。

Original author	原作者
Copied	已复制
Copy	复制
Copies the version	复制版本号

Share this device's plist to GestaltX to edit its keys and values or restore a verified backup. Export a copy from GestaltX first to keep a device-bound proof.	现在可将本机 plist 分享到 GestaltX，核验后导入、增删改键值并恢复。建议先从 GestaltX 导出一份带本机校验凭证的备份。
Canada	加拿大
Model Number	型号号码
A device restart may be required after changing the model number.	修改型号号码后可能需要重启设备。
Listed values apply to iPhone Air, iPhone 18 Pro and iPhone 18 Pro Max only. Choosing a model number that does not match your hardware can make verification tools report a mismatch.	以下号码仅适用于 iPhone Air、iPhone 18 Pro 和 iPhone 18 Pro Max。选择与硬件不符的号码，可能导致验机工具报告不匹配。
A3260 — Air · United States / Canada	A3260 — Air · 美国／加拿大
A3516 — Air · Japan	A3516 — Air · 日本
A3517 — Air · Other regions	A3517 — Air · 其他地区
A3518 — Air · China mainland	A3518 — Air · 中国大陆
A3472 — 18 Pro · United States	A3472 — 18 Pro · 美国
A3713 — 18 Pro · Canada / Japan	A3713 — 18 Pro · 加拿大／日本
A3714 — 18 Pro · Other regions	A3714 — 18 Pro · 其他地区
A3715 — 18 Pro · China mainland	A3715 — 18 Pro · 中国大陆
A3473 — 18 Pro Max · United States	A3473 — 18 Pro Max · 美国
A3716 — 18 Pro Max · Canada / Japan	A3716 — 18 Pro Max · 加拿大／日本
A3717 — 18 Pro Max · Other regions	A3717 — 18 Pro Max · 其他地区
A3718 — 18 Pro Max · China mainland	A3718 — 18 Pro Max · 中国大陆
The artwork field is not a dictionary. Edit it in MG Control before using these presets.	artwork 字段不是字典，请先在 MG 控制中编辑此字段，再使用这些预设。
High-Luminance Always-On Display	高亮度始终显示
Allow Always-On Display to reach a higher brightness level.	允许“始终显示”达到更高亮度。
Always-On Display Flipbook	始终显示翻页组件
Enable AOD flipbook widgets on the Lock Screen.	在锁屏上启用 AOD 翻页小组件。
AOD Flipbook Count	AOD 翻页数量
Set how many AOD flipbook entries are allowed. Experimental; the accepted range varies by build.	设置允许的 AOD 翻页条目数量。实验性功能，可用范围因系统版本而异。
Disable Wallpaper Parallax	关闭壁纸视差
Stop the wallpaper from moving with device motion.	停止壁纸随设备移动产生位移。
HDR Photo Display	HDR 照片显示
Enable true HDR rendering for photos.	为照片启用真正的 HDR 渲染。
Pulse Width Modulation	脉宽调制 (PWM)
Advertise PWM display support. Actual dimming behavior depends on the panel.	声明支持 PWM 调光。实际调光行为取决于屏幕面板。
DisplayPort Output	DisplayPort 输出
Advertise DisplayPort output support. Compatible hardware is still required.	声明支持 DisplayPort 输出，仍需要兼容硬件。
Collision SOS	车祸检测 SOS
Show collision detection in Emergency SOS settings. Hardware support is still required.	在“紧急 SOS”设置中显示车祸检测，仍需要硬件支持。
Audio Mix	音频混音
Enable the audio mix capability for supported media.	为支持的媒体启用音频混音能力。
Spatial FaceTime Audio	FaceTime 空间音频
Enable spatial audio playback for FaceTime.	为 FaceTime 启用空间音频播放。
Internal Settings Bundle	内部设置包
Expose Apple's internal settings bundle. Some system services may behave differently.	显示 Apple 内部设置包。部分系统服务可能表现异常。
On-Device Siri	端侧 Siri
Siri uses a device-specific capability type. Changing it may affect the Apple Intelligence Siri interface. Keep the current value or restore the recorded original.	Siri 使用机型相关的能力类型。修改此类型可能影响 Apple 智能 Siri 界面。请选择保持当前值或还原已记录的原始值。
Audio Intelligence	音频智能
Advertise the iOS 27 audio intelligence capability.	声明 iOS 27 音频智能能力。
Personal Translator	个人翻译
Advertise the personal translator capability.	声明个人翻译能力。
Photos Clean Up	照片消除
Advertise the photos inpainting (Clean Up) capability.	声明照片物体清除与修复功能。
Handwriting Synthesis	手写合成
Advertise the handwriting synthesis model capability.	声明手写合成模型能力。
Always-Listening Hey Siri	常听 Hey Siri
Advertise always-listening Hey Siri support.	声明支持常听 Hey Siri。
Show Built-in Features	显示本机原生支持的功能
Built in on this device	本机原生支持
Presets for features this device already has are hidden.	已隐藏本机原生支持的功能预设。
US model for this device · %@	本机美版型号 · %@
The US model for this device is looked up from its hardware model and original model number.	本机美版型号根据硬件机型和原始型号查得。
The cache file could not be deleted. The device was not changed. The signed app's sandbox extension may not allow deletion on this OS version.	无法删除缓存文件，设备未发生更改。当前签名应用的沙盒扩展可能在此系统版本上不允许删除。
The cache file could not be deleted. The device was not changed.	无法删除缓存文件，设备未发生更改。
Read MobileGestalt on this device before rebuilding the cache.	重建缓存前请先在本设备上读取 MobileGestalt。
Apply or discard your staged changes before rebuilding the cache.	重建缓存前请先应用或放弃暂存的更改。
The cache was deleted and a backup was saved. Restart the device now so iOS rebuilds the original factory cache from the mainboard.	缓存已删除，并已保存一份备份。请立即重启设备，让 iOS 依据主板出厂数据重建原始缓存。
Rebuild Factory Cache	重建出厂缓存
Rebuild Factory Cache deletes the device MobileGestalt file so iOS regenerates the original factory cache from the mainboard on the next boot. A backup is saved first. Use this to fully undo every change, even when no backup matches. Restart the device immediately afterward.	“重建出厂缓存”会删除设备上的 MobileGestalt 文件，使 iOS 在下次开机时依据主板出厂数据重新生成原始缓存。操作前会先保存备份。即使没有可匹配的备份，也可用它彻底撤销全部修改。完成后请立即重启设备。
Rebuild the factory cache?	重建出厂缓存？
Rebuild	重建
The current device file is backed up first, then deleted. iOS rebuilds the original factory cache from the mainboard on the next boot. Restart the device immediately afterward.	会先备份当前设备文件，然后将其删除。iOS 会在下次开机时依据主板出厂数据重建原始缓存。完成后请立即重启设备。
Before cache rebuild	重建缓存前
Cache removed; restart to rebuild	缓存已删除，请重启以重建
Internal Build	内部构建
Changes the system-wide InternalBuild flag, not just storage information. System services may behave differently. Revert restores the recorded original value.	修改系统全局的 InternalBuild 标记，并非仅调整存储信息。系统服务的行为可能发生变化。“还原”会恢复已记录的原始值。
Enable Internal Build?	启用内部构建？
This stages the system-wide InternalBuild flag. It can affect system services beyond the storage screen. You can review the change before applying it.	这会暂存系统全局的 InternalBuild 标记变更。它可能影响存储页面以外的系统服务。你可以在应用前检查这项变更。
Lock Screen Text	锁屏底部文字
Add your own text at the bottom of the Lock Screen.	在锁屏底部显示自定义文字。
System Default	系统默认
Empty	空
Current Value	当前值
Unavailable	无法访问
Your lock screen text	输入锁屏文字
Original values are saved before writing. Revert removes keys that were originally absent.	写入前会保存原值，原本不存在的键会在还原时移除。
The affected settings files will be backed up before writing. You can restore each option afterward.	写入前会备份相关设置文件，之后可逐项还原。
The system settings file is not a valid dictionary.	系统设置文件不是有效的字典，已停止操作。
System settings changed. Read them again before applying.	系统设置已发生变化，请重新读取后再应用。
Use a single line of up to 256 characters.	请输入单行文字，最多 256 个字符。
The settings backup could not be verified. No changes were applied.	无法验证设置备份，未应用任何更改。
System settings could not be verified after writing.	写入后无法验证系统设置。
Some settings could not be restored automatically. Read them again and use Revert.	部分设置未能自动恢复，请重新读取并使用“还原”。
These system settings are not accessible on this device.	当前设备无法访问这些系统设置。
Lock screen text updated.	锁屏文字已更新。
Capture	采集
Pairing	配对
Pairing Code	配对码
Pairing failed.	配对失败。
Start Pairing	开始配对
Forget Pairing	解除配对
Start Capture	开始采集
Stop Capture	停止采集
Capture stopped.	采集已停止。
Capturing…	正在采集…
Captured	已采集
Captured Notification Sounds	已采集的通知音
File	文件
Source	来源
System default (not replaceable)	系统默认（不可替换）
Enter this code on the device to confirm pairing.	在设备上输入这串配对码即可完成配对。
Another pairing or capture is already running.	已有配对或采集正在进行。
The device console is not available in this build.	此版本未启用设备控制台。
Build the GXDeviceConsole library and enable it to use pairing and capture.	需要构建并启用 GXDeviceConsole 库后才能配对和采集。
Pair this device once in Settings › Privacy & Security › Developer Mode › Pair with the broadcast host. The exact path can vary by iOS version.	在“设置 › 隐私与安全性 › 开发者模式 › 与广播的主机配对”中配对一次。具体路径因 iOS 版本而异。
Start a loopback VPN (e.g. LocalDevVPN), then start capture and trigger a notification in the target app.	先打开回路 VPN（如 LocalDevVPN），再开始采集，然后在目标 App 里触发一条通知。
These filenames were captured from notifications. Add a same-name audio to override them.	这些文件名来自通知采集。添加同名音频即可覆盖。
A same-name audio will be written to this app's Library/Sounds so the system uses it instead of the bundled sound.	会在该 App 的 Library/Sounds 写入同名音频，系统会优先使用它，而不是包内音频。
Restore Original Audio	还原原始音频
Restore Audio	还原音频
Loopback VPN	回路 VPN
Open LocalDevVPN	打开 LocalDevVPN
Not checked	尚未检测
Checking…	正在检测…
Not reachable	不可达
Loopback VPN is not reachable. Open LocalDevVPN, wait until it connects, then try again.	回路 VPN 不可达。请打开 LocalDevVPN，等它连接成功后重试。
The saved pairing file is missing. Pair this iPhone again before capturing.	配对文件不见了，请重新配对这个 iPhone 再开始采集。
Device Pairing	设备配对
Pairing & Device Connection	配对与设备连接
App Audio Library	应用音频库
Apps that already have notification sounds or audio files	这里列出包含通知音或音频文件的 App
Capture Notification Sounds	采集通知音
Pairing is in progress. Finish it in Tools → Device Pairing.	正在配对，请到「工具 → 设备配对」里完成。
Open Device Pairing	去设备配对
Existing Audio	已有音频
Captured Apps	已采集的 App
Delete Capture	删除采集记录
No saved original was found for this sound. The app may have replaced it after the last edit.	找不到这个音频的原始备份，App 可能在编辑后替换了它。
Pair once before capturing.	采集前先配对一次。
GestaltX Pairing	GestaltX 配对
Broadcasting as GestaltX	GestaltX 正在广播
Privacy & Security → Developer Mode	隐私与安全性 → 开发者模式
Open Settings	前往设置
Pair this iPhone once	这台 iPhone 只需配对一次
Tap Pair with GestaltX	点按“与 GestaltX 配对”
Enter the 6-digit code shown below, in the Dynamic Island, or in the notification	输入下方、灵动岛或通知里显示的 6 位配对码
The pairing code appears here, in the Dynamic Island, and as a notification.	配对码会显示在这里，也会出现在灵动岛和通知里。
Enter this code in Settings to finish pairing.	在“设置”里输入这串配对码即可完成配对。
Copy Code	复制配对码
Copied	已复制
Dynamic Island + notification	灵动岛 + 通知
iOS could not start the background pairing task. Keep GestaltX open, or try again in a moment.	iOS 没能启动后台配对任务。请保持 GestaltX 在前台，或稍后重试。
Siri AI Mode	Siri AI 模式
Set SiriMode to 2 without spoofing hardware. Experimental; resource downloads and availability are not guaranteed.	将 SiriMode 设为 2，不伪装硬件。此功能为实验性质，不保证资源下载或功能可用。
Restore Hardware Identity	恢复硬件身份
Restore only the original product, board, CPU and model number from this backup. AI and region settings are kept. Restart and test Face ID and dictation afterward.	仅从此备份恢复原始产品标识、板号、CPU 和监管型号，保留 AI 与地区设置。随后请完整重启并测试 Face ID 与听写。
A verified original hardware backup matching this device and cache is required.	需要经过验证且与当前设备和缓存匹配的原始硬件备份。
The hardware model of this device could not be read.	无法读取本机的硬件型号。
This only deletes the imported pack from GestaltX. Applied wallpapers will be kept.	只从 GestaltX 删除导入包，已应用的壁纸会保留。
Delete the imported wallpaper pack?	删除导入的壁纸包？
Enjoying GestaltX?	喜欢 GestaltX 吗？
If GestaltX is useful to you, a GitHub star helps a lot.	如果它对你有帮助，去 GitHub 点个 Star 支持一下。
Star on GitHub	去 GitHub 点 Star
Maybe Later	以后再说
Don't Ask Again	不再提醒
Cannot reach the device console. Open LocalDevVPN, wait for it to connect, then try again.	无法连接设备控制台。请打开 LocalDevVPN，等它连接成功后重试。
If this stays here, open LocalDevVPN and wait for it to finish connecting.	如果一直停在这里，请打开 LocalDevVPN，等它连接完成。
Original PosterBoard files were restored. Force-close PosterBoard afterward.	已恢复 PosterBoard 原始文件，请强制关闭 PosterBoard。
If this keeps failing, tap Clear Collections and try again.	如果仍然失败，请轻点“清空合集”后重试。
The system language could not be read. Change the language in Settings and back to refresh collections manually.	无法读取系统语言。请在设置中切换语言再切回，以手动刷新合集。
Collections cleared. PosterBoard will refresh automatically. Apply your wallpaper again.	已清空合集，PosterBoard 将自动刷新。请重新应用壁纸。
The language API could not be called. System language code: %@. In Settings, go to General → Language & Region, switch to another language, then switch back and wait a few minutes.	无法调用语言接口。系统语言代码：%@。请在“设置 → 通用 → 语言与地区”中切换语言，再切回并等待几分钟。
You can add up to %d videos.	最多可添加 %d 个视频。
The video could not be read.	无法读取视频。
The video you imported is too long! Your video must be %d seconds or less.	视频过长，请选择不超过 %d 秒的视频。
Generating video %d of %d…	正在生成第 %d/%d 个视频…
Frame %d of ~%d	第 %d 帧，预计共 %d 帧
Saving wallpaper pack…	正在保存壁纸包…
Video Wallpaper %@	视频壁纸 %@
Applying…	正在应用…
Video wallpaper added. Open the wallpaper gallery to select it. If it does not appear, tap Clear Collections, then restart PosterBoard or respring.	已添加视频壁纸，请在壁纸图库中选择。如果没有显示，请轻点“清空合集”，再重启 PosterBoard 或注销桌面。
Video wallpaper saved to Wallpaper Settings. Tap Apply on it when you're ready.	已保存到壁纸设置，可随时轻点“应用”。
The pack was saved in Wallpaper Settings. Tap Apply on it after you Clear Collections, rather than creating it again.	壁纸包已保存到壁纸设置。请清空合集后轻点“应用”，无需重新创建。
Videos	视频
Turn up to %d short videos into a live wallpaper pack.	将最多 %d 个短视频制作成动态壁纸包。
Clear Collections	清空合集
Clear Collections is Pocket Poster's Reset Collections: it re-applies your current system language so PosterBoard rebuilds its wallpaper collections. Use it when Apply fails because a file already exists, or new wallpapers don't show up. Restore Original removes only wallpapers GestaltX added and restores the first PosterBoard defaults backup.	清空合集会像 Pocket Poster 一样重新应用当前系统语言，让 PosterBoard 重建壁纸合集。若文件已存在导致应用失败，或新壁纸未显示，可尝试此操作。“恢复原始状态”仅移除 GestaltX 添加的壁纸，并恢复首次备份的 PosterBoard 偏好设置。
Clear Collections?	清空合集？
GestaltX re-applies your current language (%@) so PosterBoard refreshes its collections. Existing wallpapers are kept; the screen may briefly refresh.	GestaltX 将重新应用当前语言（%@），让 PosterBoard 刷新合集。现有壁纸会保留，屏幕可能短暂刷新。
Restore only wallpaper descriptors GestaltX added, and the first PosterBoard defaults backup. Force-close PosterBoard afterward.	仅移除 GestaltX 添加的壁纸描述文件，并恢复首次备份的 PosterBoard 偏好设置。之后请强制关闭 PosterBoard。
The video wallpaper template is missing from this build.	此版本缺少视频壁纸模板。
The video is too long to convert into a wallpaper.	视频过长，无法转换为壁纸。
Pick short videos to turn into a live wallpaper. Each video becomes one wallpaper in a new pack, added to the wallpaper gallery without replacing your existing wallpapers.	选择短视频，每个视频将生成一张动态壁纸，打包加入图库，不会替换现有壁纸。
%.1f s	%.1f 秒
Loop Back and Forth	往返循环
Choose Videos	选择视频
Videos (%d/%d)	视频（%d/%d）
Up to %d videos, %d seconds or less each. Swipe a video to remove it.	最多 %d 个视频，每个不超过 %d 秒。滑动可移除视频。
Ignore 12-Second Limit	忽略 12 秒限制
Allows videos up to %d seconds. Longer videos create much larger wallpapers and may fail to load in PosterBoard.	允许最长 %d 秒的视频。视频越长，壁纸文件越大，PosterBoard 可能无法加载。
Create & Apply	创建并应用
Save to Wallpaper List	保存到壁纸列表
Videos are converted into frame-by-frame wallpapers (up to 30 fps). If a wallpaper does not appear, use Clear Collections in Wallpaper Settings.	视频将逐帧转换为壁纸（最高 30 帧/秒）。若壁纸未显示，请在壁纸设置中清空合集。
Failed to Import Video	视频导入失败
These wallpapers were applied on a different device. They were not removed.	这些壁纸是在另一台设备上应用的，未移除。
There is nothing to restore.	没有可恢复的内容。
This device's identity could not be verified. Read MobileGestalt on this device and try sharing again.	无法核验本机身份，请先读取本机 MobileGestalt 后重新分享。
This plist belongs to another device and cannot be imported.	此 plist 的设备标识与本机不符，无法导入。
This plist does not contain enough device identifiers to verify ownership.	此 plist 缺少足够的设备标识，无法确认属于本机。
Remove CH/A Restriction	解除 CH/A 限制
May enable Siri AI / Apple Intelligence and remove eSIM addition limits; restart required.	可尝试强开 Siri AI / Apple Intelligence、解除添加 eSIM 限制，需重启生效。
Access Route	访问路由
Active	当前
Exploit Route	漏洞路由
Auto picks the route that works on this OS and falls back when needed. Manual modes use only the selected exploit. Log entries are tagged with the exploit actually used.	自动模式会选择当前系统可用的路由，并在需要时回退。手动模式只使用所选漏洞。日志会按实际使用的漏洞打标签。
This plist has been verified for this device. Import it?	已核验此 plist 属于本机，是否导入？
This plist's device proof could not be verified on this device.	无法在本机验证此 plist 的设备凭证。
The device proof is temporarily unavailable. Unlock this device and try again.	设备凭证暂时不可用。请解锁此设备后重试。
Sandbox Token (blobswap)	沙盒 Token（blobswap）
Activate & Copy Token	激活并复制 Token
Activating…	正在激活…
Activation Helper	激活助手
Activation failed.	激活失败。
Activation succeeded. Token copied to clipboard.	激活成功，Token 已复制到剪贴板。
Activation token cleared.	激活 Token 已清除。
Active Token Paths	当前 Token 路径
Clear Activation Token	清除激活 Token
Clear Imported Tokens	清除导入的 Token
Clipboard is empty.	剪贴板为空。
Copy Token	复制 Token
Import Token into This Bundle ID	导入 Token 到此 Bundle ID
Imported tokens cleared.	导入的 Token 已清除。
Invalid or expired sandbox token.	无效或已失效的沙盒 Token。
Paste Token from Clipboard	从剪贴板粘贴 Token
Paste a sandbox token copied from blobswap (hotd0g helper) or another build so GestaltX can run with any Bundle ID without needing the exact profile App ID.	粘贴从 blobswap（hotd0g 助手）或其他构建复制的沙盒 Token，即可让 GestaltX 使用任意 Bundle ID 运行，无需匹配描述文件的精确 App ID。
Token copied to clipboard, but some paths failed:	Token 已复制到剪贴板，但部分路径失败：
Token copied to clipboard.	Token 已复制到剪贴板。
Token imported and activated.	Token 已导入并激活。
Activate and copy a sandbox-extension token generated by splork. Other Bundle IDs (another GestaltX build or other hotd0g tools) can paste it here to run without the exact profile App ID. Requires a signing profile with the com.apple.developer.siri entitlement.	激活并复制由 splork 生成的沙盒扩展 Token。其他 Bundle ID（另一份 GestaltX 或其他 hotd0g 工具）可粘贴到这里，无需匹配描述文件的精确 App ID 即可运行。需要包含 com.apple.developer.siri entitlement 的签名描述文件。
Apply Dialer Theme	应用拨号盘主题
Classic lockdown pairing imported — direct loopback (no VPN) is active.	已导入传统 lockdown 配对文件——直连回环（免 VPN）已生效。
Classic pairing imported. Direct loopback (no VPN) is now active.	已导入传统配对文件，直连回环（免 VPN）现已生效。
Clear Keys	清空按键
Custom key size	自定义按键尺寸
Dialer Themer	拨号盘主题
Direct Loopback (No VPN)	直连回环（免 VPN）
Enter width and height in points (50–2500).	请输入宽度和高度（点，50–2500）。
Failed to import dialer theme.	导入拨号盘主题失败。
Failed to reset dialer keys.	重置拨号盘按键失败。
Get Current Keys	读取当前按键
Height	高度
Import Mac Pairing File	导入 Mac 配对文件
Import a TelephonyUI theme zip, preview the 12 keys, then apply. Only the dial pad keys can be themed — not the green call button.	导入 TelephonyUI 主题 zip，预览 12 个按键后再应用。仅可美化拨号数字键，无法更改绿色通话按钮。
Import the classic lockdown pairing record extracted on a Mac (/var/db/lockdown/<UDID>.plist). With it, GestaltX talks to lockdownd on this phone over the mapped-IPv6 loopback — no LocalDevVPN needed. Remove it to go back to RemotePairing + VPN.	导入从 Mac 提取的传统 lockdown 配对记录（/var/db/lockdown/<UDID>.plist）。导入后，GestaltX 可通过映射的 IPv6 回环直接与本机 lockdownd 通信，无需 LocalDevVPN。移除后将恢复为 RemotePairing + VPN。
Imported dialer theme.	已导入拨号盘主题。
Imported pairing removed. Back to RemotePairing + VPN.	已移除导入的配对文件，恢复为 RemotePairing + VPN。
Key Size	按键尺寸
Locating Phone container…	正在定位“电话”容器…
Mask Keys	圆形遮罩
Menu	菜单
Not Now	以后再说
Open Phone	打开“电话”
Open Phone?	打开“电话”？
Remove Imported Pairing	移除导入的配对
Set	设置
Some dialer keys could not be written. Try again.	部分拨号盘按键写入失败，请重试。
The Phone app container could not be located. Try again after the device is unlocked.	无法定位“电话”应用容器，请在解锁设备后重试。
The Phone app container could not be opened for writing.	无法以写入方式打开“电话”应用容器。
The write failed. The original file was left unchanged.	写入失败，原文件未做改动。
The zip was opened, but no dialer keys were found.	已打开 zip 压缩包，但未找到拨号盘按键图片。
Width	宽度
Loopback Diagnostic	免 VPN 回环验证

Tap the buttons above to start.	点上面的按钮开始。
① Read-only: connect /var/run/lockdown.sock → QueryType → GetValue → StartService(CoreDeviceProxy)	① 只读：connect /var/run/lockdown.sock → QueryType → GetValue → StartService(CoreDeviceProxy)
② Pair: generate a classic PairingFile on-device (the trust-this-computer prompt appears; keep the device unlocked)	② 配对：设备本地生成经典 PairingFile（会弹「信任此电脑？」，需解锁）
③ Tunnel: StartSession → CoreDeviceProxy → CDTunnel handshake	③ 隧道：StartSession → CoreDeviceProxy → CDTunnel 握手
① Unix socket probe	① unix socket 探测
② Pair on device	② 设备本地配对
③ Open CoreDeviceProxy tunnel	③ 打开 CoreDeviceProxy 隧道
Everything runs on this device: no TCP 62078, no LocalDevVPN, no computer needed. The pairing file is written to Documents/unix_pairing.plist in the app container.	全部在本机完成：不经过 TCP 62078、不需要 LocalDevVPN、不需要电脑。配对文件写在 App 容器的 Documents/unix_pairing.plist。
Extended probe (TCP matrix / more paths / mach services)	扩展探测（TCP 矩阵 / 更多路径 / mach 服务）
Run this after ① gets EPERM: turn on Personal Hotspot first, then compare 172.20.10.1 with each local address.	① 被 EPERM 之后跑这个：先开个人热点，再看 172.20.10.1 与各本机地址的差别。
Export Log	导出日志
This build does not include the GXDeviceConsole native library.	本构建没有编译 GXDeviceConsole 原生库。
No pairing file yet: run ② Pair on device first.	还没有配对文件：先跑 ② 设备本地配对。
Expected path: %@	期望路径：%@
Extended Probe	扩展探测
Only mach services (1 s)	只测 mach 服务（1 秒）
Only 62078 variants (1 s)	只测 62078 变体（1 秒）
Only hotspot 172.20.10.1 (1 s)	只测热点 172.20.10.1（1 秒）
⑧ usbmuxd direct to 62078 (USB peer)	⑧ usbmuxd 直连 62078（USB peer）
⑩ Hardlink alias · v4-mapped 62078 (2 s)	⑩ 硬链接别名 · v4-mapped 62078（2 秒）
⑪ Relay 62078 through a local proxy (SOCKS5/HTTP)	⑪ 借本地代理转接 62078（SOCKS5/HTTP）
⑫ UPnP port mapping + WAN loopback (12 s hard timeout)	⑫ UPnP 端口映射 + WAN 回环（12 秒硬超时）
Router WAN IP (manual)	路由器 WAN IP（手动）
Loopback	回环
⑦ 62078 direct (sin_len=0 bypass)	⑦ 62078 直连（sin_len=0 绕过）
⑥ NAT-PMP hole punch + WAN loopback (TCP, 10 s)	⑥ NAT-PMP 打洞 + WAN 回环（TCP，10 秒）
⑤ worse_query escalation then lockdown.sock (1 s)	⑤ worse_query 扩权后连 lockdown.sock（1 秒）
④ Kernel controls /dev/pf · NECP · utun (1 s)	④ 内核控制 /dev/pf · NECP · utun（1 秒）
Testing…	正在测…
Full matrix	完整矩阵
Export Results	导出结果
Turn on Personal Hotspot before tapping, or 172.20.10.1 cannot be tested. Everything only does connect(); no application data is sent.	先开个人热点再点，才能测到 172.20.10.1。全部只做 connect()，不发业务数据。
(dlsym/bootstrap unavailable)	(dlsym/bootstrap 不可用)
0-Control	0-控制组
1.1.1.1:62078 control	1.1.1.1:62078 对照
12-second budget used up; aborted (completed items are kept)	12 秒预算用完，已中止（已跑完的条目保留）
4-62078 variants	4-62078变体
49152 was not mapped; NAT loopback cannot be tested	49152 没映射成功，NAT 回环测不了
5-Kernel controls	5-内核控制
62078 connected, but classic pairing/session is still needed for StartService	62078 通了，但还需要经典配对/会话才能 StartService
::ffff:%@:12345 control	::ffff:%@:12345 对照
HTTP control %@:%@ → 1.1.1.1:80	HTTP 对照 %@:%@ → 1.1.1.1:80
IGD discovery	IGD 发现
IGD control URL	IGD 控制 URL
SOCKS5 domain %@:62078	SOCKS5 域名 %@:62078
SOCKS5 handshake %@:%@	SOCKS5 握手 %@:%@
TCP connected; sending QueryType	TCP 已连上，发 QueryType
TCP connected	TCP 连上
TCP connected local=%@	TCP 连上 local=%@
TCP connected, source %@	TCP 连上，源 %@
TIMEOUT (packet went out; sandbox did not block)	TIMEOUT (包出去了，沙盒没拦)
%d common ports are all closed (the proxy only opened TUN; no local SOCKS/HTTP)	%d 个常见端口都没开（代理只开了 TUN，没有本地 SOCKS/HTTP）
bind/listen 127.0.0.1:0 failed	bind/listen 127.0.0.1:0 失败
connected (a TUN/middlebox is accepting all connections)	connected（有 TUN/中间层在接所有连接）
errno %d %@ (router does not support NAT loopback)	errno %d %@（路由器不支持 NAT 回环）
errno %d %@ (router has NAT loopback disabled)	errno %d %@（路由器没开 NAT 回环）
gw %@ external address	gw %@ 外部地址
map TCP %@:%d → local %d	map TCP %@:%d → 本机 %d
no response (router does not support NAT-PMP / blocked by firewall / not on this gateway)	no response (路由器不支持 NAT-PMP / 被防火墙拦 / 不在这个网关)
stat /var or readdir /var/run failed, errno %d	stat /var 或 readdir /var/run 失败 errno %d
unix connected	unix 已连上
unix connected |	unix 连上 |
→ RSD gate passed	→ RSD 门已过
→ gate passed %d	→ 门已过 %d
not a valid IPv4: %@	不是合法 IPv4：%@
proxy connects to this address → lockdownd treats it as a wireless peer	代理连这个地址 → lockdownd 按 wireless peer 放行
assumes 49152/62078 are already forwarded manually → this device	假定已手动转发 49152/62078 → 本机
%d items total, %d OK	共 %d 项，OK %d 项
External IP	外部 IP
Control 1.1.1.1:80	对照 1.1.1.1:80
Control 127.0.0.1:49152	对照 127.0.0.1:49152
Open ports	开放端口
Set wloc Gateway to %@, port 49152, and connect directly	把 wloc 的 Gateway 填 %@，端口 49152，直接连
Set wloc Gateway to %@ and connect directly (RSD)	把 wloc 的 Gateway 填 %@，直接连（RSD）
No WANIPConnection/WANPPPConnection found in the description	描述里没找到 WANIPConnection/WANPPPConnection
Local proxy ports	本地代理端口
Local IPv4	本机 IPv4
Local %@ %@	本机 %@ %@
No IGD response (no multicast entitlement, or the router has UPnP disabled)	没有 IGD 响应（没有 multicast entitlement，或路由器关了 UPnP）
No port answered the SOCKS5 handshake	没有端口回 SOCKS5 握手
No gateway reply: the router has NAT-PMP/UPnP disabled, or the gateway is not among these candidates	没有网关回包：路由器关了 NAT-PMP/UPnP，或网关不在这几个候选里
No non-lo0 address	没有非 lo0 地址
Target %@	目标 %@
Gateway candidates	网关候选
Gateway candidates %@	网关候选 %@
Gateway description	网关描述
Exceeded %d seconds; aborted and unlocked (completed items are kept)	超过 %d 秒，已中止并解锁（已跑完的条目保留）
Relay target %@ %@:62078	转接目标 %@ %@:62078
'''
entries = {}
for line in TRANSLATIONS.strip().splitlines():
    if not line.strip():
        continue
    key, value = line.split('\t', 1)
    entries[key] = {'localizations': {lang: {'stringUnit': {'state': 'translated', 'value': text}} for lang, text in [('en', key), ('zh-Hans', value)]}}
for translation_file in sorted((ROOT / 'localization').glob('*.json')):
    locale = translation_file.stem
    translations = json.loads(translation_file.read_text())
    missing = set(entries) - set(translations)
    if missing:
        raise ValueError(f'{locale}: missing {len(missing)} translations')
    for key in entries:
        entries[key]['localizations'][locale] = {'stringUnit': {'state': 'translated', 'value': translations[key]}}
(ROOT / 'GestaltX/Localizable.xcstrings').write_text(json.dumps({'sourceLanguage': 'en', 'strings': entries, 'version': '1.0'}, ensure_ascii=False, indent=2) + '\n')
print(f'Generated {len(entries)} strings in {len(next(iter(entries.values()))["localizations"])} locales.')
