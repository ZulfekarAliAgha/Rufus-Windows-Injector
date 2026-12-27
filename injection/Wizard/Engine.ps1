# ===================================================================
#                   _____ _____ __    _____ __    __
#                  |__   |  |  |  |  |  _  |  |  |  |
#                  |   __|  |  |  |__|     |  |__|  |
#                  |_____|_____|_____|__|__|_____|__|
#
# PROJECT: Rufus Windows Injector
# VERSION: v0.79 by Zulali 12/12/2026
# ===================================================================

param (
    [ValidateSet("Install", "Uninstall")]
    [string]$Action
)

$ErrorActionPreference = 'Stop'

# Define path locations relative to the layout design structure
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$WizardRoot = (Resolve-Path (Join-Path $Here '.')).Path
$InjectionRoot = (Resolve-Path (Join-Path $WizardRoot '..')).Path
$UsbRoot = (Resolve-Path (Join-Path $InjectionRoot '..')).Path

$MasterXml = Join-Path $WizardRoot 'Autounattend.xml'
$WimlibExe = Join-Path $WizardRoot 'wimlib-imagex.exe'
$WimlibDll = Join-Path $WizardRoot 'libwim-15.dll'
$BootWimActive = Join-Path $UsbRoot 'sources\boot.wim'
$BootWimBackup = "$BootWimActive.backup"
$PantherActive = Join-Path $UsbRoot 'sources\$OEM$\$$\Panther\unattend.xml'
$PantherBackup = "$PantherActive.backup"

