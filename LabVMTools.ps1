# Self-Check: Admin & Version
if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error "Run as ADMIN! Relaunch pwsh.exe as Administrator." -ErrorAction Stop
}
if ($PSVersionTable.PSVersion.Major -lt 7) {
    Write-Error "PowerShell 7 required! Run 'pwsh'." -ErrorAction Stop
}

# Auto-import Hyper-V module
Import-Module Hyper-V -ErrorAction SilentlyContinue

function Get-MyVMSwitches {
    Get-VMSwitch | Format-Table Name, SwitchType, NetAdapterInterfaceDescription -AutoSize
}

function Get-MyVMAdapters {
    param($VM)
    Get-VMNetworkAdapter -VMName $VM | Format-Table VMName, Name, SwitchName, Status, MacAddress -AutoSize
}

function Delete-LabVM {
    <#
    .SYNOPSIS
        Deletes a specified lab VM without creating a new one.
    .DESCRIPTION
        Safely removes a VM and its files with explicit confirmation.
    .PARAMETER VMName
        The name of the VM to delete (e.g., 'AD-Lab-DC').
    .EXAMPLE
        Delete-LabVM -VMName "AD-Lab-DC"
    .NOTES
        Author: Dillan Roby – A+ Certified Portfolio Piece
    #>
    param (
        [Parameter(Mandatory=$true)]
        [string]$VMName
    )
    if (Get-VM -Name $VMName -ErrorAction SilentlyContinue) {
        $confirm = Read-Host "Type the VM name '$VMName' followed by 'DELETE' to confirm deletion (e.g., '$VMName DELETE')"
        if ($confirm -ne "$VMName DELETE") {
            Write-Host "Deletion aborted. Input did not match '$VMName DELETE'. VM untouched." -ForegroundColor Red
            return
        }
        Write-Host "Stopping and deleting VM '$VMName'..."
        Stop-VM -Name $VMName -Force -ErrorAction SilentlyContinue
        Remove-VM -Name $VMName -Force -ErrorAction SilentlyContinue
        $vhdPath = (Get-VMHardDiskDrive -VMName $VMName -ErrorAction SilentlyContinue).Path
        if ($vhdPath) { Remove-Item -Path $vhdPath -Force -ErrorAction SilentlyContinue }
        $vmPath = (Get-VM -Name $VMName -ErrorAction SilentlyContinue).ConfigurationLocation
        if ($vmPath) { Remove-Item -Path $vmPath -Recurse -Force -ErrorAction SilentlyContinue }
        Write-Host "VM '$VMName' and files deleted successfully."
    } else {
        Write-Host "VM '$VMName' not found."
    }
}

