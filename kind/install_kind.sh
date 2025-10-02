# -----------------------------
# 1️⃣ Set variables
# -----------------------------
$kindVersion = "v0.30.0"
$kubectlVersion = "v1.34.1"
$installDir = "D:\Projects\K8s\kind"

# Create install directory if it doesn't exist
if (-Not (Test-Path $installDir)) {
    New-Item -ItemType Directory -Path $installDir
}

# -----------------------------
# 2️⃣ Download KIND
# -----------------------------
$kindUrl = "https://kind.sigs.k8s.io/dl/v$kindVersion/kind-windows-amd64"
$kindExePath = "$installDir\kind.exe"

Write-Host "Downloading KIND v$kindVersion..."
Invoke-WebRequest -Uri $kindUrl -OutFile $kindExePath

# -----------------------------
# 3️⃣ Download kubectl
# -----------------------------
$kubectlUrl = "https://dl.k8s.io/release/$kubectlVersion/bin/windows/amd64/kubectl.exe"
$kubectlExePath = "$installDir\kubectl.exe"

Write-Host "Downloading kubectl v$kubectlVersion..."
Invoke-WebRequest -Uri $kubectlUrl -OutFile $kubectlExePath

# -----------------------------
# 4️⃣ Add folder to PATH
# -----------------------------
$oldPath = [Environment]::GetEnvironmentVariable("PATH", [EnvironmentVariableTarget]::Machine)
if ($oldPath -notlike "*$installDir*") {
    [Environment]::SetEnvironmentVariable("PATH", "$oldPath;$installDir", [EnvironmentVariableTarget]::Machine)
    Write-Host "Added $installDir to PATH. Close & reopen PowerShell to apply."
}

# -----------------------------
# 5️⃣ Verify installations
# -----------------------------
Write-Host "`nVerifying KIND..."
& $kindExePath --version

Write-Host "`nVerifying kubectl..."
& $kubectlExePath version --client
