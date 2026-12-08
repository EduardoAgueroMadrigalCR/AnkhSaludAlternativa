$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if (-not (Test-Path ".git")) {
    & git init -b main
    $url = Read-Host "URL del repositorio de GitHub (https://github.com/EduardoAgueroMadrigalCR/AnkhSaludAlternativa.git)"
    & git remote add origin $url
} else {
    & git checkout -B main
    if (-not (git remote)) {
        $url = Read-Host "URL del repositorio de GitHub (https://github.com/EduardoAgueroMadrigalCR/AnkhSaludAlternativa.git)"
        & git remote add origin $url
    }
}

& git fetch origin 2>$null
$rastreados = git ls-files "*/bin/*" "*/obj/*" ".vs/*"
if ($rastreados) { & git rm --cached -q -- $rastreados }

& git add -A
$msg = "Ventas, facturacion, descuentos, dashboard, reporte de movimientos y alertas de stock`n`nCo-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`nClaude-Session: https://claude.ai/code/session_01GpJtN1W1mvQ8YxL7nR9PXF"
& git commit -m $msg
if ($LASTEXITCODE -ne 0) { Write-Host "Nada nuevo que confirmar o hubo un error." }

& git pull origin main --rebase --allow-unrelated-histories
& git push -u origin main
Write-Host "Listo."
