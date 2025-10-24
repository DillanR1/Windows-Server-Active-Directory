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
   - **Due Diligence**: Don’t get sentimental—axe falls hard if you skip activation or let the eval lapse. Backup your work or budget for a key if this lab’s your new bestie.


