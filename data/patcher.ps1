param(
    [string]$WorkDir = "",
    [string]$InputFile = "",
    [switch]$NoInteractive
)

$ErrorActionPreference = "Stop"
try {
    [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
    $OutputEncoding = New-Object System.Text.UTF8Encoding($false)
} catch {}

if ([string]::IsNullOrWhiteSpace($WorkDir)) {
    $WorkDir = Split-Path -Parent $PSScriptRoot
}
$WorkDir = $WorkDir.Trim('"').TrimEnd('\', '/')
$DataDir = $PSScriptRoot

$HASH_JP_CLEAN   = "E4BD981225F85628E9DB118E6C6591BEEF6D31EEE6389EA37674C455C39F9DFE"
$HASH_ENG_CLEAN  = "BC88239D0E297E8A1471B0EC4A97A585F6A439D888F72C6CC3B53C603B66D876"
$HASH_VI_TARGET  = "9B63BB410F2D3E6A52AB68B3814F714AD2D407164887C662F35147359B06F720"
$HASH_IPS_JP     = "A324951CE0A0722B1FA4FE07E692FD9BBD2B2BF0C1E4D4A257C13F96D86F005D"
$HASH_IPS_ENG    = "9DA412E44E19DCB8001D23DFFF077C753AA6282E08F53F40CF14CD0B85CBA4CF"
$OUTPUT_NAME     = "Goemon2_Tieng_Viet.sfc"

function Pause-IfInteractive {
    if (-not $NoInteractive) {
        Write-Host ""
        Write-Host "Bấm phím bất kỳ để đóng cửa sổ này..." -ForegroundColor DarkGray
        try {
            $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        } catch {
            Read-Host "Bấm Enter để đóng" | Out-Null
        }
    }
}

function Get-Sha256Hex {
    param([byte[]]$Bytes)
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $hash = $sha.ComputeHash($Bytes)
        return ([System.BitConverter]::ToString($hash) -replace '-', '').ToUpperInvariant()
    } finally {
        $sha.Dispose()
    }
}

function Inspect-RomBytes {
    param(
        [byte[]]$RawBytes,
        [string]$DisplayName
    )
    $len = $RawBytes.Length

    # 1. Kiểm tra bản không header (2MB Nhật / 4MB Anh / 4MB Việt)
    if ($len -eq 2097152 -or $len -eq 4194304) {
        $h = Get-Sha256Hex -Bytes $RawBytes
        if ($h -eq $HASH_JP_CLEAN) {
            return @{ Match = "JP"; CleanBytes = $RawBytes; DisplayName = $DisplayName; StrippedHeader = $false; Hash = $h }
        }
        if ($h -eq $HASH_ENG_CLEAN) {
            return @{ Match = "ENG"; CleanBytes = $RawBytes; DisplayName = $DisplayName; StrippedHeader = $false; Hash = $h }
        }
        if ($h -eq $HASH_VI_TARGET) {
            return @{ Match = "ALREADY_VI"; CleanBytes = $RawBytes; DisplayName = $DisplayName; StrippedHeader = $false; Hash = $h }
        }
    }

    # 2. Kiểm tra bản có header 512 byte (.smc / .sfc cũ) -> tự động bỏ header giúp người dùng
    if ($len -eq 2097664 -or $len -eq 4194816) {
        $cleanLen = $len - 512
        $clean = New-Object byte[] $cleanLen
        [System.Buffer]::BlockCopy($RawBytes, 512, $clean, 0, $cleanLen)
        $h = Get-Sha256Hex -Bytes $clean
        if ($h -eq $HASH_JP_CLEAN) {
            return @{ Match = "JP"; CleanBytes = $clean; DisplayName = $DisplayName; StrippedHeader = $true; Hash = $h }
        }
        if ($h -eq $HASH_ENG_CLEAN) {
            return @{ Match = "ENG"; CleanBytes = $clean; DisplayName = $DisplayName; StrippedHeader = $true; Hash = $h }
        }
        if ($h -eq $HASH_VI_TARGET) {
            return @{ Match = "ALREADY_VI"; CleanBytes = $clean; DisplayName = $DisplayName; StrippedHeader = $true; Hash = $h }
        }
    }

    return @{ Match = "UNKNOWN"; CleanBytes = $null; DisplayName = $DisplayName; StrippedHeader = $false; Length = $len }
}

function Scan-SingleFile {
    param([string]$FilePath)
    $results = New-Object System.Collections.ArrayList
    if (-not (Test-Path -LiteralPath $FilePath -PathType Leaf)) {
        return $results
    }
    $fi = Get-Item -LiteralPath $FilePath
    $ext = $fi.Extension.ToLowerInvariant()
    $romExts = @(".sfc", ".smc", ".fig", ".swc", ".rom")

    if ($romExts -contains $ext) {
        if ($fi.Length -gt 0 -and $fi.Length -le 16777216) {
            $bytes = [System.IO.File]::ReadAllBytes($fi.FullName)
            $info = Inspect-RomBytes -RawBytes $bytes -DisplayName $fi.Name
            $null = $results.Add($info)
        }
    } elseif ($ext -eq ".zip") {
        if ($fi.Length -gt 0 -and $fi.Length -le 33554432) {
            try {
                Add-Type -AssemblyName System.IO.Compression.FileSystem
                $zip = [System.IO.Compression.ZipFile]::OpenRead($fi.FullName)
                try {
                    foreach ($entry in $zip.Entries) {
                        $eExt = [System.IO.Path]::GetExtension($entry.Name).ToLowerInvariant()
                        if (($romExts -contains $eExt) -and $entry.Length -gt 0 -and $entry.Length -le 16777216) {
                            $stream = $entry.Open()
                            $ms = New-Object System.IO.MemoryStream
                            try {
                                $stream.CopyTo($ms)
                                $bytes = $ms.ToArray()
                            } finally {
                                $ms.Dispose()
                                $stream.Dispose()
                            }
                            $info = Inspect-RomBytes -RawBytes $bytes -DisplayName "$($fi.Name) ($($entry.Name))"
                            $null = $results.Add($info)
                        }
                    }
                } finally {
                    $zip.Dispose()
                }
            } catch {
                # Bỏ qua file zip lỗi hoặc đặt mật khẩu
            }
        }
    }
    return $results
}

function Apply-IpsPatch {
    param(
        [byte[]]$SourceBytes,
        [byte[]]$PatchBytes
    )
    if ($PatchBytes.Length -lt 8 -or
        $PatchBytes[0] -ne 0x50 -or $PatchBytes[1] -ne 0x41 -or
        $PatchBytes[2] -ne 0x54 -or $PatchBytes[3] -ne 0x43 -or
        $PatchBytes[4] -ne 0x48) {
        throw "File patch IPS không hợp lệ."
    }

    # Lượt 1: tính kích thước đầu ra lớn nhất
    $pos = 5
    $patchLen = $PatchBytes.Length
    $maxLen = $SourceBytes.Length
    $truncateLen = -1

    while ($pos -lt $patchLen) {
        if (($pos + 3) -le $patchLen -and
            $PatchBytes[$pos] -eq 0x45 -and $PatchBytes[$pos + 1] -eq 0x4F -and $PatchBytes[$pos + 2] -eq 0x46) {
            $pos += 3
            if (($pos + 3) -le $patchLen) {
                $truncateLen = ([int]$PatchBytes[$pos] -shl 16) -bor ([int]$PatchBytes[$pos + 1] -shl 8) -bor [int]$PatchBytes[$pos + 2]
            }
            break
        }
        $offset = ([int]$PatchBytes[$pos] -shl 16) -bor ([int]$PatchBytes[$pos + 1] -shl 8) -bor [int]$PatchBytes[$pos + 2]
        $pos += 3
        $size = ([int]$PatchBytes[$pos] -shl 8) -bor [int]$PatchBytes[$pos + 1]
        $pos += 2
        if ($size -eq 0) {
            $rleSize = ([int]$PatchBytes[$pos] -shl 8) -bor [int]$PatchBytes[$pos + 1]
            $pos += 3
            $endPos = $offset + $rleSize
        } else {
            $pos += $size
            $endPos = $offset + $size
        }
        if ($endPos -gt $maxLen) { $maxLen = $endPos }
    }

    $outLen = if ($truncateLen -ge 0) { $truncateLen } else { $maxLen }
    $out = New-Object byte[] $outLen
    $copyLen = [Math]::Min($SourceBytes.Length, $outLen)
    [System.Buffer]::BlockCopy($SourceBytes, 0, $out, 0, $copyLen)

    # Lượt 2: ghi dữ liệu patch
    $pos = 5
    while ($pos -lt $patchLen) {
        if (($pos + 3) -le $patchLen -and
            $PatchBytes[$pos] -eq 0x45 -and $PatchBytes[$pos + 1] -eq 0x4F -and $PatchBytes[$pos + 2] -eq 0x46) {
            break
        }
        $offset = ([int]$PatchBytes[$pos] -shl 16) -bor ([int]$PatchBytes[$pos + 1] -shl 8) -bor [int]$PatchBytes[$pos + 2]
        $pos += 3
        $size = ([int]$PatchBytes[$pos] -shl 8) -bor [int]$PatchBytes[$pos + 1]
        $pos += 2
        if ($size -eq 0) {
            $rleSize = ([int]$PatchBytes[$pos] -shl 8) -bor [int]$PatchBytes[$pos + 1]
            $val = $PatchBytes[$pos + 2]
            $pos += 3
            $limit = [Math]::Min($offset + $rleSize, $outLen)
            for ($k = $offset; $k -lt $limit; $k++) {
                $out[$k] = $val
            }
        } else {
            if ($offset -lt $outLen) {
                $writeLen = [Math]::Min($size, $outLen - $offset)
                [System.Buffer]::BlockCopy($PatchBytes, $pos, $out, $offset, $writeLen)
            }
            $pos += $size
        }
    }

    return ,$out
}

function Show-Banner {
    Write-Host ""
    Write-Host "==============================================================" -ForegroundColor Cyan
    Write-Host "   VIỆT HÓA GANBARE GOEMON 2 (SNES) - CÀI ĐẶT 1-CLICK" -ForegroundColor Yellow
    Write-Host "   Thực hiện bởi: Quán Game Xóm" -ForegroundColor Gray
    Write-Host "==============================================================" -ForegroundColor Cyan
    Write-Host ""
}

function Pick-FileWithDialog {
    try {
        Add-Type -AssemblyName System.Windows.Forms
        $dlg = New-Object System.Windows.Forms.OpenFileDialog
        $dlg.Title = "Chọn file game gốc Ganbare Goemon 2 (.sfc, .smc hoặc .zip)"
        $dlg.Filter = "File game SNES (*.sfc;*.smc;*.zip;*.fig;*.swc)|*.sfc;*.smc;*.zip;*.fig;*.swc|Tất cả file (*.*)|*.*"
        $dlg.InitialDirectory = $WorkDir
        if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            return $dlg.FileName
        }
    } catch {}
    return ""
}

