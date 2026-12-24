; video.ahk - Record a screen region to MP4 with ffmpeg (functions only)

; Start recording the region between two screen corners (x1,y1 = top left)
StartRecording(x1, y1, x2, y2) {
	global ffmpegPath, screenshotFolder, captureCursor, resizeNextScreenshotBy, recordingPid, recordingFile

	; gdigrab rejects regions outside the desktop, and maximized windows extend beyond it
	SysGet, vL, 76
	SysGet, vT, 77
	SysGet, vW, 78
	SysGet, vH, 79
	x1 := Max(x1, vL)
	y1 := Max(y1, vT)
	x2 := Min(x2, vL + vW)
	y2 := Min(y2, vT + vH)

	; yuv420p needs even dimensions
	w := (x2 - x1) // 2 * 2
	h := (y2 - y1) // 2 * 2
	if (w < 16 || h < 16) {
		ToolTip, Region is too small to record
		return
	}

	FileCreateDir, %screenshotFolder%
	FormatTime, timestamp, , yyyy_MM_dd_HH_mm_ss
	recordingFile := screenshotFolder . "\" . timestamp . ".mp4"

	scale := ""
	if (resizeNextScreenshotBy > 1)
		scale := " -vf scale=" . Floor(w / resizeNextScreenshotBy / 2) * 2 . ":" . Floor(h / resizeNextScreenshotBy / 2) * 2

	cmd := """" . ffmpegPath . """ -hide_banner -loglevel error -y -f gdigrab -framerate 30"
		. " -draw_mouse " . captureCursor . " -show_region 1"
		. " -offset_x " . x1 . " -offset_y " . y1 . " -video_size " . w . "x" . h . " -i desktop" . scale
		. " -c:v libx264 -preset veryfast -crf 23 -pix_fmt yuv420p -movflags +faststart """ . recordingFile . """"

	ToolTip
	Run, %cmd%, , Hide UseErrorLevel, recordingPid
	if (ErrorLevel = "ERROR") {
		recordingPid := 0
		MsgBox, 16, Error, Could not start ffmpeg: %ffmpegPath%`n`nInstall ffmpeg or set FfmpegPath in the [General] section of settings.ini.
		return
	}

	; ErrorLevel 0 = process closed. recordingPid is 0 if the user already stopped the recording.
	Process, WaitClose, %recordingPid%, 1
	if (!ErrorLevel && recordingPid) {
		recordingPid := 0
		MsgBox, 16, Error, ffmpeg could not record this region.`n`nFile: %recordingFile%
	}
}

; End ffmpeg with Ctrl+C so it finalizes the file. A killed ffmpeg leaves an unplayable MP4.
StopFfmpeg() {
	global recordingPid
	if (!recordingPid)
		return
	pid := recordingPid
	recordingPid := 0

	if (DllCall("AttachConsole", "uint", pid)) {
		DllCall("SetConsoleCtrlHandler", "ptr", 0, "int", 1)  ; do not end this script too
		DllCall("GenerateConsoleCtrlEvent", "uint", 0, "uint", 0)
	}
	Process, WaitClose, %pid%, 10
	if (ErrorLevel)
		Process, Close, %pid%
	DllCall("FreeConsole")
	DllCall("SetConsoleCtrlHandler", "ptr", 0, "int", 0)
}

; Stop recording, then upload the file or put it on the clipboard
StopRecording() {
	global recordingFile, uploadAfterCapture, lastUploadedUrl, pendingOcrText, actionTooltipDuration

	ToolTip, Saving recording...
	StopFfmpeg()

	FileGetSize, size, %recordingFile%
	if (!size) {
		ToolTip
		MsgBox, 16, Error, Recording failed, no video was saved.`n`nFile: %recordingFile%
		return
	}

	lastUploadedUrl := recordingFile
	pendingOcrText := ""
	if (uploadAfterCapture = 1) {
		ToolTip, Uploading...
		UploadFile(recordingFile, 0)  ; sets lastUploadedUrl and the clipboard on FTP success
	} else {
		psPath := StrReplace(recordingFile, "'", "''")
		RunWait, powershell.exe -NoProfile -Command "Set-Clipboard -LiteralPath '%psPath%'", , Hide UseErrorLevel
	}

	ToolTip, Recording saved!`n%lastUploadedUrl%`n`nPress o to open`nPress Esc to dismiss
	Hotkey, o, OpenLastUrl, On
	Hotkey, Escape, CancelActionTooltip, On
	SetTimer, ClearActionTooltip, -%actionTooltipDuration%
}
