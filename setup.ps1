$ErrorActionPreference='Stop'
if (Test-Path -LiteralPath .env) { throw 'Existing .env preserved' }
function New-Dt04Password {
    $bytes = New-Object byte[] 24
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    return 'Aa9!' + [BitConverter]::ToString($bytes).Replace('-','')
}
@("MSSQL_SA_PASSWORD=$(New-Dt04Password)", "DB_PASSWORD=$(New-Dt04Password)") | Set-Content -Encoding ascii -LiteralPath .env
