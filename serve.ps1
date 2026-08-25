$port = 8765
$root = $PSScriptRoot
if (-not $root) { $root = Get-Location }

Write-Host "Serving $root on http://localhost:$port/" -ForegroundColor Green
Write-Host "Press Ctrl+C to stop." -ForegroundColor Yellow

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()

try {
  while ($listener.IsListening) {
    $ctx = $listener.GetContext()
    $req = $ctx.Request
    $res = $ctx.Response

    $url = $req.Url.AbsolutePath
    if ($url -eq "/") { $url = "/index.html" }
    $filePath = Join-Path $root ($url.TrimStart("/"))

    if (Test-Path $filePath -PathType Leaf) {
      $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
      $mime = switch ($ext) {
        ".html" { "text/html; charset=utf-8" }
        ".css"  { "text/css" }
        ".js"   { "application/javascript" }
        ".png"  { "image/png" }
        ".jpg"  { "image/jpeg" }
        ".jpeg" { "image/jpeg" }
        ".gif"  { "image/gif" }
        ".svg"  { "image/svg+xml" }
        ".mp3"  { "audio/mpeg" }
        ".wav"  { "audio/wav" }
        ".ogg"  { "audio/ogg" }
        default { "application/octet-stream" }
      }
      $bytes = [System.IO.File]::ReadAllBytes($filePath)
      $res.ContentType = $mime
      $res.ContentLength64 = $bytes.Length
      $res.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
      $res.StatusCode = 404
      $msg = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found: $url")
      $res.OutputStream.Write($msg, 0, $msg.Length)
    }
    $res.Close()
  }
}
finally {
  $listener.Stop()
}
