# Inicia Flutter conectado a la API real sin escribir la URL manualmente.
$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '..')
try {
    & flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8765 --dart-define-from-file=config/api.json
    if ($LASTEXITCODE -ne 0) {
        throw "Flutter terminó con código $LASTEXITCODE."
    }
} finally {
    Pop-Location
}
