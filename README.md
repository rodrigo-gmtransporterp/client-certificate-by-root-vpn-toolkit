# Documentación: Generación de certificados cliente P2S desde CA existente

## 🧰 Tech Stack / Stack Tecnológico

![PowerShell](https://img.shields.io/badge/PowerShell-0078D7?style=for-the-badge&logo=powershell&logoColor=white)
![OpenSSL](https://img.shields.io/badge/OpenSSL-Black?style=for-the-badge)
![Azure VPN](https://img.shields.io/badge/Azure%20VPN-007FFF?style=for-the-badge&logo=microsoftazure&logoColor=white)
![Windows](https://img.shields.io/badge/Windows-0078D7?style=for-the-badge&logo=windows&logoColor=white)
![Git](https://img.shields.io/badge/Git-F05032?style=for-the-badge)

## 🧭 Propósito / Purpose

Este script genera certificados cliente (`.p12`) para VPN Point-to-Site en Azure, firmados por una autoridad certificadora existente (`caCert.pem` y `caKey.pem`). Es útil para automatizar la emisión de credenciales seguras y reutilizables en entornos híbridos.

This script generates client certificates (`.p12`) for Azure Point-to-Site VPN, signed by an existing certificate authority (`caCert.pem` and `caKey.pem`). Ideal for automating secure credential issuance in hybrid environments.

---

### Paso 1: Clonar el repositorio / Clone the repository

```bash
git clone https://github.com/rodrigo-gmtransporerp/client-certificate-by-root-vpn-toolkit.git
cd client-certificate-by-root-vpn-toolkit
```

---

### Paso 2: Estructura de carpetas / Folder structure

Organiza los certificados raíz y de cliente en las siguientes rutas:

```ansible
client-certificate-by-root-vpn-toolkit/
├── Generate-P2SCertificates-P12.ps1
├── Certs/
│   ├── Root/           # Aquí van caCert.pem y caKey.pem
│   │   ├── caCert.pem
│   │   └── caKey.pem
│   └── Client/         # Aquí se generarán los certificados cliente
```

---

### Paso 3: Ejecutar el script / Run the script

```powershell
.\Generate-P2SCertificates-P12.ps1 `
  -ClientCertNames "<ClientCertName>" `
  -OutputPath ".\Certs\Client" `
  -CaCertPath ".\Certs\Root\caCert.pem" `
  -CaKeyPath ".\Certs\Root\caKey.pem" `
  -PfxPassword "<PfxPassword>" `
```

Puedes incluir múltiples nombres separados por comas:

```powershell
-ClientCertNames "Client","DevClient","OpsClient"
```

---

### Logs esperados / Expected logs

```text
[INFO] Generando clave privada para <ClientName>Client...
[INFO] Generando CSR para <ClientName>Client...
[INFO] Firmando certificado con CA...
Certificate request self-signature ok
subject=CN=<ClientName>
[INFO] Empaquetando en PFX (.p12)...
[INFO] Generar archivo Credentials.txt para <ClientName>Client...
[SUCCESS] Certificado exportado: Certs\Client\<ClientName>.p12
```

---

### Archivos generados / Generated files

Ubicados en `Certs\Client\`:

| Archivo                        | Descripción / Description                          |
|-------------------------------|----------------------------------------------------|
| `<ClientName>.key.pem`   | Clave privada del cliente / Client private key     |
| `<ClientName>.cert.pem`  | Certificado firmado / Signed client certificate    |
| `<ClientName>.p12`       | Certificado + clave en formato PFX / PFX bundle    |
| `Credentials.txt`             | Opcional: resumen de credenciales generadas        |

---

### Resultado final / Final result

Los certificados cliente están listos para ser usados en la configuración de VPN Point-to-Site en Azure. Puedes copiar los `.p12` al equipo del usuario o integrarlos en tu flujo de despliegue automatizado.

---

### Hecho con ❤️ por / Made with ❤️ by Rodrigo Barba