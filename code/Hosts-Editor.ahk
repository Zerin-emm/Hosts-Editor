#Requires AutoHotkey v2.0
#SingleInstance Off
#NoTrayIcon
;@Ahk2Exe-SetName        Hosts Editor
;@Ahk2Exe-SetVersion     1.0.0
;@Ahk2Exe-SetCompanyName Zerin
;@Ahk2Exe-SetCopyright   Copyright © 2026 Zerin
;@Ahk2Exe-SetDescription Hosts 文件编辑器
;@Ahk2Exe-SetLanguage    0x0804

; 检查是否以管理员权限运行
if (!A_IsAdmin) {
    ; 重新以管理员权限运行
    RunWait "*RunAs " A_ScriptFullPath
    ExitApp
}

; 全局变量
global hostsFile := "C:\Windows\System32\drivers\etc\hosts"
global lastHostsSize := 0
global addGuiOpened := false
global hasUnsavedChanges := false

; 创建GUI窗口
MyGui := Gui(, "Hosts Editor")
MyGui.SetFont("s14", "Microsoft YaHei")
myGui.Add("Text", "x10 y10 w460 h25", "Hosts 文件编辑器")
MyGui.SetFont("s12", "Microsoft YaHei")
MyGui.Add("Text", "x10 y42 w60 h20", "状态:")
statusText := MyGui.Add("Text", "x55 y42 w120 h20", "就绪")
MyGui.Add("Text", "x200 y42 w60 h20", "版本:")
MyGui.Add("Text", "x245 y42 w120 h20", "V1.0.0")
MyGui.Add("Text", "x325 y42 w60 h20", "GitHub:")
webLink := MyGui.Add("Text", "x392 y42 w80 h20 cBlue", "网页链接")
webLink.OnEvent("Click", (*) => Run("https://github.com/Zerin-emm/Hosts-Editor"))
MyGui.Add("Text", "x10 y70 w60 h20", "内容:")

MyGui.SetFont("s11", "Microsoft YaHei")
; Hosts 内容控件（使用 Edit 控件，支持编辑，背景色为 247,247,247）
hostsContent := MyGui.Add("Edit", "x10 y99 w440 h200 Multi VScroll Background0xFDFDFD")
; 监听内容变化事件
hostsContent.OnEvent("Change", OnHostsChange)

OnHostsChange(*) {
    global hasUnsavedChanges
    hasUnsavedChanges := true
}

; 功能按钮
MyGui.Add("Button", "x460 y99 w100 h50", "IP映射").OnEvent("Click", AddHost)
MyGui.Add("Button", "x460 y174 w100 h50", "刷新显示").OnEvent("Click", RefreshDisplay)
MyGui.Add("Button", "x460 y249 w100 h50", "保存更改").OnEvent("Click", SaveHosts)

; 窗口显示后，设置定时器
; 1. 50ms 后清除选择状态
SetTimer(ClearSelection, 50)

; 显示窗口（适配控件尺寸）
MyGui.Show("w570 h310")

; 读取初始 hosts 文件内容
ReadHostsFile()

; 清除选择状态的函数
ClearSelection() {
    global hostsContent
    hostsContent.SelStart := StrLen(hostsContent.Value)
    hostsContent.SelLength := 0
    SetTimer(ClearSelection, 0) ; 停止定时器
}

; 读取 hosts 文件的函数
ReadHostsFile() {
    global hostsFile, hostsContent
    
    ; 检查文件是否存在
    if (!FileExist(hostsFile)) {
        return
    }
    
    ; 读取整个文件内容
    try {
        hostsContentValue := FileRead(hostsFile, "UTF-8")
    } catch {
        return
    }
    
    ; 更新显示
    hostsContent.Value := hostsContentValue
    
    ; 立即清除选择状态
    hostsContent.SelStart := StrLen(hostsContent.Value)
    hostsContent.SelLength := 0
}

