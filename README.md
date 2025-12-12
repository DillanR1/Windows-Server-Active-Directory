![Microsoft Evaluation Center](screenshots/GOD_MODE_ACTIVATE.png)

## 🎯 For Recruiters: What This Project Actually Demonstrates

**"Active Directory experience"** typically means: *"I reset passwords in Active Directory Users & Computers."*

**This project demonstrates:** 
- Built the entire domain infrastructure from bare metal virtualization
- Automated VM deployment with custom PowerShell scripting and safety mechanisms
- Configured complete forest/domain architecture with DNS and networking
- Implemented security hardening, hash verification, and backup procedures
- Troubleshot Hyper-V networking conflicts, WSL2 interference, and activation issues
- Created reusable automation tools for rapid lab environment deployment

**Translation:** I don't just click through AD snap-ins—I can architect, deploy, and automate the infrastructure behind them. Whether it's help desk work that requires AD understanding or system administration roles, I've built the foundation from the ground up and can work at any level of the stack.

**GitHub:** https://github.com/DillanR1

---

# Windows Server 2022 Active Directory Lab
## Complete Hyper-V Deployment with PowerShell Automation

### Project Overview
Full deployment of Windows Server 2022 Active Directory Domain Services in Hyper-V, featuring custom PowerShell automation for VM lifecycle management, forest configuration, user/group administration, and comprehensive troubleshooting documentation.

**Key Technologies:** Hyper-V, Windows Server 2022, Active Directory, PowerShell 7, DNS, DHCP

**Skills Demonstrated:**
- Active Directory Domain Services deployment and configuration
- PowerShell automation and error handling
- Hyper-V virtualization and network management
- Windows Server administration and security hardening
- Troubleshooting complex networking and authentication issues
- Technical documentation and knowledge transfer

---

## 🔧 PowerShell Automation (Optional but Impressive)

### LabVMTools.ps1 - Automated VM Deployment Script

**⚠️ WARNING: POWERFUL AUTOMATION AHEAD ⚠️**

This custom PowerShell script automates Hyper-V VM creation and management. It's a **loyal companion with teeth**—very powerful, but better to understand it before running blindly. Tested and safe with built-in safeguards (you must type the exact VM name to delete anything), but always work with backups. Take my word for it rather than finding out firsthand. **Use with caution and backups.**

**What it does:**
- ✅ Automated VM creation (Win11 or Windows Server 2022)
- ✅ Virtual switch management (internal/external)
- ✅ Safety confirmations for deletion (must type exact VM name + "DELETE")
- ✅ WSL2 conflict detection and automatic pause
- ✅ ISO mounting and boot order configuration
- ✅ Automatic checkpoint creation
- ✅ Interactive menu system for easy access

**Why it's included:**
- Demonstrates PowerShell scripting proficiency
- Shows error handling and user safety design
- Proves infrastructure automation capabilities beyond GUI clicking
- Available in repo for the bold (or daft) to explore

**Key Feature: Deletion Safety Mechanism**

```powershell
# Excerpt from Delete-LabVM function
if (Get-VM -Name $VMName -ErrorAction SilentlyContinue) {
    $confirm = Read-Host "Type the VM name '$VMName' followed by 'DELETE' to confirm deletion (e.g., '$VMName DELETE')"
    if ($confirm -ne "$VMName DELETE") {
        Write-Host "Deletion aborted. Input did not match '$VMName DELETE'. VM untouched." -ForegroundColor Red
        return
    }
    # Proceeds with deletion only if exact match
}
```

**Why this matters:**
- Prevents accidental VM destruction
- Requires explicit confirmation (not just "Y/N")
- Tests user attention—typos abort the operation
- Production-grade safety pattern in a lab script

**Full script available:** `LabVMTools.ps1` in this repository. It's tested and safe with explicit confirmations—you can't accidentally nuke a VM. Still, read the documentation before use.

**For recruiters:** This isn't just "I used PowerShell"—this is custom infrastructure automation with defensive programming.

---

**You can skip this script entirely** and follow the manual Hyper-V steps below. The script is for those who want rapid deployment or want to see the automation approach.

---

## ISO Setup and Validation

