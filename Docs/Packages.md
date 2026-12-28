# MangUI 1216 安装与升级

保留 MangUI 核心目录。框体、监控、辅助、首领时间轴分别安装同级的 MangUI_Frames、MangUI_Monitors、MangUI_Utilities、MangUI_Boss。请使用与核心版本一致的插件。升级或新增目录后完全退出并重启客户端。

开发目录中的 Packages 下各文件夹分别对应 AddOns 下的同名目录。核心部署范围为 Code、Assets、Libs、Docs、MangUI.toc 及原有 Bindings.xml。功能插件按各自 TOC 加载，最后注册。不要将 Packages 放入游戏内的 MangUI 子目录。更新版本时须同步更新五份 TOC、各子插件版本检查及注册版本。

旧角色继续使用 MangUI 的账号和角色存档。共享配置层负责完整配置的迁移、默认值、验证及导入导出。缺少功能插件时只过滤渲染及编辑入口，保留配置。资源继续保存旧逻辑路径，显示时映射至功能插件。无需删除 WTF。

语音模块使用 MangUI_ClassVoice 目录。人声增强支持六端，音频由 MangUI Voice Pack 提供。通用语音提示和职业语音提示仅在无限服显示。
