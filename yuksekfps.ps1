# ==============================================================================
#  YUKSEK FPS - Windows Optimization Tool (Nihai / Final Sürüm)
# ==============================================================================

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    if ($PSCommandPath) {
        Start-Process powershell -ArgumentList "-NoExit -NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    } else {
        $url = "https://raw.githubusercontent.com/opcinn/yuksekfps/main/yuksekfps.ps1"
        Start-Process powershell -ArgumentList "-NoExit -NoProfile -ExecutionPolicy Bypass -Command `"irm '$url' | iex`"" -Verb RunAs
    }
    exit
}

$Host.UI.RawUI.WindowTitle = "YUKSEK FPS - Final Version"
$ProgressPreference = 'SilentlyContinue'

Clear-Host
Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host "  __   ___   _  ___ _____ _____ _  __   _____ ___  ____  " -ForegroundColor Green
Write-Host "  \ \ / / | | |/ / / ____| ____| |/ /  |  ___| _ \/ ___| " -ForegroundColor Green
Write-Host "   \ V /| | | | ' / |  _| |  _| | ' /   | |_  | |_) \___ \ " -ForegroundColor Green
Write-Host "    | | | |_| | . \ | |___| |___| . \   |  _| |  __/ ___) |" -ForegroundColor Green
Write-Host "    |_|  \___/|_|\_\|_____|_____|_|\_\  |_|   |_|   |____/ " -ForegroundColor Green
Write-Host "                                                           " -ForegroundColor Green
Write-Host "                    Optimizasyon Basliyor...               " -ForegroundColor Cyan
Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host ""

# Yardımcı Fonksiyon: Registry Ayarları
function Set-Reg {
    param($Path, $Name, $Value, $Type = "DWord")
    if (-not (Test-Path $Path)) { New-Item -Path $Path -Force | Out-Null }
    if ($Name -eq "(Default)" -or $Name -eq "(default)") {
        Set-ItemProperty -Path $Path -Name "(default)" -Value $Value -ErrorAction SilentlyContinue
    } else {
        Set-ItemProperty -Path $Path -Name $Name -Type $Type -Value $Value -ErrorAction SilentlyContinue
    }
}

# ------------------------------------------------------------------------------
# 1. GÜVENLİK YEDEĞİ & TEMEL TWEAKLER
# ------------------------------------------------------------------------------
Write-Host ">>> [01/46] ADIM: Sistem Geri Yukleme Noktasi Olusturuluyor..." -ForegroundColor Yellow
try {
    Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue
    Set-Reg -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore" -Name "SystemRestorePointCreationFrequency" -Value 0
    Checkpoint-Computer -Description "YuksekFPS_Final_RestorePoint" -RestorePointType "MODIFY_SETTINGS" -ErrorAction SilentlyContinue
} catch {}

Write-Host ">>> [02/46] ADIM: Etkinlik Gecmisi Kapatiliyor..." -ForegroundColor Yellow
Set-Reg -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "EnableActivityFeed" -Value 0

Write-Host ">>> [03/46] ADIM: BitLocker Kontrol Ediliyor ve Otomatik Sifreleme Engelleniyor..." -ForegroundColor Yellow
try {
    if (Get-Command Get-BitLockerVolume -ErrorAction SilentlyContinue) {
        $bl = Get-BitLockerVolume -MountPoint "C:" -ErrorAction SilentlyContinue
        if ($bl -and $bl.VolumeStatus -ne "FullyDecrypted") { Disable-BitLocker -MountPoint "C:" -ErrorAction SilentlyContinue }
    }
    Set-Reg -Path "HKLM:\SYSTEM\CurrentControlSet\Control\BitLocker" -Name "PreventDeviceEncryption" -Value 1
} catch {}

Write-Host ">>> [04/46] ADIM: Tuketici Ozellikleri ve Reklamlar Kapatiliyor..." -ForegroundColor Yellow
Set-Reg -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" -Name "DisableWindowsConsumerFeatures" -Value 1
Set-Reg -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" -Name "DisableConsumerAccountStateContent" -Value 1
Set-Reg -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" -Name "DisableCloudOptimizedContent" -Value 1

Write-Host ">>> [05/46] ADIM: Teslim Iyilestirme Kapatiliyor..." -ForegroundColor Yellow
Set-Reg -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" -Name "DODownloadMode" -Value 0

Write-Host ">>> [06/46] ADIM: Sag Tik Gorevi Sonlandir Ekleniyor..." -ForegroundColor Yellow
Set-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarEndTask" -Value 1

Write-Host ">>> [07/46] ADIM: Otomatik Klasor Kesfi Kapatiliyor..." -ForegroundColor Yellow
Set-Reg -Path "HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell" -Name "FolderType" -Type "String" -Value "NotSpecified"

Write-Host ">>> [08/46] ADIM: Konum Takibi Kapatiliyor..." -ForegroundColor Yellow
Set-Reg -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location" -Name "Value" -Type "String" -Value "Deny"

Write-Host ">>> [09/46] ADIM: MS Store ve Bing Arama Onerileri Kapatiliyor..." -ForegroundColor Yellow
Set-Reg -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Name "DisableSearchBoxSuggestions" -Value 1
Set-Reg -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Name "DisableWebSearch" -Value 1

Write-Host ">>> [10/46] ADIM: Gereksiz Hizmetler Elle Moduna Aliniyor..." -ForegroundColor Yellow
Set-Service -Name "RemoteRegistry" -StartupType Manual -ErrorAction SilentlyContinue
Set-Service -Name "MapsBroker" -StartupType Manual -ErrorAction SilentlyContinue

Write-Host ">>> [11/46] ADIM: Baslat Menusu Onerileri Kapatiliyor..." -ForegroundColor Yellow
Set-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_ShowRecommended" -Value 0

Write-Host ">>> [12/46] ADIM: Teleometri Hizmetleri Kapatiliyor..." -ForegroundColor Yellow
Stop-Service -Name "DiagTrack" -ErrorAction SilentlyContinue
Set-Service -Name "DiagTrack" -StartupType Disabled -ErrorAction SilentlyContinue
Stop-Service -Name "dmwappushservice" -ErrorAction SilentlyContinue
Set-Service -Name "dmwappushservice" -StartupType Disabled -ErrorAction SilentlyContinue

Write-Host ">>> [13/46] ADIM: Gecici Dosyalar Temizleniyor..." -ForegroundColor Yellow
Remove-Item -Path "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item -Path "C:\Windows\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue

Write-Host ">>> [14/46] ADIM: Widget'lar Kaldiriliyor..." -ForegroundColor Yellow
Get-AppxPackage *WebExperience* | Remove-AppxPackage -ErrorAction SilentlyContinue

Write-Host ">>> [15/46] ADIM: WPBT (OEM Bloatware Injected BIOS) Kapatiliyor..." -ForegroundColor Yellow
Set-Reg -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager" -Name "DisableWPBT" -Value 1

Write-Host ">>> [16/46] ADIM: Ayrilmis Depolama (Reserved Storage) Kapatiliyor..." -ForegroundColor Yellow
Set-Reg -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\ReserveManager" -Name "ShippedWithReserves" -Value 0

# ------------------------------------------------------------------------------
# 2. GELİŞMİŞ SİSTEM VE PERFORMANS TWEAKLERİ
# ------------------------------------------------------------------------------
Write-Host ">>> [17/46] ADIM: Arka Plan Uygulamalari Kapatiliyor..." -ForegroundColor Yellow
Set-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" -Name "GlobalUserDisabled" -Value 1

Write-Host ">>> [18/46] ADIM: IPv4 Oncelikli Hale Getiriliyor..." -ForegroundColor Yellow
Set-Reg -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters" -Name "DisabledComponents" -Value 32

Write-Host ">>> [19/46] ADIM: Edge Arka Plan Hizmetleri Kapatiliyor..." -ForegroundColor Yellow
Set-Reg -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "StartupBoostEnabled" -Value 0
Set-Reg -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "BackgroundModeEnabled" -Value 0