Show-Banner

$allFound = New-Object System.Collections.ArrayList
$pickedViaInput = $false

if (-not [string]::IsNullOrWhiteSpace($InputFile)) {
    $cleanInput = $InputFile.Trim('"')
    if (Test-Path -LiteralPath $cleanInput -PathType Leaf) {
        $pickedViaInput = $true
        Write-Host "Đang kiểm tra file bạn chọn: $(Split-Path -Leaf $cleanInput)" -ForegroundColor Gray
        $scan = Scan-SingleFile -FilePath $cleanInput
        foreach ($item in $scan) { $null = $allFound.Add($item) }
    }
}

if (-not $pickedViaInput) {
    Write-Host "Đang tìm file game gốc trong thư mục này..." -ForegroundColor Gray
    $files = Get-ChildItem -LiteralPath $WorkDir -File | Where-Object {
        $_.Extension.ToLowerInvariant() -in @(".sfc", ".smc", ".fig", ".swc", ".rom", ".zip")
    }
    foreach ($f in $files) {
        $scan = Scan-SingleFile -FilePath $f.FullName
        foreach ($item in $scan) { $null = $allFound.Add($item) }
    }
}

# Tìm file phù hợp nhất (ưu tiên JP hoặc ENG gốc)
$selected = $null
foreach ($item in $allFound) {
    if ($item.Match -eq "JP" -or $item.Match -eq "ENG") {
        $selected = $item
        break
    }
}