### 1. Download Windows Server 2022 Evaluation
- Download Windows Server 2022 Standard Evaluation (x64 English) from [microsoft.com/en-us/evalcenter/download-windows-server-2022](https://www.microsoft.com/en-us/evalcenter/download-windows-server-2022)

![Microsoft Downloads Page](screenshots/Microsoft-Downloads.png)

- Save to `D:\VMs\ISOs\` (or your preferred VM storage location)

---

### 2. Rename ISO to Match Script

Change the downloaded file name to `WinServer2022_English_x64.iso` to match the `New-LabVM` function in `LabVMTools.ps1`.

**Original filename from Microsoft:**
![Original Downloaded File](screenshots/00-Server-Eval(ORIGINAL-FILE-NAME).png)

**Rename using PowerShell:**
```powershell
Move-Item -Path "D:\VMs\ISOs\SERVER_EVAL_x64FRE_en-us.iso" -Destination "D:\VMs\ISOs\WinServer2022_English_x64.iso"
```

![Renamed ISO File](screenshots/01-Rename-Iso.png)

**Note:** If your VMs are stored on a different drive (e.g., `C:\`), adjust the `$isoPath` variable in the PowerShell function accordingly.

---

### 3. Verify ISO Hash

**Run hash verification:**
```powershell
Get-FileHash -Path "D:\VMs\ISOs\WinServer2022_English_x64.iso" -Algorithm SHA256
```

**Expected SHA256:**
```
3E4FA6D8507B554856FC9CA6079CC402DF11A8B79344871669F0251535255325
```

![Community Verified Hash](screenshots/02-community-verified-hash.png)

![Get-FileHash Confirmation](screenshots/03-Get-FileHash-Confirmation.png)

**Validation Sources:**
- **Community Verification:** Credit to user **theMadSpektre** for confirming this hash through community channels
- **Independent Confirmation:** Cross-referenced with:
  - [Bowne Consulting](https://bowneconsulting.com/tech-training-guides/hyper-v-utm-windows-server-2022-on-mac/) (May 2023) - lists matching hash for Eval ISO
  - GitHub windows-evaluation-isos-scraper JSON output for version 10.0.20348.587
  - [Nixuz Blog](https://www.nixuz.com/tech-guides/safe-iso-downloads/) (July 2025) - community-verified hashes
  - Microsoft Tech Community threads (2023) with user confirmations

**Important Note:** Microsoft's lack of publicly accessible hash validation for evaluation ISOs necessitates community verification. Official hashes are only available behind Visual Studio Subscriptions paywalls, making community-driven validation essential for security-conscious deployments. Props to the community for filling this gap.

---

### 4. Evaluation License Warning

⚠️ **Critical Activation Requirements:**

**10-Day Activation Window:**
- This evaluation VM requires internet activation within 10 days using `slmgr /ato` (run in Administrator Command Prompt)
- **Failure to activate will result in automatic shutdown**, even if Active Directory is configured
- AD skills won't save you from license enforcement—activation is mandatory

**180-Day Expiration:**
- Without a subscription or product key, the VM becomes unusable after 180 days
- Plan accordingly: this lab is designed for skill-building sprints, not long-term production use
- Options after expiration:
  - Rebuild the lab with a fresh evaluation ISO
  - Purchase a Windows Server license for permanent use
  - Export and archive your configurations before expiration

**Due Diligence:**
- Back up your work regularly (checkpoints and exports)
- Don't get attached to the VM—the evaluation clock is unforgiving
- Budget for a license key if this lab becomes essential to your workflow

*Lessons learned from experience: activation failures are not fun to troubleshoot at the 10-day mark.*

---

## VM Creation with PowerShell Automation

### 1. Launch the PowerShell Script

**Prerequisites:**
- PowerShell 7 required (install from [github.com/PowerShell/PowerShell](https://github.com/PowerShell/PowerShell) if needed)
- Administrator privileges (right-click PowerShell → Run as Administrator)

**Run the script:**
```powershell
pwsh -ExecutionPolicy Bypass -File C:\Users\[YourUsername]\Documents\PowerShell\LabVMTools.ps1
```

![VM Creation Tool Loaded](screenshots/04-LabVMTools.png)

**Security Note:** The `-ExecutionPolicy Bypass` flag allows running unsigned scripts locally. Safe for your own code, exercise caution with third-party scripts.

---

### 2. Access the Tools Menu

**Activate the interactive menu:**
```powershell
tools
```

- Respond with `Y` when prompted: "Would you like to access your tools? (Y/N)"
- This loads the menu displaying available commands:
  - `New-LabVM` - Create new VM (Win11 or AD-Server)
  - `Delete-LabVM` - Safely remove existing VM
  - `Get-MyVMSwitches` - List virtual switches
  - `Get-MyVMAdapters` - Show VM network adapters

---

### 3. Create the AD Server VM

**Initiate VM creation:**
```powershell
New-LabVM
```

**Follow the prompts:**
1. Enter VM type: `AD-Server`
2. **Safety confirmation** (if VM already exists):
   - Script prompts: "Type the VM name 'AD-Lab-DC' followed by 'DELETE' to confirm deletion"
   - **Test the safety mechanism:** Type `AD-Lab-DC nope` (aborts, preserves existing VM)
   - **To proceed with deletion:** Type `AD-Lab-DC DELETE` exactly as shown

![VM Creation Process](screenshots/05-VM-CREATION.png)

**Expected output:**
```
Creating internal switch 'ADLabSwitch' for AD lab...
Creating Gen 2 VM 'AD-Lab-DC'...
Boot order set: DVD first for install.
Checkpoint 'Fresh-Create-AD-Server' created.
VM 'AD-Lab-DC' created successfully. Next: ...
```

![VM Deletion Safety Feature](screenshots/08-VM-Deletion-Tool.png)

**What the script does automatically:**
- Creates internal virtual switch (`ADLabSwitch`) for isolated lab networking
- Provisions Generation 2 VM with:
  - 4GB RAM
  - 60GB dynamic VHD
  - 2 virtual processors
  - Secure Boot enabled
- Mounts Windows Server 2022 ISO
- Sets boot order (DVD first for installation)
- Creates initial checkpoint for easy reset

---

### 4. Verify VM Creation

**Check via Hyper-V Manager:**
- Open Hyper-V Manager (search in Start menu)
- Refresh and confirm `AD-Lab-DC` appears in VM list

![Hyper-V Manager Verification](screenshots/06-VM-Creation-Verified.png)

**Verify via PowerShell:**
```powershell
Get-VM -Name AD-Lab-DC | Select Name, State, Generation, MemoryStartup
```

![PowerShell VM Verification](screenshots/07-VM-Verified.png)

**Additional checks:**
- Confirm VM is in "Off" state (ready for installation)
- Verify Generation 2 architecture
- Check memory allocation (4096 MB)

**Script behavior note:** The automation pauses WSL2 if running (prevents Hyper-V conflicts). Verify with `wsl --status` before and after VM creation.

---

## VM Setup and Active Directory Installation

### 5. Start and Connect to the VM

**Start the VM:**
```powershell
Start-VM -Name AD-Lab-DC
```

**Connect to VM console:**
```powershell
Start-Process vmconnect.exe -ArgumentList "localhost", "AD-Lab-DC"
```

![VM Connection](screenshots/09-start-vm.png)

**Troubleshooting Note:**
- If `vmconnect.exe` fails with "drive not found" error, this is typically caused by WSL2 interference
- **Workaround:** Pause WSL2 before connecting
  ```powershell
  wsl --shutdown
  wsl --status  # Verify WSL2 is stopped
  ```
- **Alternative:** Manually open Hyper-V Manager → Right-click `AD-Lab-DC` → Select "Connect"
- Resume WSL2 after setup if needed: `wsl`

---

### 6. Install Windows Server 2022

**Follow the installation wizard:**

1. **Language/Region Settings:**
   - Language: English (United States)
   - Time/Currency: Your preferences
   - Keyboard: US

2. **Edition Selection:**
   - Choose: **Windows Server 2022 Standard Evaluation (Desktop Experience)**
   - *Note:* Desktop Experience provides the full GUI—essential for learning AD management

3. **License Agreement:**
   - Accept the license terms

4. **Installation Type:**
   - Select: **Custom: Install Windows only (advanced)**

5. **Disk Configuration:**
   - Use default drive (no partitioning needed for lab purposes)
   - Click "Next" to begin installation

![Windows Server Installation](screenshots/10-VM-GUI-CONFIG.png)

**Installation progress:**
- Wait 5-10 minutes (varies by hardware)
- VM will reboot automatically

**Set Administrator password:**
- When prompted, create a strong password (e.g., `P@ssw0rd2025!`)
- **Remember this password**—you'll need it for domain administration

---

### 7. Verify Server Manager

**Initial login:**
- Press `Ctrl+Alt+Delete` (in VM window: Action menu → Ctrl+Alt+Delete)
- Log in with Administrator account and password

**Server Manager verification:**
- Server Manager opens automatically after login
- Dashboard displays:
  - Server name: `AD-Lab-DC`
  - Basic system information
  - Roles and features status (currently none installed)

![Server Manager Dashboard](screenshots/11-Server-Manager.png)

---

### 8. Check VM Status from Host

**Verify VM is running properly:**
```powershell
Get-VM -Name AD-Lab-DC | Select Name, State, CPUUsage, Uptime
```

**Expected output:**
- **State:** Running
- **CPUUsage:** <10% at idle (varies during activity)
- **Uptime:** Non-zero value (confirms successful boot)

![VM Running in Hyper-V](screenshots/12-VM-Running-Hyper-V.png)

**Health indicators:**
- Green status in Hyper-V Manager
- Responsive console window
- No error messages in VM console

---

### 9. Install Active Directory Domain Services

**In the VM, open PowerShell as Administrator:**
- Start menu → Search "PowerShell" → Right-click → "Run as Administrator"

**Verify AD-DS is available:**
```powershell
Get-WindowsFeature -Name AD-Domain-Services
```
- Confirm feature is listed but not installed (no `[X]` in output)

**Install Active Directory Domain Services:**
```powershell
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools
```

![AD-Domain-Services Installation](screenshots/13-Get-Windows-Feature.png)

**Installation process:**
- Wait for installation to complete (3-5 minutes)
- Verify success in output:
  ```
  Success Restart Needed Exit Code      Feature Result
  ------- -------------- ---------      --------------
  True    No             Success        {Active Directory Domain Services, Group P...}
  ```

**What gets installed:**
- Active Directory Domain Services role
- AD management tools (ADUC, AD Sites and Services, etc.)
- PowerShell AD module
- Group Policy management tools

**Troubleshooting:**
- If installation fails with "feature not found" error:
  - Verify internet connectivity: `ping 8.8.8.8`
  - Update help files: `Update-Help`
  - Retry installation

---

### 10. Configure Active Directory Forest

**Create the AD forest and domain:**

In the VM's PowerShell (Administrator), run:
```powershell
Install-ADDSForest -DomainName "lab.local" -InstallDns -SafeModeAdministratorPassword (ConvertTo-SecureString "P@ssw0rd2025!" -AsPlainText -Force) -Force
```

![ADDSForest Installation](screenshots/14-Install-ADDSForest.png)

**Command explanation:**
- `-DomainName "lab.local"` - Creates new forest with this domain name
- `-InstallDns` - Automatically installs and configures DNS server role
- `-SafeModeAdministratorPassword` - Sets Directory Services Restore Mode (DSRM) password
- `-Force` - Bypasses confirmation prompts

**Installation process:**
- Configuration takes 5-10 minutes
- Multiple services are configured:
  - Active Directory database
  - DNS zones and records
  - SYSVOL and NETLOGON shares
  - Kerberos authentication
- **VM reboots automatically** when complete

**Post-reboot login:**
- **Important:** Login context changes from local to domain
- Use domain credentials: `lab\Administrator` (not just `Administrator`)
- Password: Same as before (`P@ssw0rd2025!`)

**Common confusion:** Many users expect the local Administrator account post-reboot. AD changes the authentication context to the domain. The format is `DOMAIN\Username`.

---

### 11. Verify Active Directory and Forest

**After reboot, log in as `lab\Administrator`**

**Open PowerShell (Administrator) and run:**
```powershell
Get-ADDomain
```
```powershell
Get-ADForest
```

![AD Domain and Forest Verification](screenshots/16-Get-Domain-Get-Forest.png)

**Verify the following output:**

**Get-ADDomain expected results:**
```
DistinguishedName : DC=lab,DC=local
DNSRoot          : lab.local
DomainMode       : Windows2016Domain
NetBIOSName      : LAB
PDCEmulator      : AD-Lab-DC.lab.local
```

**Get-ADForest expected results:**
```
Name             : lab.local
ForestMode       : Windows2016Forest
DomainNamingMaster : AD-Lab-DC.lab.local
SchemaMaster     : AD-Lab-DC.lab.local
Sites            : {Default-First-Site-Name}
Domains          : {lab.local}
```

**What this confirms:**
- ✅ Forest and domain successfully created
- ✅ Domain controller operational (`AD-Lab-DC.lab.local`)
- ✅ DNS properly configured
- ✅ All FSMO roles assigned to this DC
- ✅ Default site created

---

## Network Configuration and Activation

### 12. Activate the Evaluation VM (Internet Required)

⚠️ **CRITICAL:** Activate **within 10 days** using `slmgr /ato` or the VM **will shut down automatically** (per Step 4 warning).

**Problem:** The internal switch (`ADLabSwitch`) created by the script does **not provide internet access** by default. This is a common Hyper-V limitation—internal switches lack NAT routing and external DNS resolution.

---

#### 12.1 Test Internal Switch Connectivity (Expected: Fail)

**In the VM (Admin PowerShell):**
```powershell
ping 8.8.8.8
nslookup google.com
```

**Expected failure output:**
```
Ping request could not find host 8.8.8.8. Please check the name and try again.

DNS request timed out.
    timeout was 2 seconds.
Server:  UnKnown
Address:  ::1
```

**Why this fails:**
- Internal switch provides VM-to-VM communication only
- No routing to host network or internet
- DNS queries fail (no external resolver access)

---

#### 12.2 Solution: Create External Switch (Bifrost)

**On the HOST machine (Admin PowerShell):**

**Step 1: Check for existing external switch:**
```powershell
Get-VMSwitch
```

![List Existing Switches](screenshots/Get-VM-Swtich-Bifrost.png)

Look for a switch with `SwitchType: External`. If none exists, create one.

**Step 2: Create Bifrost external switch:**
```powershell
$adapter = (Get-NetAdapter | Where-Object {$_.Status -eq "Up" -and $_.Name -notlike "vEthernet*"}).Name
New-VMSwitch -Name "Bifrost" -NetAdapterName $adapter -AllowManagementOS $true
```

![Bifrost Switch Created](screenshots/Bifrost-New-VM-Switch.png)

**What this does:**
- Automatically selects your active physical network adapter
- Excludes Hyper-V virtual adapters (filters out `vEthernet*`)
- Creates external switch bridged to physical network
- `-AllowManagementOS $true` keeps host network connectivity

**Step 3: Connect VM to Bifrost:**
```powershell
Connect-VMNetworkAdapter -VMName "AD-Lab-DC" -SwitchName "Bifrost"
Start-VM -Name "AD-Lab-DC"
```

**Result:** VM now has internet access through your physical network adapter.

---

#### 12.3 Configure DHCP and Test Internet

**In the VM (Admin PowerShell):**
```powershell
ipconfig /renew
ipconfig /all
```

![DHCP IP Assignment](screenshots/20-Verify-VM-IP.png)

**Verify DHCP assigned:**
- IPv4 Address (e.g., 192.168.1.x)
- Subnet Mask
- Default Gateway
- DNS Servers

**Test internet connectivity:**
```powershell
ping 8.8.8.8
ping google.com
```

![Internet Connectivity Verified](screenshots/Ipconfig-renew-ping.png)

**Expected successful output:**
```
Reply from 8.8.8.8: bytes=32 time<1ms TTL=64
Reply from 142.250.80.46: bytes=32 time=15ms TTL=117
```

**Troubleshooting if ping fails:**
- Verify host machine has internet access
- Check VM is connected to Bifrost switch in Hyper-V Manager
- Restart VM networking: `Restart-NetAdapter -Name "Ethernet"`

---

#### 12.4 Activate Windows Server

**In the VM (Admin Command Prompt, not PowerShell):**
```cmd
slmgr /ato
```

**Wait for activation:**
- Command runs in background (15-30 seconds)
- Popup confirms: "Activating Windows(R), ServerStandard edition..."
- Success message: "Product activated successfully."

![Activation Confirmation](screenshots/17-slmgr.png)

**Verify activation status:**
```cmd
slmgr /xpr
```

![Activation Expiration Check](screenshots/slmgr-xpr.png)

**Expected output:**
```
Windows(R), ServerStandard edition:
The machine is permanently activated.
```
*(Note: "Permanently" means for the 180-day evaluation period)*

**If activation fails:**
- Verify internet access: `ping activation.microsoft.com`
- Check firewall isn't blocking outbound port 80/443
- Wait 5 minutes and retry `slmgr /ato`
- Use `slmgr /dli` for detailed license information and error codes

---

#### 12.5 Network Adapter Naming Convention (Optional Theme)

**Why naming matters:**
- Hyper-V auto-creates adapters with generic names (`Ethernet`, `Ethernet 2`)
- Clear naming helps troubleshooting in complex environments
- Consistency aids documentation and team collaboration

**My naming theme: Norse mythology** (Bifrost switch → Mjolnir adapter)
- **Bifrost** = Rainbow bridge connecting realms (host ↔ VM internet access)
- **Mjolnir** = Thor's hammer (smashing packets through the network!)

**Whatever floats your nerdy little boat!** (Star Wars, Marvel, LOTR—takes one to know one, right?)

**In the VM (Admin PowerShell):**

**Step 1: List current adapters:**
```powershell
Get-NetAdapter
```

![Get Network Adapter](screenshots/18-VM-NET-ADAPTER.png)

**Step 2: Rename to Mjolnir (or your choice):**
```powershell
Rename-NetAdapter -Name "Ethernet" -NewName "Mjolnir"
```
*If Hyper-V created "Ethernet 2", adjust accordingly*

**Step 3: Verify new name:**
```powershell
Get-NetAdapter | Select Name, Status, LinkSpeed
```

![Renamed Adapter](screenshots/19-VM-IP-Alias.png)

---

**Optional: Configure static IP fallback (if switching back to internal network later):**
```powershell
New-NetIPAddress -InterfaceAlias "Mjolnir" -IPAddress 192.168.1.24 -PrefixLength 24 -DefaultGateway 192.168.1.1
Set-DnsClientServerAddress -InterfaceAlias "Mjolnir" -ServerAddresses ("8.8.8.8","8.8.4.4")
```

**Use case:** If you return to `ADLabSwitch` for isolated lab work, this preserves a known IP configuration.

**Theme summary:**
- **Bifrost** = Bridge to internet (external switch)
- **Mjolnir** = Network adapter hammering packets to their destination!

Name your infrastructure however it helps you remember topology and function. The Norse theme just makes me smile every time I troubleshoot networking. 😄

---

## Active Directory User and Group Management

### 13. Create Organizational Units, Users, and Groups

**Open Active Directory Users and Computers:**
- Start menu → Search `dsa.msc` → Enter
- OR: Server Manager → Tools → Active Directory Users and Computers

**Create Organizational Unit (OU):**
1. Right-click `lab.local` domain → **New → Organizational Unit**
2. Name: `LabUsers`
3. Uncheck "Protect container from accidental deletion" (lab environment)
4. Click OK

---

**Create test user:**

1. Right-click `LabUsers` OU → **New → User**
2. Fill in user details:
   - First name: `Test`
   - Last name: `User`
   - User logon name: `testuser`
3. Click Next
4. Set password: `TestP@ss2025!`
5. Configure password options:
   - ✅ User must change password at next logon (uncheck for lab convenience)
   - ✅ Password never expires (check for lab convenience)
6. Click Next → Finish

---

**Create security group:**

1. Right-click `LabUsers` OU → **New → Group**

![New Group Creation](screenshots/003-Lab-Practice-Add-User.png)

2. Group name: `LabAdmins`
3. Group scope: **Global**
4. Group type: **Security**
5. Click OK

---

**Add testuser to LabAdmins group:**

**Method 1: From user object:**
1. Right-click `testuser` → **Add to a group**

![Right-click testuser](screenshots/002-Right-click-testuser.png)

2. Type `LabAdmins` → Click "Check Names"
3. Click OK

**Method 2: From group object:**
1. Right-click `LabAdmins` → **Properties**
2. **Members** tab → Click **Add**
3. Type `testuser` → Click "Check Names"

![Add testuser to group](screenshots/001-testuser-to-LabAdmins.png)

4. Click OK → Apply

**Verify membership:**
- Double-click `testuser` → **Member Of** tab
- Should show `LabAdmins` group

![Confirmed Group Membership](screenshots/004-Lab-Practice-New-User-Confirmed.png)

---

### 14. Test User Login from Client Machine

**Prerequisites:**
- Second VM or physical machine on same network
- Machine must be able to reach `AD-Lab-DC` (verify with `ping AD-Lab-DC.lab.local`)

**Join the lab.local domain:**

1. **Configure DNS on client machine:**
   - Network adapter settings → IPv4 Properties
   - Preferred DNS: IP address of `AD-Lab-DC` (find with `ipconfig /all` on DC)
   - Example: `192.168.1.24`

2. **Join domain:**
   - Right-click Start → **System**
   - Click "Change settings" next to computer name
   - Click **Change** button
   - Select **Domain** radio button
   - Enter: `lab.local`
   - Click OK
   - **Credentials prompt:**
     - Username: `lab\Administrator`
     - Password: `P@ssw0rd2025!`
   - **Success message:** "Welcome to the lab.local domain"
   - Restart when prompted

3. **Log in as test user:**
   - At Windows login screen, click "Other user"
   - Username: `lab\testuser` (or just `testuser` if domain dropdown shows)
   - Password: `TestP@ss2025!`

![Test User Login](screenshots/Other-User-Login.png)

**Verify successful login:**
- User desktop loads
- Check in PowerShell: `whoami` → Should return `lab\testuser`
- Verify network: `whoami /groups` → Should show `LAB\LabAdmins` membership

![Remote AD Lab Access](screenshots/Remote-AD-Lab-Access.png)

**Troubleshooting failed domain join:**
- Verify DNS points to DC IP (not 8.8.8.8)
- Test DNS resolution: `nslookup lab.local` → Should return DC IP
- Ping DC: `ping AD-Lab-DC.lab.local`
- Ensure both machines on same virtual switch (Bifrost)
- Check Windows Firewall on DC isn't blocking SMB/Kerberos
- If WSL2 is running on host, pause it: `wsl --shutdown`

---

## Backup and Disaster Recovery

### 15. Create VM Checkpoints and Exports

**Why backup is critical:**
- Evaluation VM expires after 180 days (per Step 4)
- Misconfigurations happen (especially when learning)
- Checkpoints allow instant rollback
- Exports enable full VM recovery or migration

---

**Create checkpoint on the host:**
```powershell
Checkpoint-VM -Name AD-Lab-DC -SnapshotName "Post-AD-Setup-Functional"
```

**Verify checkpoint in Hyper-V Manager:**
- Open Hyper-V Manager
- Right-click `AD-Lab-DC` → **Checkpoints**
- Confirm "Post-AD-Setup-Functional" appears with timestamp

![Checkpoint Created](screenshots/Hyper-VManager-Backups.png)

---

**Export VM for long-term backup:**
```powershell
Export-VM -Name AD-Lab-DC -Path "D:\VMs\Backups\AD-Lab-DC"
```

**What gets exported:**
- VM configuration files
- Virtual hard disk (VHDX)
- Checkpoint data
- VM state (if running)

**Export location:** `D:\VMs\Backups\AD-Lab-DC\` contains complete VM copy

**Backup best practices:**
- Create checkpoints before major changes (GPO edits, schema updates)
- Export VM monthly or before evaluation expiration
- Test restore procedures (import the export to verify integrity)
- Document checkpoint names with dates and purpose

![VM Backup Reminder](screenshots/BACK-UP-YOUR-VMS.png)

---

**Restore from checkpoint:**
```powershell
Restore-VMCheckpoint -VMName AD-Lab-DC -Name "Post-AD-Setup-Functional" -Confirm:$false
```

**Import exported VM:**
1. Hyper-V Manager → **Action → Import Virtual Machine**
2. Browse to `D:\VMs\Backups\AD-Lab-DC\`
3. Select import type:
   - **Copy** (creates new VM, keeps original export)
   - **Move** (imports and deletes export)
4. Complete wizard

---

**Evaluation expiration reminder:**

![Activation Status](screenshots/slmgr-xpr.png)

**After 180 days, your options:**
1. **Rebuild from scratch:**
   - Download fresh ISO
   - Redeploy using `New-LabVM` script
   - Restore AD configuration from documentation

2. **Purchase Windows Server license:**
   - Apply license key: `slmgr /ipk YOUR-LICENSE-KEY`
   - Activate: `slmgr /ato`
   - Converts evaluation to licensed version (no reinstall needed)

3. **Archive and preserve knowledge:**
   - Export final checkpoint before expiration
   - Document all configurations (users, groups, GPOs)
   - Save PowerShell scripts and customizations

**The evaluation countdown is real.** Plan your lab activities accordingly and back up religiously.

---

## Troubleshooting Guide

### Common Issues and Solutions

**Activation failures (`slmgr /ato` errors):**
- ✅ Verify internet connectivity: `ping 8.8.8.8`, `ping activation.microsoft.com`
- ✅ Check DNS settings: Should use external DNS (8.8.8.8) or router
- ✅ Confirm VM connected to Bifrost switch (not ADLabSwitch internal)
- ✅ Wait 5 minutes between retry attempts
- ✅ Check detailed status: `slmgr /dli` shows error codes
- ✅ Ensure Windows Firewall allows outbound HTTPS (port 443)

**Domain join failures:**
- ✅ Verify client DNS points to DC IP (not 8.8.8.8 or router)
- ✅ Test DNS resolution: `nslookup lab.local` → Should return DC IP
- ✅ Ping domain controller: `ping AD-Lab-DC.lab.local`
- ✅ Confirm both machines on same Hyper-V switch
- ✅ Check time synchronization: Client and DC must be within 5 minutes
- ✅ Verify AD DS service running: `Get-Service -Name ADWS,DNS,Netlogon` on DC

**User login failures (`lab\testuser` can't authenticate):**
- ✅ Confirm user account exists: `Get-ADUser testuser` on DC
- ✅ Check account is enabled: User Properties → Account tab → "Account is disabled" unchecked
- ✅ Verify password hasn't expired: User Properties → Account tab
- ✅ Test authentication from DC: `runas /user:lab\testuser cmd`
- ✅ Check client can reach DC on Kerberos ports: `Test-NetConnection -ComputerName AD-Lab-DC -Port 88`

**Group Policy not applying:**
- ✅ Verify GPO linked to correct OU: Group Policy Management → Expand forest → Check linkage
- ✅ Force update on client: `gpupdate /force`
- ✅ Check policy application: `gpresult /r` (shows applied policies)
- ✅ Verify user/computer in correct OU: Active Directory Users and Computers
- ✅ Ensure DC replication complete: `repadmin /replsummary` on DC
- ✅ Check GPO permissions: User/group must have "Read" and "Apply group policy" rights

**Networking issues (VM can't reach internet or domain):**
- ✅ **WSL2 interference:** Pause WSL2 on host (`wsl --shutdown`, verify with `wsl --status`)
- ✅ Verify switch type: Internal switches don't provide internet (use Bifrost external)
- ✅ Check network adapter connected: Hyper-V Manager → VM Settings → Network Adapter
- ✅ Renew DHCP lease: `ipconfig /release`, `ipconfig /renew`
- ✅ Flush DNS cache: `ipconfig /flushdns`
- ✅ Test host connectivity first: Ensure host has working internet

**AD DS installation failures:**
- ✅ Verify internet access during install: Feature packages download from Windows Update
- ✅ Check Windows Update service: `Get-Service -Name wuauserv` → Should be Running
- ✅ Update PowerShell help: `Update-Help` (fixes cmdlet recognition issues)
- ✅ Retry with verbose output: `Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools -Verbose`
- ✅ Check prerequisite features: .NET Framework 4.x must be installed

**vmconnect.exe "drive not found" error:**
- ✅ **Primary cause:** WSL2 conflict with Hyper-V
- ✅ **Solution:** Pause WSL2 (`wsl --shutdown`) before connecting to VM
- ✅ **Alternative:** Use Hyper-V Manager GUI (Action → Connect) instead of PowerShell command
- ✅ Verify VM is actually running: `Get-VM -Name AD-Lab-DC | Select State`
- ✅ Check Hyper-V service status: `Get-Service -Name vmms` → Should be Running

**10-day activation deadline missed:**
- ⚠️ **VM will shut down automatically after 10 days without activation**
- ❌ No workaround exists—Microsoft enforces strictly
- ✅ If already shut down: Connect to Bifrost switch, boot VM, immediately run `slmgr /ato`
- ✅ If activation fails after deadline: May require reinstall from checkpoint before day 10
- 🛡️ **Prevention:** Activate immediately after Windows Server installation completes

**180-day evaluation expiration approaching:**
- ✅ Check remaining time: `slmgr /xpr`
- ✅ Option 1: Export VM before expiration, rebuild with fresh ISO
- ✅ Option 2: Purchase Windows Server license, apply with `slmgr /ipk [key]`
- ✅ Option 3: Document all configurations, treat as learning checkpoint

---

## Skills Demonstrated

### Active Directory & Identity Management
- ✅ **Forest and Domain Deployment** - Complete AD DS installation from bare metal
- ✅ **Organizational Unit Structure** - Creating OUs for logical user/computer grouping
- ✅ **User Account Management** - User creation, password policies, account properties
- ✅ **Group Administration** - Security group creation, membership management
- ✅ **Authentication Troubleshooting** - Kerberos, NTLM, domain join issues
- ✅ **DNS Integration** - DNS zone creation, SRV record configuration for AD

### Hyper-V Virtualization
- ✅ **VM Lifecycle Management** - Creation, configuration, checkpoints, exports
- ✅ **Virtual Networking** - Internal vs. external switches, adapter configuration
- ✅ **Generation 2 VMs** - UEFI boot, Secure Boot, TPM (Win11 compatibility)
- ✅ **Resource Allocation** - Memory, CPU, disk sizing for workloads
- ✅ **Checkpoint Strategy** - Creating rollback points, testing restore procedures

### PowerShell Automation
- ✅ **Custom Functions** - Reusable VM deployment automation (`New-LabVM`, `Delete-LabVM`)
- ✅ **Error Handling** - Safety confirmations, input validation, graceful failures
- ✅ **Interactive Menus** - User-friendly CLI interfaces for complex operations
- ✅ **Module Imports** - Hyper-V and AD PowerShell module management
- ✅ **Parameter Validation** - `ValidateSet`, mandatory parameters, type checking

### Windows Server Administration
- ✅ **Server Core vs. Desktop Experience** - Choosing appropriate installation types
- ✅ **Service Management** - Configuring and troubleshooting Windows services
- ✅ **Network Configuration** - Static IPs, DHCP, DNS client settings
- ✅ **Firewall Management** - Windows Firewall rules for AD services
- ✅ **Remote Administration** - Managing servers via PowerShell remoting

### Networking & Troubleshooting
- ✅ **TCP/IP Fundamentals** - IP addressing, subnetting, gateway configuration
- ✅ **DNS Resolution** - Forward/reverse lookups, SRV records, troubleshooting
- ✅ **DHCP Client Configuration** - Lease management, IP renewal
- ✅ **Connectivity Testing** - Ping, tracert, Test-NetConnection, nslookup
- ✅ **WSL2 Conflict Resolution** - Understanding Hyper-V/WSL2 networking conflicts

### Security & Best Practices
- ✅ **Hash Verification** - ISO integrity validation using SHA256
- ✅ **Principle of Least Privilege** - User account rights, group membership
- ✅ **Backup and Recovery** - Checkpoint strategy, export procedures, disaster recovery
- ✅ **Directory Services Restore Mode** - DSRM password configuration
- ✅ **Evaluation License Management** - Understanding activation requirements, expiration

### Documentation & Knowledge Transfer
- ✅ **Technical Writing** - Step-by-step guides with command examples
- ✅ **Visual Documentation** - Screenshot annotation, process illustration
- ✅ **Troubleshooting Guides** - Common issues with resolution paths
- ✅ **Code Comments** - PowerShell function documentation, inline explanations

---

## Real-World Applications

### IT Infrastructure Roles

**What recruiters hear: "AD experience"**
- Password resets in Active Directory Users & Computers
- Unlocking user accounts
- Basic group membership changes

**What this project demonstrates:**
- **Systems Administrator:** Full infrastructure deployment, not just account management
- **Identity Engineer:** Understanding forest architecture, domain trusts, DNS integration
- **DevOps Engineer:** Infrastructure automation with PowerShell, repeatable deployments
- **Technical Architect:** Designing virtualized AD environments with proper segmentation

### Skills Transfer to Production Environments

**This lab mirrors enterprise scenarios:**

1. **Multi-Domain Forests:**
   - Current: Single domain (`lab.local`)
   - Production: Multiple domains with trust relationships
   - **Skill transfer:** Understanding forest/domain structure, DNS namespaces

2. **Disaster Recovery:**
   - Current: Checkpoints and exports
   - Production: Backup domain controllers, AD Recycle Bin, forest recovery
   - **Skill transfer:** Backup strategy, restoration procedures, DSRM usage

3. **Automation at Scale:**
   - Current: PowerShell functions for VM creation
   - Production: CI/CD pipelines deploying hundreds of servers
   - **Skill transfer:** Scripting fundamentals, error handling, idempotency

4. **Network Segmentation:**
   - Current: Internal lab switch vs. external internet access
   - Production: DMZ, internal networks, firewall rules
   - **Skill transfer:** Understanding network isolation, routing, switch types

5. **User Management:**
   - Current: Manual user/group creation
   - Production: Automated provisioning via LDAP, SCIM, or HR systems
   - **Skill transfer:** AD schema, group nesting, permission delegation

---

## Project Expansion Ideas

**Level up this lab for portfolio enhancement:**

### Intermediate Challenges
- **Add second domain controller** (replication, FSMO role transfer)
- **Implement Group Policy Objects** (password policies, software deployment)
- **Configure DHCP server role** on AD-Lab-DC
- **Set up WSUS** (Windows Server Update Services) for patch management
- **Create file shares** with NTFS + Share permissions

### Advanced Challenges
- **Multi-site AD replication** (configure second site with bridgehead server)
- **Certificate Services** (PKI infrastructure for domain)
- **Active Directory Federation Services** (ADFS for SSO)
- **Read-Only Domain Controller** (RODC for branch office scenario)
- **AD backup automation** (scheduled exports + System State backups)

### DevOps Integration
- **Terraform/Bicep** - Infrastructure-as-Code for VM deployment
- **Ansible/DSC** - Configuration management for AD setup
- **CI/CD Pipeline** - Automated testing of AD changes
- **Monitoring** - Grafana + Prometheus for DC health
- **Logging** - Centralized log aggregation (ELK stack)

---

## Resources & Further Learning

### Official Microsoft Documentation
- **Active Directory Domain Services:** https://docs.microsoft.com/en-us/windows-server/identity/ad-ds/
- **Hyper-V on Windows Server:** https://docs.microsoft.com/en-us/windows-server/virtualization/hyper-v/
- **PowerShell Documentation:** https://docs.microsoft.com/en-us/powershell/
- **Windows Server Evaluation:** https://www.microsoft.com/en-us/evalcenter/

### Community Resources
- **r/sysadmin** - System administrator community (troubleshooting, best practices)
- **TechNet Forums** - Microsoft community support
- **PowerShell.org** - PowerShell learning resources and forums
- **Bowne Consulting** - Practical Hyper-V guides and tutorials

### Recommended Certifications
- **Microsoft Certified: Windows Server Hybrid Administrator Associate**
- **CompTIA Server+** (prerequisite understanding)
- **Red Hat Certified System Administrator** (Linux equivalent skills)

---

## License & Disclaimer

**Software Licensing:**
- Windows Server 2022 Standard Evaluation - 180-day trial license
- Microsoft Evaluation Center Terms of Use apply
- Not licensed for production use without purchased license

**Project License:**
- Documentation and PowerShell scripts: MIT License (free to use, modify, distribute)
- Attribute to: Dillan Roby (github.com/DillanR1)

**Educational Disclaimer:**
This lab environment uses evaluation software for educational and skill-building purposes only. All configurations shown are designed for isolated, non-production learning environments. No client data, proprietary information, or production systems are included or represented.

**Security Notice:**
- Passwords shown (`P@ssw0rd2025!`) are examples for lab use only
- Never use example passwords in production
- Evaluation VMs should remain network-isolated from production systems
- Hash verification (Step 3) is critical—always verify ISOs before deployment

---

## Project Author

**Dillan Roby**  
**GitHub:** https://github.com/DillanR1  
**Portfolio:** [Your Portfolio URL]  
**LinkedIn:** [Your LinkedIn Profile]

**Certification Track:**
- CompTIA A+ (Certified)
- CompTIA Network+ (In Progress)
- CompTIA Security+ (Planned)
- Microsoft Certified: Azure Administrator Associate (Planned)

**Core Competencies:**
- Active Directory Domain Services architecture and administration
- Hyper-V virtualization and network management
- PowerShell automation and scripting
- Windows Server deployment and troubleshooting
- Infrastructure-as-Code principles
- Technical documentation and knowledge transfer

---

## Feedback & Contributions

**Found an issue or have suggestions?**
- Open an issue on GitHub: https://github.com/DillanR1/Windows-Server-Active-Directory/issues
- Submit a pull request with improvements
- Contact via LinkedIn for collaboration opportunities

**Community improvements welcome:**
- Additional troubleshooting scenarios
- PowerShell function enhancements
- Alternative deployment methods (Terraform, Ansible)
- Translation to other languages

---

*This lab was completed as part of ongoing IT infrastructure training and practical skills development. Last updated: December 2024*

**Activation Reminder:** Don't forget to activate within 10 days! 🚨

![Final Backup Reminder](screenshots/BACK-UP-YOUR-VMS.png)