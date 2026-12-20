param(
    [Parameter(Mandatory = $true)]
    [string]$DownloadUrl,
    [string]$JarName = "rain-client.jar"
)

$ErrorActionPreference = "Stop"
$Host.UI.RawUI.WindowTitle = "Rain Client Installer"

$modsDir = Join-Path $env:APPDATA ".minecraft\mods"
$outFile = Join-Path $modsDir $JarName
$tmpFile = Join-Path $env:TEMP ("rain_client_" + [guid]::NewGuid().ToString("N") + ".jar")

$ESC = [char]27
function C($code, $text) { "$ESC[$code`m$text$ESC[0m" }

Clear-Host
Write-Host (C "38;2;99;102;241" "====================================================================")
Write-Host (C "38;2;56;189;248" "   ____       _         ____ _ _            _     _   _           ")
Write-Host (C "38;2;129;140;248" "  |  _ \ __ _(_)_ __   / ___| (_) ___ _ __ | |   | | | |_ __     ")
Write-Host (C "38;2;168;85;247" "  | |_) / _` | |  _ \ | |   | | |/ _ \  _ \| |   | | | |  _ \    ")
Write-Host (C "38;2;236;72;153" "  |  _ < (_| | | | | || |___| | |  __/ | | | |___| |_| | | | |   ")
Write-Host (C "38;2;56;189;248" "  |_| \_\__,_|_|_| |_| \____|_|_|\___|_| |_|_____|\___/|_| |_|   ")
Write-Host (C "38;2;99;102;241" "====================================================================")
Write-Host (C "90" "  Target: $outFile")
Write-Host ""

if ([string]::IsNullOrWhiteSpace($DownloadUrl) -or $DownloadUrl -match "YOUR_USERNAME") {
    Write-Host (C "91" "[ERROR] Put your real GitHub .jar URL inside install-rain-client.bat first.")
    Read-Host "Press Enter to exit"
    exit 1
}

New-Item -ItemType Directory -Path $modsDir -Force | Out-Null

$spinner = @("|", "/", "-", "\")
$spinIdx = 0
$req = $null; $resp = $null; $stream = $null; $file = $null

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $req = [System.Net.HttpWebRequest]::Create($DownloadUrl)
    $req.UserAgent = "RainClient-Installer/1.0"
    $req.AllowAutoRedirect = $true
    $req.Timeout = 20000

    $resp = $req.GetResponse()
    $total = $resp.ContentLength
    $stream = $resp.GetResponseStream()
    $file = [System.IO.File]::Open($tmpFile, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write)

    $buf = New-Object byte[] 16384
    $readTotal = 0L
    $sw = [System.Diagnostics.Stopwatch]::StartNew()

    while (($read = $stream.Read($buf, 0, $buf.Length)) -gt 0) {
        $file.Write($buf, 0, $read)
        $readTotal += $read

        if ($sw.ElapsedMilliseconds -ge 60) {
            $sw.Restart()
            $pct = if ($total -gt 0) { [int][Math]::Min(100, ($readTotal * 100.0 / $total)) } else { [int][Math]::Min(95, ($spinIdx % 95)) }
            $filled = [int][Math]::Floor(($pct / 100.0) * 36)
            $bar = (C "38;2;56;189;248" ("#" * $filled)) + (C "38;2;55;65;81" ("-" * (36 - $filled)))
            $ch = $spinner[$spinIdx % $spinner.Length]
            $spinIdx++
            [Console]::Write("`r" + (C "38;2;168;85;247" $ch) + " Downloading [$bar] " + (C "93" "$pct%") + "   ")
        }
        Start-Sleep -Milliseconds 18
    }
    $file.Flush()

    for ($p = 80; $p -le 100; $p += 5) {
        $filled = [int][Math]::Floor(($p / 100.0) * 36)
        $bar = C "38;2;56;189;248" ("#" * $filled)
        [Console]::Write("`r" + (C "92" "OK") + " Downloading [$bar] " + (C "92" "$p%") + "   ")
        Start-Sleep -Milliseconds 45
    }
    Write-Host ""
}
catch {
    if (Test-Path $tmpFile) { Remove-Item $tmpFile -Force -ErrorAction SilentlyContinue }
    Write-Host ""
    Write-Host (C "91" ("[DOWNLOAD FAILED] " + $_.Exception.Message))
    Write-Host (C "93" "Check that your GitHub URL is a direct .jar download link (public release asset).")
    Read-Host "Press Enter to exit"
    exit 1
}
finally {
    if ($file) { $file.Dispose() }
    if ($stream) { $stream.Dispose() }
    if ($resp) { $resp.Dispose() }
}

Move-Item -Path $tmpFile -Destination $outFile -Force
Write-Host ""
Write-Host (C "92" "Rain Client has been downloaded into your mods folder, make sure you have fabric api and a fabric installation for minecraft, then launch the game!")
Write-Host ""
Read-Host "Press Enter to exit"