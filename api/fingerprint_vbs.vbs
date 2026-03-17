' ============================================================
' fingerprint_vbs.vbs – VBScript COM Bridge to ZKTeco biokey.ocx
' Runs from: fingerprint_capture.php via exec()
' ============================================================

On Error Resume Next

Function InitBiokey()
    Set objBiokey = CreateObject("ZKFPEngX.ZKFPEnrollment")
    If Err.Number <> 0 Then
        WScript.Echo "{""success"":false,""error"":""Failed to create biokey.ocx: " & Err.Description & """}"
        WScript.Quit(1)
    End If
    
    ' Initialize the device
    iRet = objBiokey.InitEngine
    If iRet = 0 Then
        WScript.Echo "{""success"":true,""devices"":1,""message"":""Device initialized""}"
    Else
        WScript.Echo "{""success"":false,""error"":""InitEngine failed with code " & iRet & """}"
        WScript.Quit(1)
    End If
End Function

Function CaptureFinger(iTimeout)
    Set objBiokey = CreateObject("ZKFPEngX.ZKFPEnrollment")
    If Err.Number <> 0 Then
        WScript.Echo "{""success"":false,""error"":""Failed to create biokey.ocx""}"
        WScript.Quit(1)
    End If
    
    Dim fpImage, fpTemplate
    iRet = objBiokey.AcquireFingerprint(fpImage, fpTemplate)
    
    If iRet = 0 And fpTemplate <> "" Then
        ' Convert template to hex string
        hexTemplate = ""
        For i = 1 To Len(fpTemplate)
            hexTemplate = hexTemplate & Right("0" & Hex(Asc(Mid(fpTemplate, i, 1))), 2)
        Next
        WScript.Echo "{""success"":true,""template"":""" & hexTemplate & """}"
    Else
        WScript.Echo "{""success"":false,""error"":""Failed to capture fingerprint: code " & iRet & """}"
        WScript.Quit(1)
    End If
End Function

Function VerifyTemplate(refTemplate, newTemplate)
    Set objBiokey = CreateObject("ZKFPEngX.ZKFPEnrollment")
    If Err.Number <> 0 Then
        WScript.Echo "{""success"":false,""error"":""Failed to create biokey.ocx""}"
        WScript.Quit(1)
    End If
    
    ' Convert hex strings back to binary
    Dim refBin, newBin
    refBin = HexStringToBinary(refTemplate)
    newBin = HexStringToBinary(newTemplate)
    
    Dim score
    iRet = objBiokey.Match(refBin, newBin, score)
    
    If iRet = 0 Then
        WScript.Echo "{""success"":true,""score"":" & score & "}"
    Else
        WScript.Echo "{""success"":false,""error"":""Match failed: code " & iRet & """}"
        WScript.Quit(1)
    End If
End Function

Function HexStringToBinary(hexStr)
    Dim binary
    binary = ""
    For i = 1 To Len(hexStr) Step 2
        binary = binary & Chr(CLng("&H" & Mid(hexStr, i, 2)))
    Next
    HexStringToBinary = binary
End Function

' Main execution
action = WScript.Arguments(0)

If action = "init" Then
    InitBiokey()
ElseIf action = "capture" Then
    timeout = 15000
    If WScript.Arguments.Count > 1 Then timeout = CLng(WScript.Arguments(1))
    CaptureFinger(timeout)
ElseIf action = "verify" Then
    If WScript.Arguments.Count < 3 Then
        WScript.Echo "{""success"":false,""error"":""Missing arguments""}"
        WScript.Quit(1)
    End If
    VerifyTemplate WScript.Arguments(1), WScript.Arguments(2)
Else
    WScript.Echo "{""success"":false,""error"":""Unknown action""}"
    WScript.Quit(1)
End If
