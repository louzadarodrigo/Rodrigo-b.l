Add-Type -AssemblyName System.Drawing
$inPath = "c:\Users\Felipe\Desktop\Raizes\assets\logo.png"
$outPath = "c:\Users\Felipe\Desktop\Raizes\assets\logo_transparent.png"

try {
    $img = [System.Drawing.Image]::FromFile($inPath)
    $bmp = New-Object System.Drawing.Bitmap($img)
    $img.Dispose()

    $w = $bmp.Width
    $h = $bmp.Height

    $queue = New-Object System.Collections.Generic.Queue[System.Drawing.Point]

    function IsBg($c) {
        return ($c.R -gt 220 -and $c.G -gt 220 -and $c.B -gt 220 -and $c.A -gt 0)
    }

    for ($x=0; $x -lt $w; $x++) {
        if (IsBg $bmp.GetPixel($x, 0)) { $queue.Enqueue((New-Object System.Drawing.Point($x, 0))) }
        if (IsBg $bmp.GetPixel($x, ($h-1))) { $queue.Enqueue((New-Object System.Drawing.Point($x, ($h-1)))) }
    }
    for ($y=0; $y -lt $h; $y++) {
        if (IsBg $bmp.GetPixel(0, $y)) { $queue.Enqueue((New-Object System.Drawing.Point(0, $y))) }
        if (IsBg $bmp.GetPixel(($w-1), $y)) { $queue.Enqueue((New-Object System.Drawing.Point(($w-1), $y))) }
    }

    $visited = New-Object 'bool[,]' $w, $h

    while ($queue.Count -gt 0) {
        $pt = $queue.Dequeue()
        $x = $pt.X
        $y = $pt.Y

        if ($x -lt 0 -or $x -ge $w -or $y -lt 0 -or $y -ge $h) { continue }
        if ($visited[$x, $y]) { continue }
        $visited[$x, $y] = $true

        $c = $bmp.GetPixel($x, $y)
        if (IsBg $c) {
            $bmp.SetPixel($x, $y, [System.Drawing.Color]::Transparent)
            $queue.Enqueue((New-Object System.Drawing.Point(($x-1), $y)))
            $queue.Enqueue((New-Object System.Drawing.Point(($x+1), $y)))
            $queue.Enqueue((New-Object System.Drawing.Point($x, ($y-1))))
            $queue.Enqueue((New-Object System.Drawing.Point($x, ($y+1))))
        }
    }

    $bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Move-Item -Force $outPath $inPath
    Write-Host "Success"
} catch {
    Write-Host "Error: $_"
}