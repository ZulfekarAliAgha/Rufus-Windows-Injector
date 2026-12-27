💿 Rufus Windows Injector by Zulali
===================================================================
Inject answer files to skip setup and OOBE screens, keeping disk
selection manual, and prompt silent installation at first logon.

📋 Overview
-------------------------------------------------------------------
  Rufus Windows Injector is built for computer repair technicians
  who prepare repeat Windows installations on customer machines.
  It turns a Rufus Windows USB drive into a faster repeat install
  kit with unattended setup answers (keeping disk selection manual
  while skipping setup and OOBE screens) and opens a first logon
  prompt for Office and Apps installation once you reach the desktop.

⚙️ How It Works
-------------------------------------------------------------------
  Use Rufus to build the bootable Windows USB drive, then follow
  these exact setup steps:

  [STEP 1] 💿 Download or select the latest Windows 26H2 ISO file
           in Rufus and keep the standard Rufus bootable USB
           drive options unchanged. (See the screenshots folder
           in the 'Rufus Windows Injector.zip' file)

  [STEP 2] 🛠️ When the Windows User Experience prompt appears,
           select options 1, 2, 3, 4, 5 and 6. Enter a local
           account name when prompted, for example, your shop
           name "COMPUTERFIXX".

  [STEP 3] 📦 After Rufus has finished creating the bootable USB
           drive, extract 'Rufus Windows Injector.zip' directly
           to the root of the bootable USB drive.

  [STEP 4] ⚙️ Run 'Injector Installer.cmd' from the injection
           folder to patch the Windows setup files.

  [STEP 5] ✅ Once the patching has finished, injected Rufus bootable
           Windows USB drive is ready to use.

   * ACCOUNT: The local account name entered in Rufus will be used
     as the Windows username on every PC installed from that
     prepared USB drive. To change the account name, use User
     Accounts in Control Panel, or double-click the
     "Username Password" shortcut on the desktop to rename an
     account.

   * PASSWORD: The local account is initially created without a
     password. After reaching the desktop for the first time,
     press Ctrl + Alt + Delete and select Change a password.
     Leave the Old password field blank, type your new password
     in the fields below, and press Enter. Alternatively, you can
     double-click the "Username Password" shortcut on the desktop
     to set a password.

📦 Contents
-------------------------------------------------------------------
USB Drive Root Partition
📂 (injection)
├── 📄 Readme.txt
├── 📄 LICENSE.txt
├── ⚙️ Injector Installer.cmd
├── ⚙️ Injector Uninstaller.cmd
├── ⚙️ Software Installer.cmd
├── 📂 Apps* (Add your latest APP .EXE files here)
│   ├── ⚙️ Apps_Installer.cmd
│   ├── ⚙️ WinGet Installer.cmd
│   ├── 📦 ChromeStandaloneSetup64.exe (Not Included)
│   ├── 📦 AcroRdrDC2600222031_en_US.exe (Not Included)
│   ├── 📦 vlc-3.0.24-win64.exe (Not Included)
│   └── 📦 7z2606-x64.exe (Not Included)
├── 📂 Office* (Mount Office .IMG file and copy "Office" folder and "setup.exe" file here)
│   ├── 📂 Office (Not Included)
│   ├── ⚙️ Office_Installer.cmd
│   ├── 🔧 Configuration.xml
│   └── 📦 setup.exe (Not Included)
├── 📂 Drivers* (Add your latest Driver folders here)
│   └── 📂 VMD_Intel_v20.2.8.1028
├── 📂 Wizard
│   ├── 📜 Engine.ps1
│   ├── 🔧 Autounattend.xml
│   ├── 📄 THIRD-PARTY-LICENSES.txt
│   ├── 📦 wimlib-imagex.exe
│   ├── 🧩 libwim-15.dll
│   ├── 📦 7z.exe
│   └── 🧩 7z.dll
└── 📂 Screenshots
    ├── 🖼️ Step 1.png
    ├── 🖼️ Step 2.png
    ├── 🖼️ Step 3.png
    └── 🖼️ Step 4.png

  * See "ADDING THE 'NOT INCLUDED' FILES" below for exact file
    rules.