function New-LabVM {
    <#
    .SYNOPSIS
        Creates a Windows 11 or Server 2022 VM for lab/portfolio use in Hyper-V.
    .DESCRIPTION
        Sets up a Gen 2 VM for either Windows 11 or Server 2022 (AD lab).
        Ensures WSL2 compatibility, safe cleanup with explicit confirmation, and checkpoints.
    .PARAMETER VMType
        Specifies VM type: 'Win11' or 'AD-Server'.
    .EXAMPLE
        New-LabVM -VMType AD-Server
    .NOTES
        Author: Dillan Roby – A+ Certified (AND BEYOND) Portfolio Piece
        Paths: Update $isoPath, $vmPath as needed.
        Post-run: GUI install, then configure (AD or Win11 activation).
    #>
    param (
        [Parameter(Mandatory=$true)]
        [ValidateSet("Win11", "AD-Server")]
        [string]$VMType
    )
    # Variables based on VM type
    $vmName = if ($VMType -eq "Win11") { "Win11TestLab" } else { "AD-Lab-DC" }
    $vmPath = "D:\VMs\$vmName"
    $vhdPath = "$vmPath\$vmName.vhdx"
    $isoPath = if ($VMType -eq "Win11") { "D:\VMs\ISOs\Win11_24H2_English_x64.iso" } else { "D:\VMs\ISOs\WinServer2022_English_x64.iso" }
    $switchName = if ($VMType -eq "Win11") { "Bifrost" } else { "ADLabSwitch" }
    $memory = 4GB
    $diskSize = 60GB
    $processorCount = 2
    $checkpointName = "Fresh-Create-$VMType"
    # Check Hyper-V service
    if (-not (Get-Service -Name vmms -ErrorAction SilentlyContinue).Status -eq 'Running') {
        Write-Warning "Hyper-V service (vmms) not running. Enable Hyper-V: 'Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All'."
        return
    }
    # Check WSL2 and pause if needed
    if ((Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux).State -eq 'Enabled') {
        $wslRunning = Get-Process -Name "wsl" -ErrorAction SilentlyContinue
        if ($wslRunning) {
            Write-Warning "WSL2 is running and may impact Hyper-V performance. Temporarily pausing WSL2..."
            wsl --shutdown
            Start-Sleep -Seconds 5
            Write-Host "WSL2 paused. Proceed with VM creation."
        }
    }
    # Check if VM exists and handle deletion
    if (Get-VM -Name $vmName -ErrorAction SilentlyContinue) {
        $confirm = Read-Host "Type the VM name '$vmName' followed by 'DELETE' to confirm deletion (e.g., '$vmName DELETE'). Type 'SKIP' to keep and recreate."
        if ($confirm -eq "$vmName DELETE") {
            Write-Host "Stopping and deleting VM '$vmName'..."
            Stop-VM -Name $vmName -Force -ErrorAction SilentlyContinue
            Remove-VM -Name $vmName -Force -ErrorAction SilentlyContinue
            # Explicitly remove VHDX and VM folder
            if (Test-Path $vhdPath) {
                Write-Host "Removing existing VHDX '$vhdPath'..."
                Remove-Item -Path $vhdPath -Force -ErrorAction SilentlyContinue
            }
            if (Test-Path $vmPath) {
                Write-Host "Removing existing VM folder '$vmPath'..."
                Remove-Item -Path $vmPath -Recurse -Force -ErrorAction SilentlyContinue
            }
            Write-Host "VM '$vmName' and files deleted successfully."
            return # Exit after deletion if DELETE is chosen
        } elseif ($confirm -ne "SKIP") {
            Write-Host "Deletion aborted or invalid input. VM untouched." -ForegroundColor Red
            return
        }
    } else {
        # Check for leftover VHDX or folder even if VM is not registered
        if (Test-Path $vhdPath) {
            Write-Host "Removing leftover VHDX '$vhdPath'..."
            Remove-Item -Path $vhdPath -Force -ErrorAction SilentlyContinue
        }
        if (Test-Path $vmPath) {
            Write-Host "Removing leftover VM folder '$vmPath'..."
            Remove-Item -Path $vmPath -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
    # Verify ISO exists
    if (-not (Test-Path $isoPath)) {
        Write-Host "ISO not found at '$isoPath'. Download from microsoft.com/evalcenter." -ForegroundColor Red
        return
    }
    # Create directories
    New-Item -ItemType Directory -Path $vmPath -Force | Out-Null
    # Create switch based on VM type
    if (-not (Get-VMSwitch -Name $switchName -ErrorAction SilentlyContinue)) {
        if ($VMType -eq "Win11") {
            $adapter = Get-NetAdapter | Where-Object { $_.Status -eq "Up" } | Select-Object -First 1
            Write-Host "Creating external switch '$switchName' on $($adapter.Name)..."
            New-VMSwitch -Name $switchName -NetAdapterName $adapter.Name -AllowManagementOS $true
        } else {
            Write-Host "Creating internal switch '$switchName' for AD lab..."
            New-VMSwitch -Name $switchName -SwitchType Internal
        }
    }
    # Create VM
    Write-Host "Creating Gen 2 VM '$vmName'..."
    New-VM -Name $vmName -Path $vmPath -NewVHDPath $vhdPath -NewVHDSizeBytes $diskSize -Generation 2 -MemoryStartupBytes $memory
    Set-VM -Name $vmName -ProcessorCount $processorCount
    # Win11: Enable TPM and Secure Boot
    if ($VMType -eq "Win11") {
        Set-VMKeyProtector -VMName $vmName -NewLocalKeyProtector
        Enable-VMTPM -VMName $vmName
        Set-VMFirmware -VMName $vmName -EnableSecureBoot On -SecureBootTemplate MicrosoftWindows
    } else {
        # AD-Server: Secure Boot only
        Set-VMFirmware -VMName $vmName -EnableSecureBoot On -SecureBootTemplate MicrosoftWindows
    }
    # Attach network adapter
    Add-VMNetworkAdapter -VMName $vmName -SwitchName $switchName
    # Mount ISO
    Add-VMDvdDrive -VMName $vmName -ControllerNumber 0 -ControllerLocation 1
    Set-VMDvdDrive -VMName $vmName -ControllerNumber 0 -ControllerLocation 1 -Path $isoPath
    # Set boot order: DVD first
    $dvd = Get-VMDvdDrive -VMName $vmName
    $disk = Get-VMHardDiskDrive -VMName $vmName
    if ($dvd -and $disk) {
        Set-VMFirmware -VMName $vmName -BootOrder $dvd, $disk
        Write-Host "Boot order set: DVD first for install."
    }
    # Checkpoint fresh state
    Checkpoint-VM -Name $vmName -SnapshotName $checkpointName
    Write-Host "Checkpoint '$checkpointName' created."
    # Output next steps
    Write-Host "VM '$vmName' created successfully. Next:"
    Write-Host "1. Start via Hyper-V Manager or 'Start-VM -Name $vmName'."
    Write-Host "2. Install: Choose $(if ($VMType -eq 'Win11') {'Pro, skip key'} else {'Standard Eval, Custom install'})."
    if ($VMType -eq "Win11") {
        Write-Host "3. If sys req error: Shift+F10 > cmd > reg add HKLM\SYSTEM\Setup\LabConfig /v BypassTPMCheck /t REG_DWORD /d 1 /f"
        Write-Host "4. Post-install: Eject ISO (Set-VMDvdDrive -VMName $vmName -Path `$null), activate with VK7JG-NPHTM-C97JM-9MPGT-3V66T."
    } else {
        Write-Host "3. Post-install: Eject ISO (Set-VMDvdDrive -VMName $vmName -Path `$null)."
        Write-Host "4. Set static IP: Get-NetAdapter | Set-NetIPInterface -Dhcp Disabled; New-NetIPAddress -InterfaceAlias 'Ethernet' -IPAddress '192.168.1.10' -PrefixLength 24 -DefaultGateway '192.168.1.1'."
        Write-Host "5. Install AD DS: Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools."
        Write-Host "6. Promote to DC: Install-ADDSForest -DomainName 'lab.local' -InstallDns."
    }
    Write-Host "Run 'Start-Process vmconnect.exe -ArgumentList 'localhost', '$vmName'' to connect."
}

function Show-MyAntics {
    Write-Host "Your PC Powers:"
    Write-Host "- List VM Switches: Get-MyVMSwitches"
    Write-Host "- List VM Adapters: Get-MyVMAdapters 'VMName'"
    Write-Host "- Create New VM: New-LabVM 'Win11' or 'AD-Server'"
    Write-Host "- Delete Existing VM: Delete-LabVM 'VMName'"
    Write-Host "- More: Add your scripts here"
}

function Show-ToolsMenu {
    $response = Read-Host "Would you like to access your tools? (Y/N)"
    if ($response -eq 'Y' -or $response -eq 'y') {
        Write-Host "Loading tools menu..." -ForegroundColor Green
        Show-MyAntics
        while ($true) {
            $choice = Read-Host "Enter a tool name to run (e.g., 'Get-MyVMSwitches', 'New-LabVM', 'Delete-LabVM', or 'exit')"
            switch ($choice) {
                "Get-MyVMSwitches" { Get-MyVMSwitches }
                "Get-MyVMAdapters" {
                    $vm = Read-Host "Enter VM name (e.g., 'AD-Lab-DC')"
                    Get-MyVMAdapters $vm
                }
                "New-LabVM" {
                    $vmType = Read-Host "Enter VM type ('Win11' or 'AD-Server')"
                    if ($vmType -in @("Win11", "AD-Server")) {
                        New-LabVM -VMType $vmType
                    } else {
                        Write-Host "Invalid VM type. Use 'Win11' or 'AD-Server'." -ForegroundColor Red
                    }
                }
                "Delete-LabVM" {
                    $vmName = Read-Host "Enter VM name to delete (e.g., 'AD-Lab-DC')"
                    if ($vmName) {
                        Delete-LabVM -VMName $vmName
                    } else {
                        Write-Host "No VM name provided. Returning to menu." -ForegroundColor Yellow
                    }
                }
                "exit" { Write-Host "Exiting menu."; return }
                default { Write-Host "Invalid choice. Please enter a valid tool name or 'exit'." -ForegroundColor Yellow }
            }
        }
    } else {
        Write-Host "Tools access skipped." -ForegroundColor Yellow
    }
}

Set-Alias -Name tools -Value Show-ToolsMenu

# Reminder on startup
Write-Host "Custom Hyper-V functions loaded: Get-MyVMSwitches, Get-MyVMAdapters, New-LabVM, Delete-LabVM, Show-MyAntics" -ForegroundColor Green
Write-Host "Script path: $PSScriptRoot" -ForegroundColor Cyan
Write-Host "Alias 'tools' ready for interactive menu. Type 'tools' to launch." -ForegroundColor Green