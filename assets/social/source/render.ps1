# Renders the Dzypher social covers from banner.html with headless Chrome.
#   ./render.ps1                 -> writes the PNGs to assets/social/
#   ./render.ps1 -Guides -Out X  -> writes preview PNGs with crop and safe-area guides to folder X
param(
  [switch]$Guides,
  [string]$Out = (Split-Path $PSScriptRoot -Parent)
)

$chrome = "C:\Program Files\Google\Chrome\Application\chrome.exe"
$source = (Join-Path $PSScriptRoot "banner.html") -replace '\\', '/'
$profileDir = Join-Path $env:TEMP "dzypher-banner-chrome"
New-Item -ItemType Directory -Force $Out | Out-Null

$jobs = @(
  @{ kind = "facebook"; w = 1640; h = 856; file = "dzypher-facebook-cover.png" },
  @{ kind = "youtube"; w = 2560; h = 1440; file = "dzypher-youtube-banner.png" }
)

foreach ($job in $jobs) {
  $query = "kind=$($job.kind)"
  $file = $job.file
  if ($Guides) { $query += "&guides=1"; $file = $file -replace '\.png$', '-guides.png' }
  $target = Join-Path $Out $file
  $arguments = @(
    "--headless=new", "--disable-gpu", "--hide-scrollbars", "--force-device-scale-factor=1",
    "--allow-file-access-from-files", "--user-data-dir=`"$profileDir`"", "--virtual-time-budget=8000",
    "--window-size=$($job.w),$($job.h)", "--screenshot=`"$target`"", "`"file:///$($source)?$query`""
  )
  Start-Process -FilePath $chrome -ArgumentList $arguments -Wait -NoNewWindow -RedirectStandardError (Join-Path $env:TEMP "dzypher-banner-chrome.log")
  Write-Output "Wrote $target"
}
