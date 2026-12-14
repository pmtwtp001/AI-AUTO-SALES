$src = 'C:\Users\jorda\.cursor\projects\c-Users-jorda-OneDrive-realdemo-AI-auto-sales\assets\m-8c81e0ae-7ab1-4ed1-9345-bf6e111fa5f9.jpg'
$dataDir = 'c:\Users\jorda\OneDrive\桌面\realdemo\AI-auto-sales\data'
$outPng = Join-Path $dataDir 'm.png'

Add-Type -AssemblyName System.Drawing

$bmp = [System.Drawing.Bitmap]::FromFile($src)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

# 1024×944：白字「富邦保險紀錄保持人」約 x=88..419, y=800..828；紅底約 y=805..819
$textRect = [System.Drawing.Rectangle]::FromLTRB(84, 802, 424, 822)

$baseColor = $bmp.GetPixel(320, 812)
$g.FillRectangle((New-Object System.Drawing.SolidBrush $baseColor), $textRect)

$fontSize = 21.0
$bold = [System.Drawing.FontStyle]::Bold
$unit = [System.Drawing.GraphicsUnit]::Pixel
$font = New-Object System.Drawing.Font('Microsoft JhengHei', $fontSize, $bold, $unit)
$brushText = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
$sf = New-Object System.Drawing.StringFormat
$sf.Alignment = [System.Drawing.StringAlignment]::Center
$sf.LineAlignment = [System.Drawing.StringAlignment]::Center
$rectF = New-Object System.Drawing.RectangleF(
    [single]$textRect.X,
    [single]$textRect.Y,
    [single]$textRect.Width,
    [single]$textRect.Height
)
$g.DrawString('保險紀錄保持人', $font, $brushText, $rectF, $sf)

$g.Dispose()
$bmp.Save($outPng, [System.Drawing.Imaging.ImageFormat]::Png)

$targetW = 1200
$targetH = 630
$enc = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$ep = New-Object System.Drawing.Imaging.EncoderParameters(1)
$ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter(
    [System.Drawing.Imaging.Encoder]::Quality, 95L
)

$srcImg = [System.Drawing.Image]::FromFile($outPng)
$scale = [Math]::Min($targetW / $srcImg.Width, $targetH / $srcImg.Height)
$newW = [int][Math]::Round($srcImg.Width * $scale)
$newH = [int][Math]::Round($srcImg.Height * $scale)
$x = [int](($targetW - $newW) / 2)
$y = [int](($targetH - $newH) / 2)
$og = New-Object System.Drawing.Bitmap($targetW, $targetH)
$ogG = [System.Drawing.Graphics]::FromImage($og)
$ogG.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$ogG.Clear([System.Drawing.Color]::White)
$ogG.DrawImage($srcImg, $x, $y, $newW, $newH)
$ogPath = Join-Path $dataDir 'share-og.jpg'
$ogG.Dispose()
$srcImg.Dispose()
$og.Save($ogPath, $enc, $ep)
$og.Dispose()
$bmp.Dispose()

Write-Host "Updated $outPng and $ogPath"