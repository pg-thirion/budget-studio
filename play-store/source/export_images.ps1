# Export the existing logo and Flutter captures at Google Play's required colour depths.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$packRoot = Split-Path $PSScriptRoot -Parent
$repoRoot = Split-Path $packRoot -Parent
$graphicsRoot = Join-Path $packRoot 'graphics'
New-Item -ItemType Directory -Path $graphicsRoot -Force | Out-Null

function Export-Png([string]$Source, [string]$Destination, [int]$Width, [int]$Height, [bool]$Alpha) {
    $image = [System.Drawing.Image]::FromFile($Source)
    $format = if ($Alpha) { [System.Drawing.Imaging.PixelFormat]::Format32bppArgb } else { [System.Drawing.Imaging.PixelFormat]::Format24bppRgb }
    $bitmap = [System.Drawing.Bitmap]::new($Width, $Height, $format)
    $canvas = [System.Drawing.Graphics]::FromImage($bitmap)
    try {
        $canvas.Clear([System.Drawing.Color]::White)
        $canvas.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $canvas.DrawImage($image, 0, 0, $Width, $Height)
        $image.Dispose()
        $bitmap.Save($Destination, [System.Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $image.Dispose()
        $canvas.Dispose()
        $bitmap.Dispose()
    }
}

$logo = Join-Path $repoRoot 'mobile/assets/branding/ledger-logo.png'
Export-Png $logo (Join-Path $graphicsRoot 'app-icon-512.png') 512 512 $true
Copy-Item -LiteralPath $logo -Destination (Join-Path $graphicsRoot 'logo-master.png')
Get-ChildItem -LiteralPath (Join-Path $packRoot 'screenshots') -Recurse -Filter '*.png' | ForEach-Object {
    $dimensions = [System.Drawing.Image]::FromFile($_.FullName)
    $width = $dimensions.Width
    $height = $dimensions.Height
    $dimensions.Dispose()
    Export-Png $_.FullName $_.FullName $width $height $false
}
Write-Output 'Exported 512px RGBA icon, logo master and RGB screenshots.'