if ($Action -eq "Install") {
    # Fail-safe check: If already installed, exit silently to keep current configuration pristine
    if ((Test-Path $BootWimBackup) -or (Test-Path $PantherBackup)) {
        Write-Output "ALREADY_INSTALLED"
        exit 0
    }

    # Step 1: Backup boot.wim and inject Autounattend.xml into boot.wim index 2
    if ((Test-Path $BootWimActive) -and (Test-Path $MasterXml) -and (Test-Path $WimlibExe) -and (Test-Path $WimlibDll)) {
        Copy-Item -Path $BootWimActive -Destination $BootWimBackup -Force
        & $WimlibExe update $BootWimActive 2 --command="add '$MasterXml' '\Autounattend.xml'" 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Move-Item -Path $BootWimBackup -Destination $BootWimActive -Force
            [Console]::Error.WriteLine("ERROR - wimlib injection failed. Exit code: $LASTEXITCODE")
            exit 1
        }
    }
    else {
        [Console]::Error.WriteLine("ERROR - Required Autounattend.xml, wimlib-imagex.exe, or libwim-15.dll installation files not found.")
        exit 1
    }

    # Step 2: Modifying unattend.xml layout blocks safely
    if (Test-Path $PantherActive) {
        # Create full system backup with .backup file extension
        Copy-Item -Path $PantherActive -Destination $PantherBackup -Force

        # Parse text content safely to ensure accurate matching independent of formatting variations
        [xml]$doc = Get-Content -Path $PantherActive

        # 1. Target and modify the OOBE section block
        $oobeNodes = $doc.GetElementsByTagName("OOBE")
        if ($oobeNodes.Count -gt 0) {
            $oobe = $oobeNodes[0]

            # Create structural entries matching precisely what you requested
            $comment = $doc.CreateComment("`n          Taken from the Rufus Silent Install configuration.`n          These settings suppress the online-account and wireless-network`n          OOBE screens. They are also present in the root Autounattend.xml`n          as a fallback/redundant implementation.`n        ")
            $nodeOnline = $doc.CreateElement("HideOnlineAccountScreens", $oobe.NamespaceURI)
            $nodeOnline.InnerText = "true"
            $nodeWireless = $doc.CreateElement("HideWirelessSetupInOOBE", $oobe.NamespaceURI)
            $nodeWireless.InnerText = "true"

            [void]$oobe.AppendChild($comment)
            [void]$oobe.AppendChild($nodeOnline)
            [void]$oobe.AppendChild($nodeWireless)
        }

        # 2. Target and modify the FirstLogonCommands structural entries
        $firstLogonNodes = $doc.GetElementsByTagName("FirstLogonCommands")
        if ($firstLogonNodes.Count -gt 0) {
            $flc = $firstLogonNodes[0]

            # Match and safely comment out the Order 1 element block to disable it cleanly
            $order1Node = $flc.ChildNodes | Where-Object { $_.Name -eq "SynchronousCommand" -and ($_.ChildNodes | Where-Object { $_.Name -eq "Order" -and $_.InnerText -eq "1" }) }
            if ($order1Node) {
                $disabledComment = $doc.CreateComment(" Disabled: This command is skipped by Windows Setup`n        <SynchronousCommand wcm:action=`"add`">`n          <Order>1</Order>`n          <CommandLine>net user `"WIN11`" /logonpasswordchg:yes</CommandLine>`n        </SynchronousCommand>`n        ")
                [void]$flc.ReplaceChild($disabledComment, $order1Node)
            }

            # Inject descriptive comment explaining the custom software engine expansion additions
            $flcComment = $doc.CreateComment("`n          Added to the existing Rufus FirstLogonCommands to launch the`n          Software Installer directly from the USB at the first Windows logon.`n          The command searches available drive letters for `"Software Installer.cmd`"`n          so it does not depend on the USB being assigned a specific drive letter.`n          No installer files are copied to the Windows installation.`n          Also includes commands to create a VBS file in TEMP folder for User Accounts`n          and its `"Username Password.lnk`" shortcut on the desktop.`n        ")
            [void]$flc.AppendChild($flcComment)

            # Extract the native wcm namespace URI dynamically from the parent document schema header
            $wcmURI = $doc.DocumentElement.GetAttribute("xmlns:wcm")

            # Create Order 3 item
            $cmd3 = $doc.CreateElement("SynchronousCommand", $flc.NamespaceURI)
            $attr3 = $doc.CreateAttribute("wcm", "action", $wcmURI)
            $attr3.Value = "add"
            [void]$cmd3.Attributes.Append($attr3)
            $cmd3.AppendChild($doc.CreateElement("Order", $flc.NamespaceURI)).InnerText = "3"
            $cmd3.AppendChild($doc.CreateElement("CommandLine", $flc.NamespaceURI)).InnerText = 'cmd.exe /c for %D in (D E F G H I J K L M N O P Q R S T U V W X Y Z) do @if exist "%D:\injection\Software Installer.cmd" start "" "%D:\injection\Software Installer.cmd"'
            $cmd3.AppendChild($doc.CreateElement("Description", $flc.NamespaceURI)).InnerText = "Launches the USB Software Installer"
            $cmd3.AppendChild($doc.CreateElement("RequiresUserInput", $flc.NamespaceURI)).InnerText = "true"
            [void]$flc.AppendChild($cmd3)

            # Create Order 4 item
            $cmd4 = $doc.CreateElement("SynchronousCommand", $flc.NamespaceURI)
            $attr4 = $doc.CreateAttribute("wcm", "action", $wcmURI)
            $attr4.Value = "add"
            [void]$cmd4.Attributes.Append($attr4)
            $cmd4.AppendChild($doc.CreateElement("Order", $flc.NamespaceURI)).InnerText = "4"
            $cmd4.AppendChild($doc.CreateElement("CommandLine", $flc.NamespaceURI)).InnerText = 'powershell -Command "$p = [System.IO.Path]::Combine($env:TEMP, ''UsernamePassword.vbs''); @(''Set shell = CreateObject(\"WScript.Shell\")'', ''shell.Run \"control.exe /name Microsoft.UserAccounts\", 1, False'', ''WScript.Sleep 600'', ''shell.SendKeys \"{TAB}{TAB}{TAB}{ENTER}\"'', ''WScript.Sleep 400'', ''shell.SendKeys \"{ENTER}\"'') | Out-File -FilePath $p -Encoding ascii"'
            $cmd4.AppendChild($doc.CreateElement("Description", $flc.NamespaceURI)).InnerText = "Creates the hidden macro file in Temp"
            [void]$flc.AppendChild($cmd4)

            # Create Order 5 item
            $cmd5 = $doc.CreateElement("SynchronousCommand", $flc.NamespaceURI)
            $attr5 = $doc.CreateAttribute("wcm", "action", $wcmURI)
            $attr5.Value = "add"
            [void]$cmd5.Attributes.Append($attr5)
            $cmd5.AppendChild($doc.CreateElement("Order", $flc.NamespaceURI)).InnerText = "5"
            $cmd5.AppendChild($doc.CreateElement("CommandLine", $flc.NamespaceURI)).InnerText = 'powershell -Command "$wsh = New-Object -ComObject WScript.Shell; $d = [System.IO.Path]::Combine([Environment]::GetFolderPath(''Desktop''), ''Username Password.lnk''); $s = $wsh.CreateShortcut($d); $s.TargetPath = ''wscript.exe''; $s.Arguments = [System.IO.Path]::Combine($env:TEMP, ''UsernamePassword.vbs''); $s.IconLocation = ''C:\Windows\System32\imageres.dll, 300''; $s.Save()"'
            $cmd5.AppendChild($doc.CreateElement("Description", $flc.NamespaceURI)).InnerText = "Creates desktop shortcut with two users and tick mark icon"
            [void]$flc.AppendChild($cmd5)
        }

        # ===================================================================
        #  XML TEXT CLEANUP ROUTINES
        # ===================================================================
        #  The programmatic [xml] DOM engine restricts raw layout formatting by 
        #  defaulting to UTF-16 strings, dropping trailing whitespace blocks, 
        #  and enforcing generic schema tag rules during document generation.
        # 
        #  The string routines below intercept the compiled memory payload to 
        #  explicitly correct the serialization bugs to match the manual file:
        #   - Line 1: Hard-codes the correct UTF-8 encoding header string.
        #   - Lines 85, 91, & 96: Restores missing 'wcm:' schema attributes.
        #   - Line 95: Applies exactly 5 byte-accurate trailing spaces.
        #   - Line 96: Restores standard 8-space indentation baseline layout.
        #   - Line 100: Enforces exact 7-space indentation alignment constraint.
        #   - Line 118: Appends an empty document termination line row.
        # ===================================================================
        # Convert compiled XML document data to a raw string block cleanly
        $sw = New-Object System.IO.StringWriter
        $doc.Save($sw)
        $xmlText = $sw.ToString()

        # Fix Encoding Header: Explicitly replace the internal string definition to match UTF-8
        $xmlText = $xmlText.Replace('encoding="utf-16"', 'encoding="utf-8"')

        # Fix Line 85 (Order 3): Target unique command line to add wcm:action attribute
        $oldLine85 = "        <SynchronousCommand action=`"add`">`r`n          <Order>3</Order>"
        $newLine85 = "        <SynchronousCommand wcm:action=`"add`">`r`n          <Order>3</Order>"
        $xmlText = $xmlText.Replace($oldLine85, $newLine85)

        # Fix Line 91 (Order 4): Target unique command line to add wcm:action attribute
        $oldLine91 = "        <SynchronousCommand action=`"add`">`r`n          <Order>4</Order>"
        $newLine91 = "        <SynchronousCommand wcm:action=`"add`">`r`n          <Order>4</Order>"
        $xmlText = $xmlText.Replace($oldLine91, $newLine91)

        # Fix Line 95: Add exactly 5 trailing spaces to Order 4 closing tag
        $oldLine95 = "          <Description>Creates the hidden macro file in Temp</Description>`r`n        </SynchronousCommand>"
        $newLine95 = "          <Description>Creates the hidden macro file in Temp</Description>`r`n        </SynchronousCommand>     "
        $xmlText = $xmlText.Replace($oldLine95, $newLine95)

        # Fix Line 96 (Order 5 starting tag): Inject wcm:action and apply exactly 8 leading spaces
        $oldLine96 = "        <SynchronousCommand action=`"add`">`r`n          <Order>5</Order>"
        $newLine96 = "        <SynchronousCommand wcm:action=`"add`">`r`n          <Order>5</Order>"
        $xmlText = $xmlText.Replace($oldLine96, $newLine96)

        # Fix Line 100 (Order 5 closing tag): Shift left to utilize exactly 7 leading spaces
        $oldLine100 = "          <Description>Creates desktop shortcut with two users and tick mark icon</Description>`r`n        </SynchronousCommand>"
        $newLine100 = "          <Description>Creates desktop shortcut with two users and tick mark icon</Description>`r`n       </SynchronousCommand>"
        $xmlText = $xmlText.Replace($oldLine100, $newLine100)

        # Fix Line 118: Force a literal empty line to the bottom of the document text stream
        $xmlText = $xmlText.TrimEnd() + "`r`n"

        # Fixes the XML compiler bug by converting isolated comment LFs into standard Windows CR LFs
        $xmlText = $xmlText.Replace("`n", "`r`n").Replace("`r`r`n", "`r`n")

        # Save out raw file content directly using custom UTF8 rule schema (suppressing raw BOM tags)
        $encoding = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($PantherActive, $xmlText, $encoding)
    }
    else {
        # Rollback: Restore original boot.wim because unattend.xml is missing
        if (Test-Path $BootWimBackup) {
            Move-Item -Path $BootWimBackup -Destination $BootWimActive -Force
        }
        [Console]::Error.WriteLine("ERROR - Required unattend.xml not found.")
        exit 1
    }
    Write-Output "INSTALLATION_COMPLETED"
}

elseif ($Action -eq "Uninstall") {
    # Fail-safe check: If neither backup exists, return a tracking flag to the batch script
    if ((-not (Test-Path $BootWimBackup)) -and (-not (Test-Path $PantherBackup))) {
        Write-Output "NOT_INSTALLED"
        exit 0
    }

    # Step 1: Restore original boot.wim instantly from backup
    if (Test-Path $BootWimBackup) {
        if (Test-Path $BootWimActive) {
            Remove-Item -Path $BootWimActive -Force
        }
        Move-Item -Path $BootWimBackup -Destination $BootWimActive
    }

    # Step 2: Restore original unattend.xml instantly from backup
    if (Test-Path $PantherBackup) {
        if (Test-Path $PantherActive) {
            Remove-Item -Path $PantherActive -Force
        }
        Move-Item -Path $PantherBackup -Destination $PantherActive
    }
        Write-Output "UNINSTALLATION_COMPLETED"
}
