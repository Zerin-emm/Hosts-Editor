#Requires AutoHotkey v2.0
#SingleInstance Off
#NoTrayIcon
;@Ahk2Exe-SetName        File Split/Merge Tool
;@Ahk2Exe-SetVersion     1.0.0
;@Ahk2Exe-SetCompanyName Zerin
;@Ahk2Exe-SetCopyright   Copyright © 2026 Zerin
;@Ahk2Exe-SetDescription 文件拆分合并工具
;@Ahk2Exe-SetLanguage    0x0804

DllCall("SetProcessDPIAware")

global TargetFile := ""
global SizeValue := 100
global SizeUnit := "MB"
global StatusText := "就绪"
global LastSplitFile := ""

mainGui := Gui()
mainGui.Title := "File Split/Merge Tool"
mainGui.BackColor := "0xF0F0F0"

mainGui.SetFont("s16", "Microsoft YaHei")
mainGui.Add("Text", "x15 y10 w460 ", "文件拆分合并工具-enc")

mainGui.SetFont("s13", "Microsoft YaHei")
mainGui.Add("Text", "x15 y50 w100 h25", "目标文件:")
mainGui.SetFont("s12", "Microsoft YaHei")
TargetFileEdit := mainGui.Add("Edit", "x95 y50 w350 h25")
mainGui.SetFont("s13", "Microsoft YaHei")
BrowseButton := mainGui.Add("Button", "x450 y50 w50 h25 Center", "浏览")

mainGui.Add("Text", "x15 y100 w485 h1 BackgroundC0C0C0")
mainGui.Add("Text", "x15 y120 w150 h25", "按最大尺寸拆分:")
SizeValueEdit := mainGui.Add("Edit", "x167 y120 w100 h28 Number", "100")
mainGui.SetFont("s12", "Microsoft YaHei")
SizeUnitDDL := mainGui.Add("DDL", "x278 y120 w80 h100", ["KB", "MB", "GB"])
SizeUnitDDL.Choose(2)
SizeUnitDDL.Choose(2)
mainGui.SetFont("s13", "Microsoft YaHei")
SplitButton := mainGui.Add("Button", "x15 y170 w100 h30 Center", "拆分文件")
MergeButton := mainGui.Add("Button", "x137 y170 w100 h30 Center", "合并文件")

mainGui.Add("Text", "x15 y220 w60 h25", "状态:")
StatusLabel := mainGui.Add("Text", "x61 y220 w600 h25", "就绪")

mainGui.Add("Text", "x15 y260 w450 h25", "提示: 点击浏览选择 .1.enc 后缀文件以合并文件")

webLink := MainGui.Add("Text", "x435 y260 w80 h25 cBlue", "GitHub")
webLink.OnEvent("Click", (*) => Run("https://github.com/Zerin-emm/FileSplitMergeTool"))
BrowseButton.OnEvent("Click", BrowseFile)
SplitButton.OnEvent("Click", SplitFile)
MergeButton.OnEvent("Click", MergeFile)

mainGui.Show("w520 h300")

BrowseFile(*) {
    global TargetFile, TargetFileEdit, StatusLabel
    selectedFile := FileSelect(1, , "选择文件", "所有文件 (*.*)")
    if (selectedFile != "") {
        TargetFile := selectedFile
        TargetFileEdit.Value := TargetFile
        SplitPath TargetFile, &fileName
        StatusLabel.Value := "已选择文件: " . fileName
    }
}

OpenOutputFolder(*) {
    global TargetFile, LastSplitFile, StatusLabel
    
    targetPath := (LastSplitFile != "" && FileExist(LastSplitFile)) ? LastSplitFile : TargetFile
    
    if (targetPath = "" || !FileExist(targetPath)) {
        MsgBox("请先拆分或选择一个文件", "错误", "OK Iconx")
        StatusLabel.Value := "错误: 请先拆分或选择一个文件"
        return
    }
    
    try {
        Run("explorer.exe /select," . targetPath)
        MsgBox("已打开输出文件夹", "成功", "OK Iconi")
        StatusLabel.Value := "已打开输出文件夹"
    } catch Error as err {
        StatusLabel.Value := "错误: " . err.Message
    }
}