✨ Features
-------------------------------------------------------------------
  [STEP 1] 🚀 Rufus & Injector (Rufus Windows Injector.zip)
           Rufus creates the standard bootable Windows 11 USB
           drive from the selected ISO.
           Rufus Windows Injector.zip is extracted to the USB drive
           after Rufus has completed the build.
           Provides the automation, software installers,
           configuration, and support files.
           (Note: Run 'Injector Installer.cmd' to patch the Rufus
           unattend.xml file in the Panther folder and copy the
           'Autounattend.xml' file to the boot.wim file, or run
           'Injector Uninstaller.cmd' to restore the Rufus USB
           drive.)

  [STEP 2] 🛠️ Windows Installer (Autounattend.xml)
           Automates the initial Windows Setup language, licence,
           and image selection.
           Leaves the disk and partition selection available for
           manual selection.
           Continues the normal Windows installation onto the
           selected partition.

  [STEP 3] 💿 Windows Setup (unattend.xml)
           Applies the Rufus regional, privacy, encryption, and
           local account settings.
           Carries the required setup configuration through the
           Windows OOBE stages.
           Launches 'Software Installer.cmd' from the USB drive
           automatically at first logon.

  [STEP 4] 📦 Software Installer (Software Installer.cmd)
           Runs Apps_Installer.cmd and Office_Installer.cmd from
           the USB drive as selected.
           Uses Configuration.xml to silently deploy Office 2024
           alongside the Apps installers.
           Compiles an installation log file at C:\Install_Log.txt.
           (Note: This script can also be run manually on any
           existing PC to install Office or Apps, completely
           independent of the Windows installation process.)

  [STEP 5] 👤 User Landing (Account Setup)
           Drops the computer out of Windows setup into the
           prepared local user desktop.
           Opens the Software Installer automatically at first logon.
           Finishes desktop initialization so the machine is
           entirely ready for use.

▶️ Usage
-------------------------------------------------------------------
  Items marked "(Not Included)" in the folder list above are left
  out so you can copy in the required downloads listed under
  Requirements whenever new versions ship.

  1. Apps folder (copy into injection\Apps)
     Copy the four Windows installers from Requirements into
     injection\Apps alongside Apps_Installer.cmd.
     - Keep one installer file per app inside injection\Apps.
     - Exact version numbers in filenames do not matter. The script
       finds each installer automatically as long as the name keeps
       its normal app label (Chrome, AcroRdr / Acrobat / Reader,
       vlc, and 7z / 7-Zip).
     - Both offline standalone installers (.EXE / Chrome Enterprise
       .MSI) and basic online web installers are supported.
       Untagged Chrome standalone .EXE files are unpacked
       automatically using Wizard\7z.exe.
     - Note: Basic online web installers require an active internet
       connection and may open an interactive setup window if the
       vendor's web downloader does not support silent switches.
     - Keep WinGet Installer.cmd inside injection\Apps if you plan
       to use Option 4 to copy it to the Desktop for online
       installs.

  2. Office folder (copy into injection\Office)
     Extract or mount your Office .IMG or .ISO from Requirements
     and copy both items below directly into injection\Office
     alongside Office_Installer.cmd and Configuration.xml:
     - The "Office" folder
     - The "setup.exe" file
     - Either UK English (en-gb) or US English (en-us) offline
       files work automatically from any USB drive letter without
       manually editing Configuration.xml.
     - Note: Configuration.xml is pre-configured for 64-bit Office
       LTSC Professional Plus 2024 Volume. If deploying a different
       Office edition, update Configuration.xml to match that
       Product ID and Channel.

  3. Drivers folder (copy into injection\Drivers)
     Intel VMD/RST is already included in injection\Drivers.
     Extract any additional Wi-Fi or storage driver packages into
     their own subfolder inside injection\Drivers.
     - Keep each driver as unpacked .inf, .sys, and .cat files
       rather than a single installer .exe so Windows Setup can
       load them during partitioning when needed.