; IP映射按钮逻辑
AddHost(*) {
    ; 声明为全局变量
    global addGui, ipInput, hostInput, addGuiOpened, MyGui
    
    ; 禁用主窗口
    MyGui.Opt("-Disabled")
    MyGui.Opt("+Disabled")
    addGui := Gui("+Owner" . MyGui.Hwnd . " ", "IP映射")
    addGui.SetFont("s10", "Microsoft YaHei")
    addGui.Add("Text", "x20 y20 w80 h20", "IP地址:")
    ipInput := addGui.Add("Edit", "x100 y20 w200 h20")
    addGui.Add("Text", "x20 y50 w80 h20", "主机名:")
    hostInput := addGui.Add("Edit", "x100 y50 w200 h20")
    addButton := addGui.Add("Button", "x100 y90 w80 h25", "添加")
    cancelButton := addGui.Add("Button", "x200 y90 w80 h25", "取消")
    addButton.OnEvent("Click", AddButtonClick)
    cancelButton.OnEvent("Click", CancelButtonClick)
    ; 设置弹窗关闭事件
    addGui.OnEvent("Close", (*) => (addGuiOpened := false, MyGui.Opt("-Disabled"), MyGui.Opt("+AlwaysOnTop -AlwaysOnTop")))
    ; 标记弹窗已打开
    addGuiOpened := true
    addGui.Show("w350 h130")
}

AddButtonClick(*) {
    global addGui, ipInput, hostInput, hostsContent, addGuiOpened, hasUnsavedChanges, MyGui
    ip := ipInput.Value
    host := hostInput.Value
    
    ; 允许 IP 地址和主机名为空
    currentContent := hostsContent.Value
    ; 确保当前内容以换行符结尾
    if (SubStr(currentContent, -1) != "`n" && currentContent != "") {
        currentContent .= "`n"
    }
    newEntry := ip . " " . host . "`n"
    hostsContent.Value := currentContent . newEntry
    
    ; 标记为有未保存的更改
    hasUnsavedChanges := true
    
    ; 自动滚动到底部
    hostsContent.SelStart := StrLen(hostsContent.Value)
    hostsContent.SelLength := 0
    SendMessage(0x0115, 7, 0, hostsContent) ; WM_VSCROLL = 0x0115, SB_BOTTOM = 7
    
    addGuiOpened := false
    addGui.Destroy()
    MyGui.Opt("-Disabled")
    MyGui.Opt("+AlwaysOnTop -AlwaysOnTop")
}

CancelButtonClick(*) {
    global addGui, addGuiOpened, MyGui
    addGuiOpened := false
    addGui.Destroy()
    MyGui.Opt("-Disabled")
    MyGui.Opt("+AlwaysOnTop -AlwaysOnTop")
}

; 刷新显示按钮逻辑
RefreshDisplay(*) {
    global hostsFile, hostsContent
    hostsContent.Value := ""
    Sleep(100)
    ; 检查文件是否存在
    if (!FileExist(hostsFile)) {
        return
    }
    
    ; 读取整个文件内容
    try {
        hostsContentValue := FileRead(hostsFile, "UTF-8")
    } catch {
        return
    }
    
    ; 更新显示
    hostsContent.Value := hostsContentValue
}

; 保存更改 hosts 文件按钮逻辑
SaveHosts(*) {
    global hostsFile, hostsContent, statusText, hasUnsavedChanges
    
    try {
        ; 写入文件
        FileDelete(hostsFile)
        FileAppend(hostsContent.Value, hostsFile, "UTF-8")
        RefreshDisplay()
        ; 标记为已保存
        hasUnsavedChanges := false
        
        ; 更新状态
        statusText.Value := "保存更改成功"
        Sleep(500)
        statusText.Value := "就绪"
    } catch as e {
        statusText.Value := "保存更改失败"
        Sleep(500)
        statusText.Value := "就绪"
        DllCall("user32\MessageBox", "Ptr", MyGui.Hwnd, "Str", "保存更改失败`n`n错误信息: " . e.Message, "Str", "错误", "UInt", 0x10)
    }
}

SaveHostsSilently() {
    global hostsFile, hostsContent, hasUnsavedChanges
    
    try {
        FileDelete(hostsFile)
        FileAppend(hostsContent.Value, hostsFile, "UTF-8")
        hasUnsavedChanges := false
    } catch {
    }
}

; 关闭窗口退出程序
MyGui.OnEvent("Close", CloseGui)

CloseGui(*) {
    global hasUnsavedChanges
    
    ; 检查是否有未保存的更改
    if (hasUnsavedChanges) {
        result := DllCall("user32\MessageBox", "Ptr", MyGui.Hwnd, "Str", "有未保存的更改，是否保存？", "Str", "确认退出", "UInt", 0x44)
        
        if (result = 6) {
            SaveHostsSilently()
            ExitApp()
        } else if (result = 7) {
            ExitApp()
        }
    } else {
        ExitApp()
    }
}