SplitFile(*) {
    global TargetFile, SizeValueEdit, SizeUnitDDL, StatusLabel, LastSplitFile

    if (TargetFile = "" || !FileExist(TargetFile)) {
        MsgBox("请先选择一个有效的文件", "错误", "OK Iconx")
        StatusLabel.Value := "错误: 请先选择一个有效的文件"
        return
    }

    SizeValue := SizeValueEdit.Value
    SizeUnit := SizeUnitDDL.Text

    if (SizeValue = "" || SizeValue <= 0) {
        MsgBox("文件大小必须大于0", "错误", "OK Iconx")
        StatusLabel.Value := "错误: 文件大小必须大于0"
        return
    }

    StatusLabel.Value := "正在拆分文件..."
    SplitPath TargetFile, &fileName, &fileDir, &fileExt, &fileNameNoExt

    chunkSize := GetChunkSize(SizeValue, SizeUnit)
    fileSize := FileGetSize(TargetFile)

    if (chunkSize >= fileSize) {
        MsgBox("拆分大小大于等于原文件大小", "错误", "OK Iconx")
        StatusLabel.Value := "错误: 拆分大小大于等于原文件大小"
        return
    }

    try {
        inputFile := FileOpen(TargetFile, "r-d")
        partIndex := 1

        while (!inputFile.AtEOF) {
            chunkData := Buffer(chunkSize)
            bytesRead := inputFile.RawRead(chunkData, chunkSize)
            if (bytesRead = 0)
                break

            outputPath := fileDir . "\" . fileName . "." . partIndex . ".enc"
            outputFile := FileOpen(outputPath, "w-d")
            outputFile.RawWrite(chunkData, bytesRead)
            outputFile.Close()

            partIndex++
        }

        inputFile.Close()
        LastSplitFile := fileDir . "\" . fileName . ".1.enc"
        StatusLabel.Value := "成功拆分为 " . (partIndex - 1) . " 个文件"
        MsgBox("拆分完成", "成功", "OK Iconi")
        Sleep 200
        Run("explorer.exe /select," . LastSplitFile)
    } catch Error as err {
        StatusLabel.Value := "错误: " . err.Message
    }
}

MergeFile(*) {
    global TargetFile, StatusLabel

    if (TargetFile = "" || !FileExist(TargetFile)) {
        MsgBox("请先选择一个有效的文件", "错误", "OK Iconx")
        StatusLabel.Value := "错误: 请先选择一个有效的文件"
        return
    }

    if (!InStr(TargetFile, ".1.enc")) {
        MsgBox("请选择 .1.enc 文件进行合并", "错误", "OK Iconx")
        StatusLabel.Value := "错误: 请选择 .1.enc 文件进行合并"
        return
    }

    StatusLabel.Value := "正在合并文件..."
    SplitPath TargetFile, &fileName, &fileDir

    originalFileName := StrReplace(fileName, ".1.enc", "")
    
    outputPath := fileDir . "\" . originalFileName

    if (FileExist(outputPath)) {
        dotPos := InStr(originalFileName, ".", , -1)
        if (dotPos > 0) {
            nameWithoutExt := SubStr(originalFileName, 1, dotPos - 1)
            ext := SubStr(originalFileName, dotPos)
            outputPath := fileDir . "\" . nameWithoutExt . "_merged" . ext
        } else {
            outputPath := fileDir . "\" . originalFileName . "_merged"
        }
    }

    try {
        outputFile := FileOpen(outputPath, "w-d")
        partCount := 0

        Loop {
            partPath := fileDir . "\" . originalFileName . "." . A_Index . ".enc"
            if (!FileExist(partPath))
                break

            partFile := FileOpen(partPath, "r-d")
            partFileSize := FileGetSize(partPath)
            partData := Buffer(partFileSize)
            bytesRead := partFile.RawRead(partData, partFileSize)
            partFile.Close()

            outputFile.RawWrite(partData, bytesRead)
            partCount++
        }

        outputFile.Close()

        if (partCount < 2) {
            FileDelete(outputPath)
            MsgBox("未找到足够的拆分文件", "错误", "OK Iconx")
            StatusLabel.Value := "错误: 未找到足够的拆分文件"
        } else {
            SplitPath outputPath, &mergedFileName
            StatusLabel.Value := "成功合并为 " . mergedFileName
            MsgBox("合并完成", "成功", "OK Iconi")
            Sleep 200
            Run("explorer.exe /select," . outputPath)
        }
    } catch Error as err {
        StatusLabel.Value := "错误: " . err.Message
    }
}

GetChunkSize(value, unit) {
    value := Integer(value)
    switch unit {
        case "KB":
            return value * 1024
        case "MB":
            return value * 1024 * 1024
        case "GB":
            return value * 1024 * 1024 * 1024
        default:
            return value * 1024 * 1024
    }
}