# Nếu chưa tìm thấy file gốc ở thư mục hiện tại, cho phép chọn file từ nơi khác
if ($null -eq $selected -and -not $pickedViaInput) {
    $alreadyVi = $allFound | Where-Object { $_.Match -eq "ALREADY_VI" } | Select-Object -First 1
    $unknowns  = @($allFound | Where-Object { $_.Match -eq "UNKNOWN" })

    if ($null -ne $alreadyVi -and $unknowns.Count -eq 0) {
        Write-Host "File '$($alreadyVi.DisplayName)' ĐÃ LÀ BẢN VIỆT HÓA MỚI NHẤT RỒI!" -ForegroundColor Green
        Write-Host "Bạn chỉ cần mở file này bằng giả lập SNES (Snes9x, Mesen, RetroArch...) để chơi ngay nhé." -ForegroundColor White
        Pause-IfInteractive
        exit 0
    }

    if ($unknowns.Count -gt 0) {
        Write-Host "Đã thấy file game nhưng CHƯA ĐÚNG PHIÊN BẢN GỐC:" -ForegroundColor Yellow
        foreach ($u in $unknowns) {
            Write-Host "  - $($u.DisplayName)" -ForegroundColor DarkYellow
        }
        Write-Host ""
    } else {
        Write-Host "Chưa thấy file game gốc nào trong thư mục này!" -ForegroundColor Yellow
        Write-Host ""
    }

    Write-Host "CÁCH LÀM CỰC ĐƠN GIẢN:" -ForegroundColor White
    Write-Host "  1. Tìm tải file game gốc SNES bản Nhật:" -ForegroundColor White
    Write-Host "     Ganbare Goemon 2 - Kiteretsu Shougun Magginesu (Japan)" -ForegroundColor Cyan
    Write-Host "     (Đuôi .sfc, .smc hoặc để nguyên .zip đều được!)" -ForegroundColor Gray
    Write-Host "  2. Copy file đó thả vào ĐÚNG thư mục này." -ForegroundColor White
    Write-Host "  3. Bấm đúp lại vào BAM_VAO_DAY_DE_VIET_HOA.bat là xong!" -ForegroundColor White

    if (-not $NoInteractive) {
        Write-Host ""
        $ans = Read-Host "Hoặc bạn muốn chọn file game đang để ở thư mục khác trên máy không? (Gõ Y rồi Enter để chọn, bấm Enter để thoát)"
        if ($ans -match '^[Yy]') {
            $chosen = Pick-FileWithDialog
            if (-not [string]::IsNullOrWhiteSpace($chosen)) {
                $scan = Scan-SingleFile -FilePath $chosen
                foreach ($item in $scan) {
                    if ($item.Match -eq "JP" -or $item.Match -eq "ENG") {
                        $selected = $item
                        break
                    }
                    if ($item.Match -eq "ALREADY_VI") {
                        Write-Host ""
                        Write-Host "File bạn chọn ĐÃ LÀ BẢN VIỆT HÓA MỚI NHẤT RỒI!" -ForegroundColor Green
                        Pause-IfInteractive
                        exit 0
                    }
                }
                if ($null -eq $selected) {
                    Write-Host ""
                    Write-Host "Rất tiếc, file bạn vừa chọn không đúng bản gốc Ganbare Goemon 2 (Japan) hoặc bản tiếng Anh v3." -ForegroundColor Red
                    Pause-IfInteractive
                    exit 1
                }
            } else {
                exit 1
            }
        } else {
            exit 1
        }
    } else {
        exit 1
    }
}

