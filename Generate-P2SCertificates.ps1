<#
.SYNOPSIS
  Genera un certificado raíz autofirmado y uno o más certificados de cliente para VPN Point-to-Site en Azure.

.DESCRIPTION
  Este script crea un certificado raíz y certificados de cliente firmados por ese certificado. Exporta el certificado raíz en formato .cer y los certificados de cliente en formato .pfx.

.PARAMETER RootCertName
  Nombre del certificado raíz (CN).

.PARAMETER ClientCertNames
  Lista de nombres de certificados de cliente (CN).

.PARAMETER OutputPath
  Ruta donde se guardarán los archivos exportados.

.EXAMPLE
  .\Generate-P2SCertificates.ps1 -RootCertName "P2SRootCert" -ClientCertNames "LuisClient","DevClient" -OutputPath "C:\Certs"
#>

param (
  [Parameter(Mandatory)]
  [string]$RootCertName,

  [Parameter(Mandatory)]
  [string[]]$ClientCertNames,

  [Parameter(Mandatory)]
  [string]$OutputPath
)

function Create-RootCertificate {
  Write-Host "Generando certificado raíz: $RootCertName" -ForegroundColor Cyan
  $rootCert = New-SelfSignedCertificate -Type Custom -Subject "CN=$RootCertName" `
    -KeySpec Signature -KeyExportPolicy Exportable -KeyUsage CertSign `
    -KeyUsageProperty Sign -KeyLength 2048 -HashAlgorithm sha256 `
    -NotAfter (Get-Date).AddYears(2) -CertStoreLocation "Cert:\CurrentUser\My"
  return $rootCert
}

function Create-ClientCertificate {
  param (
    [string]$ClientName,
    [System.Security.Cryptography.X509Certificates.X509Certificate2]$RootCert
  )
  Write-Host "Generando certificado de cliente: $ClientName" -ForegroundColor Yellow
  $clientCert = New-SelfSignedCertificate -Type Custom -Subject "CN=$ClientName" `
    -DnsName $ClientName -KeySpec Signature -KeyExportPolicy Exportable `
    -KeyLength 2048 -HashAlgorithm sha256 -NotAfter (Get-Date).AddMonths(18) `
    -CertStoreLocation "Cert:\CurrentUser\My" -Signer $RootCert `
    -TextExtension @("2.5.29.37={text}1.3.6.1.5.5.7.3.2")
  return $clientCert
}

function Export-Certificates {
  param (
    [System.Security.Cryptography.X509Certificates.X509Certificate2]$Cert,
    [string]$FileName,
    [bool]$ExportPrivateKey = $false
  )
  $certPath = Join-Path $OutputPath $FileName
  if ($ExportPrivateKey) {
    $pwd = Read-Host "Ingresa una contraseña para proteger el archivo PFX" -AsSecureString
    Export-PfxCertificate -Cert $Cert -FilePath "$certPath.pfx" -Password $pwd | Out-Null
    Write-Host "Certificado cliente exportado: $certPath.pfx" -ForegroundColor Green
  } else {
    Export-Certificate -Cert $Cert -FilePath "$certPath.cer" | Out-Null
    Write-Host "Certificado raíz exportado: $certPath.cer" -ForegroundColor Green
  }
}

# Crear carpeta de salida si no existe
if (-not (Test-Path $OutputPath)) {
  New-Item -Path $OutputPath -ItemType Directory | Out-Null
}

# Crear certificado raíz
$rootCert = Create-RootCertificate
Export-Certificates -Cert $rootCert -FileName $RootCertName -ExportPrivateKey:$false

# Crear y exportar certificados de cliente
foreach ($client in $ClientCertNames) {
  $clientCert = Create-ClientCertificate -ClientName $client -RootCert $rootCert
  Export-Certificates -Cert $clientCert -FileName $client -ExportPrivateKey:$true
}
