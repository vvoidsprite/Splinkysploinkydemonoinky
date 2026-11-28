# Decodes the owner's reference GIFs (asset refereces/*.gif) into numbered PNG frames and prints their
# frame timings. Windows PowerShell only (uses System.Drawing). Pass the output folder as -Out.
# Then run scripts/tools/make_journal_book_frames.gd with that folder.
param([string]$Out = "$env:TEMP\journal_gifs")
Add-Type -AssemblyName System.Drawing
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
New-Item -ItemType Directory -Force $Out | Out-Null
foreach ($n in "JOURNAL OPEN", "PAGE FLIP 1", "PAGE FLIP 2", "PAGE FLIP 3") {
	$img = [System.Drawing.Image]::FromFile("$root\asset refereces\$n.gif")
	$fd = New-Object System.Drawing.Imaging.FrameDimension($img.FrameDimensionsList[0])
	$cnt = $img.GetFrameCount($fd)
	$d = $img.GetPropertyItem(0x5100).Value
	$durs = @(); for ($i = 0; $i -lt $cnt; $i++) { $durs += [BitConverter]::ToInt32($d, $i * 4) * 10 }
	"$n frames=$cnt durations_ms=$($durs -join ',')"
	for ($i = 0; $i -lt $cnt; $i++) {
		$img.SelectActiveFrame($fd, $i) | Out-Null
		$img.Save("$Out\$($n.Replace(' ', '_'))_$i.png", [System.Drawing.Imaging.ImageFormat]::Png)
	}
	$img.Dispose()
}
