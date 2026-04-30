# Hosts Editor
> Hosts 文件编辑器 - 基于 AutoHotkey v2.0

## 界面预览
![](images/img1.png)

## 功能特性
- 图形界面编辑 Hosts 文件
- 添加 IP 映射（快速添加功能）
- 刷新显示（读取最新 Hosts 内容）
- 保存更改
- 未保存更改提示
- UTF-8 编码支持
- 需要管理员权限
- 错误提示完善

## 快速开始

### 方法 1：直接使用
1. 下载 [Release](https://github.com/Zerin-emm/Hosts-Editor/releases) 中的 `Hosts-Editor_x64.exe`
2. 右键 → 以管理员身份运行

### 方法 2：从源码运行
1. 安装 [AutoHotkey v2](https://www.autohotkey.com/)
2. 克隆仓库：`git clone https://github.com/Zerin-emm/Hosts-Editor.git`
3. 右键 `AHK.ahk` → 以管理员身份运行


## 注意事项

- **需要管理员权限**（Hosts 文件位于系统目录）
- 默认编辑路径：`C:\Windows\System32\drivers\etc\hosts`
- 修改后即时生效，无需重启
- 请谨慎修改 Hosts 文件


## 开发环境

- AutoHotkey v2.0+
- Windows 10/11 x64
- 管理员权限

### 推荐编辑器
- [Visual Studio Code](https://code.visualstudio.com/) + [AHK++ 插件]
- 任意文本编辑器

## 常见问题

### Q: 提示"拒绝访问"？
A: 需要以管理员身份运行程序，Hosts 文件需要管理员权限才能修改。

### Q: 如何添加新的域名映射？
A: 点击「添加映射」按钮，输入 IP 地址和主机名，点击「添加」即可。

### Q: 如何刷新 Hosts 内容？
A: 点击「刷新显示」按钮可重新读取 Hosts 文件内容。

### Q: 不小心改错了怎么办？
A: 直接删除或修改错误的行，然后点击「保存更改」即可。

### Q: 有没有备份功能？
A: 建议修改前手动备份 Hosts 文件内容。


## 致谢
感谢所有贡献者！
