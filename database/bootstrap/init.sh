set -eu
[[ "$DB_PASSWORD" =~ ^[a-zA-Z0-9!_@#%-]{16,100}$ ]] || { echo "Use setup.ps1"; exit 1; }
/opt/mssql-tools18/bin/sqlcmd -C -S db -U sa -b -i /bootstrap/init.sql
