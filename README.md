![micsrosoft downloads page](screenshots/GOD_MODE_ACTIVATE.png)
#
 
### ISO Setup and Validation
1. **Install the ISO**:
   - Download Windows Server 2022 Standard Evaluation (x64 English) from [microsoft.com/en-us/evalcenter/download-windows-server-2022](https://www.microsoft.com/en-us/evalcenter/download-windows-server-2022).
   #
![micsrosoft downloads page](screenshots/Microsoft-Downloads.png)
   
   - Save to `D:\VMs\ISOs\` (or your VM drive).
   # 
2. **Rename ISO to Match Script**:
   - Change the file name to `WinServer2022_English_x64.iso` if using the `New-LabVM` function in `LabVMTools.ps1` later in this guide. 
   
   #
   Original file name: 
   #
![Original downloaded file](screenshots/00-Server-Eval(ORIGINAL-FILE-NAME).png)
   #
   
   Example:
     ```powershell
     Move-Item -Path "D:\VMs\ISOs\SERVER_EVAL_x64FRE_en-us.iso" -Destination "D:\VMs\ISOs\WinServer2022_English_x64.iso"
     ```

![Original downloaded file](screenshots/01-Rename-Iso.png)
   
   #

   - If you’re a pro, tweak the function’s `$isoPath` variable or adjust the path if your VMs live on a different drive (e.g., `C:` vs. `D:`).

3. **Verify Hash**:
   - Run: `Get-FileHash -Path "D:\VMs\ISOs\WinServer2022_English_x64.iso" -Algorithm SHA256`
   - Expected SHA256: `3E4FA6D8507B554856FC9CA6079CC402DF11A8B79344871669F0251535255325`
   - **Validation**: Credit to user **theMadSpektre** on a community post for confirming this hash. I cross-checked with:
     - [Bowne Consulting](https://bowneconsulting.com/tech-training-guides/hyper-v-utm-windows-server-2022-on-mac/) (May 2023), listing this hash for the Eval ISO.
     - [GitHub windows-evaluation-isos-scraper](https://github.com/username/windows-evaluation-isos-scraper) JSON output for version 10.0.20348.587.
     - [Nixuz Blog](https://www.nixuz.com/tech-guides/safe-iso-downloads/) (July 2025), noting community-verified hashes.
     - [Microsoft Tech Community](https://techcommunity.microsoft.com) thread (2023) with user matches.
     #
![verified hash](screenshots/02-community-verified-hash.png)
#

![Get-FileHash](screenshots/03-Get-FileHash-Confirmation.png)


#
   - **Note**: Microsoft hides official hashes behind a login/paywall (e.g., Visual Studio Subscriptions), forcing a community workaround. This is amateur hour for a trillion-dollar company—kudos to the community for saving the day!

#
4. **Eval Warning**:
   - **10-Day Activation**: This evaluation VM requires internet activation within 10 days via `slmgr /ato` (admin Command Prompt) to avoid shutdown, even if you set up Active Directory. Skip this, and your VM borks—savvy AD skills won’t save it.
   - **180-Day Expiration**: Without a subscription or product key, the VM becomes unusable after 180 days. Plan accordingly; this lab is a sprint to build skills, not a long-term pet server unless you invest.
   - **Due Diligence**: Don’t get sentimental—axe falls hard if you skip activation or let the eval lapse. Backup your work or budget for a key if this lab’s your new bestie...speaking from experience.
#
### VM Creation



1. **Launch the Script**:
   - Open Windows PowerShell (search “PowerShell” in Start menu, right-click > Run as Administrator optional).
   - Run the script with PowerShell 7: `pwsh -ExecutionPolicy Bypass -File C:\Users\Dillan\Documents\PowerShell\LabVMTools.ps1`
     - **Note**: Requires PowerShell 7 (install from [github.com/PowerShell/PowerShell](https://github.com/PowerShell/PowerShell) if not present). The `-ExecutionPolicy Bypass` allows running unsigned scripts locally—safe for your code, caution with others.

![VM Creation Tool](screenshots/04-LabVMTools.png)
#
2. **Access the Tools Menu**:
   - Type `tools` and press Enter to activate the interactive menu.
   - Respond with `Y` when prompted: “Would you like to access your tools? (Y/N)”
   - This loads the menu showing available commands (e.g., `New-LabVM`, `Get-MyVMSwitches`).

3. **Create the AD VM**:
   - Type `New-LabVM` and press Enter.
   - When prompted “Enter VM type (Win11 or AD-Server)”, type `AD-Server` and press Enter.
   - **Safety Check**: If `AD-Lab-DC` exists, the script asks: “Type the VM name 'AD-Lab-DC' followed by 'DELETE' to confirm deletion (e.g., 'AD-Lab-DC DELETE')”.
     - Test safety: Type `AD-Lab-DC nope` (aborts, preserving the VM).
     - To proceed: Type `AD-Lab-DC DELETE` to remove the old VM and create a new one.
   - **Output**: Watch for confirmation of switch and VM creation, e.g.:
     ```
     Creating internal switch 'ADLabSwitch' for AD lab...
     Creating Gen 2 VM 'AD-Lab-DC'...
     Boot order set: DVD first for install.
     Checkpoint 'Fresh-Create-AD-Server' created.
     VM 'AD-Lab-DC' created successfully. Next: ...
     ```
# New-LabVM
![VM Creation Tool](screenshots/05-VM-CREATION.png)


# AD-Lab-DC DELETE
![VM Deletion Tool](screenshots/08-VM-Deletion-Tool.png)
#
4. **Verify Creation**:
   - Open Hyper-V Manager (search in Start), refresh, and confirm `AD-Lab-DC` appears.
   - Run: `Get-VM -Name AD-Lab-DC | Select Name, State, Generation, MemoryStartup` in PowerShell to check details.
   - **Screenshot**: Capture PowerShell output and Hyper-V Manager view for `screenshots/vm-create.png`.

**Note**: The script pauses WSL2 if running (check with `wsl --status` before/after) and mounts the ISO (`WinServer2022_English_x64.iso`) automatically. If the menu feels unclear, type exact function names (e.g., `New-LabVM`) as listed in the menu output.

#
![Hyper-V Manager](screenshots/06-VM-Creation-Verified.png)
#
![Get-VM Verification](screenshots/07-VM-Verified.png)



### VM Setup and Active Directory Installation
5. **Start the VM**:
   - In PowerShell, run: `Start-VM -Name AD-Lab-DC`
   - Connect to the VM using: `Start-Process vmconnect.exe -ArgumentList "localhost AD-Lab-DC"`
     - **Note**: If `vmconnect.exe` fails (e.g., due to WSL2 interference), manually open Hyper-V Manager, right-click `AD-Lab-DC`, and select **Connect**. This avoids a false "drive not found" bug caused by WSL2 conflicts.
     - **Workaround**: Pause WSL2 before connecting by running `wsl --shutdown`. Verify with `wsl --status`. Resume WSL2 after setup if needed.
   - **Screenshot**: Capture the VM connection process.
![VM Connection](screenshots/09-start-vm.png)

#

6. **Install Windows Server**:
   - In the VM GUI, follow the Windows Server 2022 setup wizard:
     - Select **Windows Server 2022 Standard Evaluation (Desktop Experience)**.
     - Accept the license terms and choose **Custom: Install Windows only (advanced)**.
     - Install on the default drive (no partitioning needed for lab purposes).
   - Wait for installation to complete (5-10 minutes, depending on hardware).
   - Set an Administrator password when prompted (e.g., a strong password like `P@ssw0rd2025!`).
   - **Screenshot**: Capture the setup wizard or initial login screen.
![VM GUI Install](screenshots/10-VM-GUI-CONFIG.png)

#

7. **Verify Server Manager**:
   - After login, Server Manager opens automatically.
   - Confirm the dashboard shows the server name (`AD-Lab-DC`) and basic system info.
   - **Screenshot**: Capture the Server Manager dashboard.
![Server Manager Dashboard](screenshots/11-Server-Manager.png)

#

8. **Check VM Status**:
   - On the host, open PowerShell and run: `Get-VM -Name AD-Lab-DC | Select Name, State, CPUUsage, Uptime`
   - Confirm the VM is **Running** with non-zero uptime and reasonable CPU usage (e.g., <10% at idle).
   - **Screenshot**: Capture the PowerShell output and Hyper-V Manager showing CPU and uptime.
![VM Running in Hyper-V](screenshots/12-VM-Running-Hyper-V.png)

#

9. **Install Active Directory Domain Services**:
   - In the VM, open PowerShell as Administrator (Start > Search "PowerShell" > Run as Administrator).
   - Run: `Get-WindowsFeature -Name AD-Domain-Services`
     - Confirm the feature is available but not installed (no `[X]` in the output).
   - Install the feature: `Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools`
     - **Note**: If the feature fails to install (e.g., "feature not found" bug), ensure the VM has internet access and run: `Update-Help` followed by `Install-WindowsFeature` again.
   - Wait for installation to complete and verify success in the output.
   - **Screenshot**: Capture the `Install-WindowsFeature` output.
![AD-Domain-Services Install](screenshots/13-Get-Windows-Feature.png)

#

10. **Configure Active Directory Forest**:
    - In the VM’s PowerShell (Administrator), run:
      ```powershell
      Install-ADDSForest -DomainName "lab.local" -InstallDns -SafeModeAdministratorPassword (ConvertTo-SecureString "P@ssw0rd2025!" -AsPlainText -Force) -Force

      - **Explanation**:
  - Creates a new AD forest with the domain `lab.local`.
  - Installs DNS automatically (`-InstallDns`).
  - Sets the Directory Services Restore Mode (DSRM) password.
- The VM will reboot automatically after configuration.
- **Note**: If prompted for credentials post-reboot, use `lab\Administrator` with the password set earlier (e.g., `P@ssw0rd2025!`). This can be confusing if you expect the local Administrator account—AD changes the context to the domain.
- **Screenshot**: Capture the `Install-ADDSForest` command or post-reboot login screen. ![ADDSForest Setup](screenshots/14-Install-ADDSForest.png)

#

### 11. Verify AD and Forest
- After reboot, log in as `lab\Administrator`.
- In PowerShell (Administrator), run:
  ```powershell
  Get-ADDomain
  Get-ADForest

- Confirm the domain (`lab.local`) and forest details appear correctly.
- **Example output**:
```
DistinguishedName : DC=lab,DC=local
DNSRoot          : lab.local
...
Forest           : lab.local
DomainControllers: {AD-Lab-DC.lab.local}
...
```


- **Screenshot**: Capture the `Get-ADDomain` and `Get-ADForest` output. ![AD Verification](screenshots/16-Get-Domain-Get-Forest.png)

### Troubleshooting Notes
- **WSL2 Conflict**: If Hyper-V connectivity fails, pause WSL2 (`wsl --shutdown`) before starting or connecting to the VM. This resolves most "drive not found" or connection errors.
- **AD Installation Bug**: If `Install-WindowsFeature` fails, verify internet connectivity (`ping 8.8.8.8`) and re-run. Alternatively, check the Server Manager GUI for errors under **Manage > Add Roles and Features**.
- **Login Confusion**: Post-AD setup, use `lab\Administrator` (not just `Administrator`) to log in. This catches many users off guard due to the domain context switch.

#

12. **Activate the Evaluation VM** (Internet Required):

![slmgr activation confirmation](screenshots/17-slmgr.png)

**Critical**: Activate **within 10 days** (`slmgr /ato`) or VM **shuts down** (per Step 4). **Internal switch (ADLabSwitch) fails NAT** — **common Hyper-V issue** (routing/DNS loopback).

#### **12.1 Test Internal Switch (Expected: Fail)**
**In VM** (Admin PowerShell):
```powershell
ping 8.8.8.8
nslookup google.com
```
**Expected**:
```
Reply from 192.168.1.10: Destination host unreachable.
DNS request timed out. Server: UnKnown Address: ::1
```

#### **12.2 Fix: Create/Connect External Switch (Bifrost)**
**On HOST** (Admin PowerShell):

1. **List switches**:
   ```powershell
   Get-VMSwitch
   ```
   - Look for **External** (e.g., Bifrost). If none → create.
   ![List Switches](screenshots/Get-VM-Swtich-Bifrost.png)

2. **Create Bifrost** (auto-picks Ethernet):
   ```powershell
   $adapter = (Get-NetAdapter | Where-Object {$_.Status -eq "Up" -and $_.Name -notlike "vEthernet*"}).Name
   New-VMSwitch -Name "Bifrost" -NetAdapterName $adapter -AllowManagementOS $true
   ```
   ![Bifrost Created](screenshots/Bifrost-New-VM-Switch.png)

3. **Connect VM**:
   ```powershell
   Connect-VMNetworkAdapter -VMName "AD-Lab-DC" -SwitchName "Bifrost"
   Start-VM -Name "AD-Lab-DC"
   ```


#### **12.3 DHCP + Test Internet**
**In VM**:
```powershell
ipconfig /renew
ipconfig /all
ping 8.8.8.8
ping google.com
```
![DHCP Success](screenshots/20-Verify-VM-IP.png)
![Internet Works](screenshots/Ipconfig-renew-ping.png)



#### **12.4 Activate**
**In VM** (Admin CMD):
```cmd
slmgr /ato
slmgr /xpr
```
**Expected**: "Windows is activated".
![Activation Confirmed](screenshots/17-slmgr.png)
![Activation Confirmed](screenshots/slmgr-xpr.png)

#### **12.5 Hygiene: Theme Naming (Mjolnir Adapter)**
**Naming = your choice** (Norse, Star Wars, etc.). I use **Thor theme** for clarity.

**Whatever floats your nerdy little boat! (Takes one to know one...c'mon)**

**In VM** (after internet):
1. **Rename adapter** (Hyper-V auto-created it):
   ```powershell
   Get-NetAdapter
   Rename-NetAdapter -Name "Ethernet" -NewName "Mjolnir"  # Or "Ethernet 2"
   ```
  ![Get adapter and rename](screenshots/18-VM-NET-ADAPTER.png)

2. **Optional fallback** (static IP/DNS if back on Internal):
   ```powershell
   New-NetIPAddress -InterfaceAlias "Mjolnir" -IPAddress 192.168.1.24 -PrefixLength 24 -DefaultGateway 192.168.1.1
   Set-DnsClientServerAddress -InterfaceAlias "Mjolnir" -ServerAddresses ("8.8.8.8","8.8.4.4")
   ```
![Rename adapter steps](screenshots/19-VM-IP-Alias.png)

**Bifrost = bridge to internet. Mjolnir = net adapter - hammering packets! Conquering connectivity! Theme yours!**

#

### 13. Create AD Users and Groups
- Open **Active Directory Users and Computers** (`dsa.msc`).
- Right-click `lab.local` > **New > Organizational Unit** > `LabUsers`.

**Create test user:**
- Right-click `LabUsers` > **New > User**.
  - First: `Test`, Last: `User`, Logon: `testuser`.
  - Password: `TestP@ss2025!` (uncheck change at logon).

**Create group:**
- Right-click `LabUsers` > **New > Group**.
  ![New Group Menu](screenshots/003-Lab-Practice-Add-User.png)
  - `LabAdmins` (Security, Global).

**Add testuser:**
- Right-click `testuser` > **Add to a group**.
  ![Right-click testuser](screenshots/002-Right-click-testuser.png)
- **OR** LabAdmins > Properties > **Members > Add** > `testuser`.
  ![Add testuser](screenshots/001-testuser-to-LabAdmins.png)
  ![Confirmed Member](screenshots/004-Lab-Practice-New-User-Confirmed.png)

14. **Test User Login**:
    - From another machine (or a new VM in the same Hyper-V environment), join the `lab.local` domain:
      - Ensure the VM is on the same virtual switch (`ADLabSwitch`) as `AD-Lab-DC`.
      - Set DNS to the IP of `AD-Lab-DC` (run `ipconfig /all` on the DC to find its IP).
      - Join via System Properties: Right-click Start > System > Change Settings > Change, select **Domain**, enter `lab.local`.
    - Log in as `lab\testuser` with the password (`TestP@ss2025!`).
    - **Note**: If login fails, verify DNS settings and ensure the DC is reachable (`ping AD-Lab-DC.lab.local`). WSL2 conflicts may disrupt networking—pause WSL2 (`wsl --shutdown`) if needed.
    - **Screenshot**: Capture the login screen or desktop of the test user. ![Test User Login](screenshots/Other-User-Login.png)

      ![VM Checkpoint](screenshots/Remote-AD-Lab-Access.png)
#

15. **Backup the VM**:
    - On the host, in PowerShell, run: `Checkpoint-VM -Name AD-Lab-DC -SnapshotName "Post-AD-Setup"`
    - Confirm the checkpoint in Hyper-V Manager (right-click `AD-Lab-DC` > Checkpoints).
    - **Note**: This creates a restore point to recover from misconfigurations. Export the VM for longer-term backup: `Export-VM -Name AD-Lab-DC -Path "D:\VMs\Backups\AD-Lab-DC"`
    ![Activation Confirmed](screenshots/Hyper-VManager-Backups.png)

 

#


    - **Note**: The evaluation VM expires after 180 days (per step 4). Plan to:
      - Rebuild the lab with a fresh ISO before expiration.
      - Purchase a Windows Server license for permanent use.
      - Export checkpoints regularly to preserve configurations.
    
![Activation Confirmed](screenshots/slmgr-xpr.png)

![VM Checkpoint](screenshots/BACK-UP-YOUR-VMS.png)


### Troubleshooting Notes (Updated)
- **Activation Issues**: If `slmgr /ato` fails, verify internet access (`ping 8.8.8.8`) and DNS settings. Run `slmgr /dli` for error details. Ensure activation within 10 days to avoid VM shutdowns.
- **Networking Problems**: If domain join or login fails, confirm the client VM uses `ADLabSwitch` and DNS points to `AD-Lab-DC`’s IP. Pause WSL2 (`wsl --shutdown`) on the host and verify with `wsl --status`.
- **Group Policy Errors**: If the GPO doesn’t apply, run `gpresult /r` on the client VM to check policy application. Ensure `testuser` is in `LabAdmins` and the GPO is linked to `LabUsers`.
- **AD Misconfiguration**: If user creation or GPO fails, restart `AD-Lab-DC` and verify AD services (`Get-Service -Name ADWS, DNS`). Use Server Manager’s **AD DS** tab for diagnostics.

### Final Notes
- **Resume-Worthy Skills**: This lab demonstrates proficiency in Active Directory (forest setup, user/group management, GPO), Hyper-V, PowerShell automation, and troubleshooting.
- **Expand the lab by:** 
  - Adding more users and complex GPOs (e.g., password policies).
  - Setting up a second DC for redundancy.
  - Testing client authentication with additional VMs.