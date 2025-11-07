param (
  [Parameter(Mandatory)]
  [string[]]$ClientCertNames,

  [Parameter(Mandatory)]
  [string]$OutputPath,

  [Parameter(Mandatory)]
  [string]$CaCertPath,     # Ruta completa a caCert.pem
  [Parameter(Mandatory)]
  [string]$CaKeyPath,      # Ruta completa a caKey.pem
  [Parameter(Mandatory)]
  [string]$PfxPassword     # Contraseña para el archivo .p12
)

function Generate-ClientCert {
  param (
    [string]$ClientName
  )

  $clientKey = "Certs\Client\$ClientName.key.pem"
  $clientCsr = "Certs\Client\$ClientName.csr.pem"
  $clientCert = "Certs\Client\$ClientName.cert.pem"
  $clientPfx = "Certs\Client\$ClientName.p12"

  Write-Host "[INFO] Generando clave privada para $ClientName..." -ForegroundColor Cyan
  openssl genrsa -out $clientKey 2048

  Write-Host "[INFO] Generando CSR para $ClientName..." -ForegroundColor Yellow
  openssl req -new -key $clientKey -out $clientCsr -subj "/CN=$ClientName"

  Write-Host "[INFO] Firmando certificado con CA..." -ForegroundColor Green
  openssl x509 -req -in $clientCsr -CA $CaCertPath -CAkey $CaKeyPath -CAcreateserial `
    -out $clientCert -days 3650 -sha256

  Write-Host "[INFO] Empaquetando en PFX (.p12)..." -ForegroundColor Magenta
  openssl pkcs12 -export -out $clientPfx -inkey $clientKey -in $clientCert -certfile $CaCertPath `
    -password pass:$PfxPassword

  Write-Host "[Info] Generar archivo Credentials.txt para $ClientName..." -ForegroundColor Blue
  $credentialsPath = Join-Path -Path $OutputPath -ChildPath "Credentials.txt"
  $credentialsContent = "Client Username: $ClientName, Client Password: $PfxPassword"
  $credentialsContent | Out-File -FilePath $credentialsPath -Encoding UTF8

  Write-Host "[SUCCESS] Certificado exportado: $clientPfx" -ForegroundColor Green
}

# Iterar sobre clientes
foreach ($client in $ClientCertNames) {
  Generate-ClientCert -ClientName $client
}