if ($null -eq $selected) {
    $alreadyVi = $allFound | Where-Object { $_.Match -eq "ALREADY_VI" } | Select-Object -First 1
    if ($null -ne $alreadyVi) {
        Write-Host "File '$($alreadyVi.DisplayName)' ĐÃ LÀ BẢN VIỆT HÓA MỚI NHẤT RỒI!" -ForegroundColor Green
        Pause-IfInteractive
        exit 0
    }
    Write-Host "File này không đúng bản gốc Ganbare Goemon 2 (Japan) hoặc bản tiếng Anh v3." -ForegroundColor Red
    Write-Host "Hãy tìm đúng bản: Ganbare Goemon 2 - Kiteretsu Shougun Magginesu (Japan).sfc" -ForegroundColor Yellow
    Pause-IfInteractive
    exit 1
}

# Đã tìm thấy ROM hợp lệ -> tiến hành vá!
$sourceLabel = if ($selected.Match -eq "JP") { "Bản gốc tiếng Nhật" } else { "Bản tiếng Anh v3" }
Write-Host "Đã nhận diện: $($selected.DisplayName) [$sourceLabel]" -ForegroundColor Green
if ($selected.StrippedHeader) {
    Write-Host "  (Tự động xử lý định dạng file cũ có header -> bạn không cần chỉnh gì thêm)" -ForegroundColor DarkCyan
}