💻 Requirements
-------------------------------------------------------------------
  - 16 GB or larger USB flash drive
  - Latest Rufus release (https://rufus.ie/)
  - Latest Windows 11 26H2 ISO file
  - Office folder: 64-bit Microsoft Office LTSC Professional Plus
    2024 (.IMG or .ISO, en-gb or en-us) matching Configuration.xml.
    (Other Office editions can be deployed by updating the Product
    ID and Channel in Configuration.xml.)
  - Apps folder: Windows .EXE (or Chrome Enterprise .MSI)
    offline standalone installers for:
    * Google Chrome Enterprise: https://chromeenterprise.google/download/
    * Adobe Acrobat Reader (Enterprise / Offline MUI): https://get.adobe.com/reader/enterprise/
    * VLC Media Player (Windows): https://www.videolan.org/vlc/download-windows.html
    * 7-Zip: https://www.7-zip.org/download.html
    (Offline standalone installers are recommended for offline
    deployments; basic online web installers require an active internet
    connection.)
  - Drivers folder: optional extra Wi-Fi or storage driver
    packages (.inf, .sys, and .cat files; Intel VMD/RST is already
    included)

📌 Notes
-------------------------------------------------------------------
  1. THE "FAST STARTUP" TRAP: Modern Windows uses a feature called
     Fast Startup that puts the PC into a hybrid hibernation. If
     you click "Shut Down" in Windows, the PC boots too fast to
     catch the hotkeys.
     -> FIX: Always click "RESTART" instead of Shut Down when
        trying to access the boot menu, or hold the SHIFT key
        while clicking "Shut Down".

  2. EXTENDED KEYBOARDS / FN LOCKS: On many compact or modern
     laptops, the F-keys default to multimedia controls
     (brightness, volume).
     -> FIX: Hold down the "Fn" key while tapping your boot hotkey
        (e.g., hold Fn + tap F12).

🛠️ Troubleshooting
-------------------------------------------------------------------
  [BOOT MENU] ⌨️ Find the correct Boot Menu key for your machine
              below. Power on the PC, tap that key repeatedly, and
              choose your bootable USB drive to start.

  How to use this guide:
  Turn off the target PC completely. Plug in your bootable USB
  drive. Turn the PC on and immediately start tapping (mashing) the
  hotkey for your specific brand repeatedly until a menu pops up.

  [!] MAJOR PC BRANDS (LAPTOPS & PRE-BUILDS) 💻
  -----------------------------------------------------------------
  * ASUS              -> Boot: F8          | BIOS: Del or F2
  * ACER              -> Boot: F12         | BIOS: F2 or Del
                         (If F12 fails, open BIOS with F2 -> Main
                         tab -> set "F12 Boot Menu" to Enabled.)
  * DELL / ALIENWARE  -> Boot: F12         | BIOS: F2
  * HP / COMPAQ       -> Boot: F9          | BIOS: F10 or Esc
  * LENOVO            -> Boot: F12 or F11  | BIOS: F2 or F1
                         (Many modern Lenovo laptops have a tiny
                         side hole called the "Novo Button". Push
                         a paperclip in while OFF for Boot Menu.)
  * MICROSOFT SURFACE -> Boot: Volume Down | BIOS: Volume Up
                         (Hold Volume button, press and release
                         Power, keep holding Volume until menu.)
  * MSI (Laptops)     -> Boot: F11         | BIOS: Del
  * SAMSUNG           -> Boot: F11         | BIOS: F2
  * TOSHIBA           -> Boot: F12         | BIOS: F2

  [!] CUSTOM DESKTOP MOTHERBOARDS (DIY BUILDS) 🛠️
  -----------------------------------------------------------------
  * ASUS              -> Boot: F8          | BIOS: Del
  * GIGABYTE / AORUS  -> Boot: F12         | BIOS: Del
  * MSI               -> Boot: F11         | BIOS: Del
  * ASROCK            -> Boot: F11         | BIOS: Del
  * EVGA              -> Boot: F7          | BIOS: Del
  * BIOSTAR           -> Boot: F9          | BIOS: Del

⚠️ Disclaimer
-------------------------------------------------------------------
All materials provided here are offered "as is", without warranty
of any kind, express or implied, under the terms of the included
MIT License.

- Use at Your Own Risk: Using or applying any of these materials
  may alter files, settings, or behavior. Always back up your
  important data and review documentation before use.
- Limitation of Liability: The author (Zulali) shall not be held
  liable for any data loss, damages, disruptions, or unintended
  consequences resulting from the use, misuse, or inability to use
  these materials.
- No Affiliation: All projects provided here are independent
  creations and are not affiliated with, endorsed by, or sponsored
  by any third parties.
- Trademarks & Third-Party Components: All product names, logos,
  and brands are property of their respective owners. Any bundled
  or referenced third-party components remain subject to their own
  respective licenses. Users are solely responsible for complying
  with all applicable third-party terms.

🏷️ About
-------------------------------------------------------------------
===================================================================
                   _____ _____ __    _____ __    __
                  |__   |  |  |  |  |  _  |  |  |  |
                  |   __|  |  |  |__|     |  |__|  |
                  |_____|_____|_____|__|__|_____|__|

PROJECT: Rufus Windows Injector
VERSION: v0.79 by Zulali 12/12/2026
===================================================================

📝 Changelog
- v0.79 (12/12/2026): Initial baseline release.
