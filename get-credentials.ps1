$envFile = ".env"
if (Test-Path $envFile) {
    Write-Host "`n=== PostgreSQL Credentials ===" -ForegroundColor Green
    Get-Content $envFile | Write-Host
} else {
    Write-Host "No .env file found!" -ForegroundColor Red
}

Write-Host "`n=== Cloudflare Tunnel URL ===" -ForegroundColor Green
Write-Host "Waiting for tunnel to initialize..."
Start-Sleep -Seconds 3

# Fetch the URL from cloudflared logs
$tunnelLog = docker logs pgsql_tunnel 2>&1
$urlLine = $tunnelLog | Select-String -Pattern "https://[a-zA-Z0-9-]+\.trycloudflare\.com"
if ($urlLine) {
    # cloudflared logs typically print the URL a couple of times. We just need the last match.
    $url = $urlLine.Matches.Value | Select-Object -Last 1
    Write-Host "Your Adminer Web UI is available at: $url" -ForegroundColor Cyan
    Write-Host "Log in with System: PostgreSQL, Server: db, and the credentials above."
} else {
    Write-Host "Tunnel URL not found yet. Try running 'docker logs pgsql_tunnel' manually." -ForegroundColor Yellow
}
Write-Host ""