$ipsName = if ($selected.Match -eq "JP") { "Goemon2_VI_from_JP.ips" } else { "Goemon2_VI_from_ENG.ips" }
$expectedIpsHash = if ($selected.Match -eq "JP") { $HASH_IPS_JP } else { $HASH_IPS_ENG }
$ipsPath = Join-Path $DataDir $ipsName

if (-not (Test-Path -LiteralPath $ipsPath -PathType Leaf)) {
    Write-Host "Thiếu file dữ liệu patch: data\$ipsName" -ForegroundColor Red
    Write-Host "Hãy tải lại và giải nén đầy đủ gói Việt hóa nhé!" -ForegroundColor Yellow
    Pause-IfInteractive
    exit 1
}

Write-Host "Đang tạo bản Việt hóa (chỉ mất khoảng 1 giây)..." -ForegroundColor Cyan
$patchBytes = [System.IO.File]::ReadAllBytes($ipsPath)
$actualIpsHash = Get-Sha256Hex -Bytes $patchBytes
if ($actualIpsHash -ne $expectedIpsHash) {
    Write-Host "File patch data\$ipsName bị lỗi hoặc hỏng khi tải về. Hãy tải lại gói Việt hóa!" -ForegroundColor Red
    Pause-IfInteractive
    exit 1
}

$outBytes = Apply-IpsPatch -SourceBytes $selected.CleanBytes -PatchBytes $patchBytes
$outHash = Get-Sha256Hex -Bytes $outBytes

if ($outHash -ne $HASH_VI_TARGET) {
    Write-Host "Có lỗi bất ngờ khi kiểm tra file đầu ra. Vui lòng thử tải lại gói patch!" -ForegroundColor Red
    Pause-IfInteractive
    exit 1
}

$outPath = Join-Path $WorkDir $OUTPUT_NAME
[System.IO.File]::WriteAllBytes($outPath, $outBytes)

Write-Host ""
Write-Host "==============================================================" -ForegroundColor Green
Write-Host "   THÀNH CÔNG! ĐÃ TẠO XONG GAME TIẾNG VIỆT!" -ForegroundColor Green
Write-Host "==============================================================" -ForegroundColor Green
Write-Host ""
Write-Host "  File game mới của bạn: $OUTPUT_NAME" -ForegroundColor Yellow
Write-Host "  Nằm tại: $outPath" -ForegroundColor Gray
Write-Host ""
Write-Host "  CÁCH CHƠI:" -ForegroundColor White
Write-Host "  - Mở trình giả lập SNES (Snes9x, Mesen, RetroArch...)" -ForegroundColor White
Write-Host "  - Chọn mở file: $OUTPUT_NAME" -ForegroundColor Cyan
Write-Host "  - Lưu ý nhỏ: Hãy chơi mới từ đầu (đừng tải file save-state cũ" -ForegroundColor Gray
Write-Host "    của bản Nhật/Anh kẻo bị lỗi hiển thị chữ nhé!)." -ForegroundColor Gray
Write-Host ""
Write-Host "  Chúc bạn chơi game vui vẻ! — Quán Game Xóm" -ForegroundColor Magenta

if (-not $NoInteractive) {
    try {
        Start-Process explorer.exe -ArgumentList "/select,`"$outPath`""
    } catch {}
}

Pause-IfInteractive
exit 0
