#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Installs and configures WSL2 with Ubuntu distribution.

.DESCRIPTION
    This script automates the installation of WSL2 on Windows. It handles:
    - Enabling required Windows features (WSL and Virtual Machine Platform)
    - Automatic reboot handling with continuation via RunOnce registry (only when a reboot is required;
      otherwise Phase 2 runs straight away). The RunOnce entry is written only once the restart countdown
      has finished (or, with -SkipReboot, before the script exits so Phase 2 runs after your manual reboot),
      so cancelling the countdown leaves nothing behind.
    - Installing the distribution (without launching it; start it from the Start Menu to create your user);
      skipped when the distribution is already registered
    - Setting WSL2 as default version
    - Verification of successful installation

.PARAMETER SkipReboot
    Skip automatic reboot even if required. Use for manual reboot control. Phase 2 is still queued with
    RunOnce, so it starts at the next administrator sign-in after the reboot.

.PARAMETER Phase2
    Run only the second phase (install the distribution). The script sets this itself for the
    post-reboot continuation (RunOnce, started with powershell.exe, i.e. Windows PowerShell 5.1).
    Pass it manually to continue after a reboot you did yourself, for example after -SkipReboot when the
    RunOnce continuation did not start. It removes any leftover RunOnce entry first.

.PARAMETER Distribution
    WSL distribution to install. Default is "Ubuntu".

.EXAMPLE
    .\01-Install-WSL2.ps1
    Standard installation with automatic reboot handling.

.EXAMPLE
    .\01-Install-WSL2.ps1 -Distribution Ubuntu-22.04
    Install specific Ubuntu version.

.EXAMPLE
    .\01-Install-WSL2.ps1 -SkipReboot
    Install features but skip automatic reboot.

.EXAMPLE
    .\01-Install-WSL2.ps1 -Phase2
    Continue with the distribution install after a manual reboot.
#>

[CmdletBinding()]
param(
    [switch]$SkipReboot,
    [switch]$Phase2,
    [string]$Distribution = "Ubuntu"
)

# RunOnce registry key that starts Phase 2 after a reboot
$script:RunOnceKey = "HKLM:\Software\Microsoft\Windows\CurrentVersion\RunOnce"
$script:RunOnceName = "WSLSetup"

# Color output helpers
function Write-StatusMessage {
    param([string]$Message, [string]$Level = "Info")

    $color = switch ($Level) {
        "Success" { "Green" }
        "Warning" { "Yellow" }
        "Error" { "Red" }
        "Info" { "Cyan" }
        default { "White" }
    }

    Write-Host $Message -ForegroundColor $color
}

function Test-WSLInstalled {
    <#
    .SYNOPSIS
        Checks if WSL feature is enabled.
    #>
    $wslFeature = Get-WindowsOptionalFeature -Online -FeatureName "Microsoft-Windows-Subsystem-Linux"
    return ($wslFeature.State -eq "Enabled")
}

function Test-VMPlatformInstalled {
    <#
    .SYNOPSIS
        Checks if Virtual Machine Platform feature is enabled.
    #>
    $vmFeature = Get-WindowsOptionalFeature -Online -FeatureName "VirtualMachinePlatform"
    return ($vmFeature.State -eq "Enabled")
}

function Install-WSLFeatures {
    <#
    .SYNOPSIS
        Enables WSL and Virtual Machine Platform features.
    .OUTPUTS
        Boolean indicating if reboot is required.
    #>
    Write-StatusMessage "Installing WSL features..." "Info"

    $needsReboot = $false

    # Enable WSL feature
    if (-not (Test-WSLInstalled)) {
        Write-StatusMessage "Enabling Windows Subsystem for Linux..." "Info"
        $result = Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux -All -NoRestart
        if ($result.RestartNeeded) {
            $needsReboot = $true
            Write-StatusMessage "WSL feature enabled (reboot required)" "Warning"
        }
    } else {
        Write-StatusMessage "WSL feature already enabled" "Success"
    }

    # Enable Virtual Machine Platform
    if (-not (Test-VMPlatformInstalled)) {
        Write-StatusMessage "Enabling Virtual Machine Platform..." "Info"
        $result = Enable-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform -All -NoRestart
        if ($result.RestartNeeded) {
            $needsReboot = $true
            Write-StatusMessage "Virtual Machine Platform enabled (reboot required)" "Warning"
        }
    } else {
        Write-StatusMessage "Virtual Machine Platform already enabled" "Success"
    }

    return $needsReboot
}

function Assert-WSLCommandSucceeded {
    <#
    .SYNOPSIS
        Exits the script with the native exit code when the last wsl.exe call failed.
    .DESCRIPTION
        Call it immediately after the wsl.exe call: it reads $LASTEXITCODE. A failed native command does
        not throw, so without this check the script would print a success message after a failure.
    #>
    param([string]$Command)

    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) {
        Write-StatusMessage "'$Command' failed with exit code $exitCode" "Error"
        # $LASTEXITCODE can be $null (no native command ran); exit 0 would then report success
        if (-not $exitCode) { $exitCode = 1 }
        exit $exitCode
    }
}

function Install-WSLDistribution {
    <#
    .SYNOPSIS
        Installs specified WSL distribution.
    #>
    param([string]$Distro)

    # Not fatal: on current WSL builds the default version is already 2, and a failure here does not stop
    # the install below, which creates a WSL2 distribution anyway
    Write-StatusMessage "Setting WSL default version to 2..." "Info"
    wsl --set-default-version 2
    if ($LASTEXITCODE -eq 0) {
        Write-StatusMessage "WSL2 set as default version" "Success"
    }
    else {
        Write-StatusMessage "'wsl --set-default-version 2' failed with exit code $LASTEXITCODE; continuing" "Warning"
    }

    # Skip the install when the distribution is already registered (a re-run, or the earlier attempt got
    # that far). wsl.exe prints UTF-16, so strip the NUL characters before comparing. The exit code of
    # 'wsl --list' is not checked: it is non-zero when no distribution is registered yet.
    $registered = @(wsl --list --quiet | ForEach-Object { ($_ -replace "`0", '').Trim() } | Where-Object { $_ })

    if ($registered -contains $Distro) {
        Write-StatusMessage "$Distro is already installed" "Success"
    }
    else {
        Write-StatusMessage "Installing $Distro distribution..." "Info"
        Write-StatusMessage "This may take several minutes..." "Info"

        wsl --install -d $Distro --no-launch
        Assert-WSLCommandSucceeded "wsl --install -d $Distro --no-launch"
        Write-StatusMessage "$Distro installed successfully" "Success"
    }

    # Informational only: the install itself already succeeded
    Write-StatusMessage "`nVerifying installation..." "Info"
    wsl --list --verbose
    if ($LASTEXITCODE -ne 0) {
        Write-StatusMessage "'wsl --list --verbose' failed with exit code $LASTEXITCODE; could not list the distributions" "Warning"
    }
}

function Set-PostRebootContinuation {
    <#
    .SYNOPSIS
        Sets up script to continue after reboot using RunOnce registry key.
    #>
    param([string]$ScriptPath, [string]$Distribution)

    $commandLine = "powershell.exe -ExecutionPolicy Bypass -WindowStyle Normal -File `"$ScriptPath`" -Phase2 -Distribution $Distribution"

    try {
        Set-ItemProperty -Path $script:RunOnceKey -Name $script:RunOnceName -Value $commandLine
        Write-StatusMessage "Post-reboot continuation configured" "Success"
    }
    catch {
        Write-StatusMessage "Failed to set RunOnce key: $_" "Error"
        Write-StatusMessage "You will need to run this script manually after reboot with -Phase2 flag" "Warning"
    }
}

function Clear-PostRebootContinuation {
    <#
    .SYNOPSIS
        Removes a leftover WSLSetup RunOnce value, if present.
    #>
    Remove-ItemProperty -Path $script:RunOnceKey -Name $script:RunOnceName -ErrorAction SilentlyContinue
}

function Show-CompletionMessage {
    <#
    .SYNOPSIS
        Displays completion instructions to user.
    #>
    param([string]$Distribution)

    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "  WSL2 Installation Complete!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green

    Write-Host "`nNext Steps:" -ForegroundColor Cyan
    Write-Host "1. Launch $Distribution from the Start Menu to complete user setup" -ForegroundColor White
    Write-Host "2. Create your Linux username and password when prompted" -ForegroundColor White
    Write-Host "3. Run powershell/02-Configure-WSL2.ps1 to optimize WSL settings" -ForegroundColor White
    Write-Host "4. Clone this repository in WSL and run ansible/bootstrap.sh to set up Ansible" -ForegroundColor White

    Write-Host "`nUseful Commands:" -ForegroundColor Cyan
    Write-Host "  Start WSL:           wsl" -ForegroundColor White
    Write-Host "  Start specific:      wsl -d $Distribution" -ForegroundColor White
    Write-Host "  List distributions:  wsl --list --verbose" -ForegroundColor White
    Write-Host "  Shutdown WSL:        wsl --shutdown" -ForegroundColor White
    Write-Host "  Check status:        wsl --status" -ForegroundColor White

    Write-Host ""
}

# ============================================================================
# Main Execution
# ============================================================================

try {
    if (-not $Phase2) {
        # ====================================================================
        # Phase 1: Pre-Reboot
        # ====================================================================
        Write-Host "`n========================================" -ForegroundColor Cyan
        Write-Host "  WSL2 Installation - Phase 1" -ForegroundColor Cyan
        Write-Host "========================================`n" -ForegroundColor Cyan

        Write-StatusMessage "Checking system requirements..." "Info"

        # Check if running as administrator
        $currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
        if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            Write-StatusMessage "This script must be run as Administrator" "Error"
            exit 1
        }

        # Install features
        $needsReboot = Install-WSLFeatures

        if ($needsReboot -and -not $SkipReboot) {
            Write-Host "`n========================================" -ForegroundColor Yellow
            Write-Host "  System Restart Required" -ForegroundColor Yellow
            Write-Host "========================================" -ForegroundColor Yellow

            Write-Host "`n" -NoNewline
            Write-Host "IMPORTANT: " -ForegroundColor Red -NoNewline
            Write-Host "Save all open documents and close applications" -ForegroundColor Yellow
            Write-Host ""
            Write-StatusMessage "Before rebooting, please ensure:" "Warning"
            Write-Host "  - All unsaved work is saved" -ForegroundColor White
            Write-Host "  - All applications are closed" -ForegroundColor White
            Write-Host "  - No critical processes are running" -ForegroundColor White
            Write-Host ""

            Write-StatusMessage "`nThe script will automatically continue after restart." "Info"

            Write-Host "`nRebooting in 30 seconds..." -ForegroundColor Yellow
            Write-Host "Press Ctrl+C to cancel..." -ForegroundColor Yellow

            for ($i = 30; $i -gt 0; $i--) {
                Write-Host "`r$i seconds remaining... " -NoNewline -ForegroundColor Yellow
                Start-Sleep -Seconds 1
            }
            Write-Host ""

            # Register the continuation only now: cancelling the countdown must not leave a RunOnce entry behind
            Write-StatusMessage "Setting up post-reboot continuation..." "Info"
            $scriptPath = $MyInvocation.MyCommand.Path
            Set-PostRebootContinuation -ScriptPath $scriptPath -Distribution $Distribution

            try {
                Restart-Computer -Force -ErrorAction Stop
            }
            catch {
                # The restart did not happen, so do not leave Phase 2 queued for some later reboot
                Clear-PostRebootContinuation
                throw
            }
        }
        elseif ($needsReboot -and $SkipReboot) {
            Write-StatusMessage "`nReboot required but skipped due to -SkipReboot flag" "Warning"

            # No countdown here: the user reboots by hand, and Phase 2 should still run after that reboot
            Write-StatusMessage "Setting up post-reboot continuation..." "Info"
            $scriptPath = $MyInvocation.MyCommand.Path
            Set-PostRebootContinuation -ScriptPath $scriptPath -Distribution $Distribution

            Write-StatusMessage "Reboot when you are ready; Phase 2 then starts by itself." "Warning"
            Write-StatusMessage "If it does not, run this script with the -Phase2 flag after the reboot" "Warning"
            exit 0
        }
        else {
            Write-StatusMessage "`nNo reboot required. Proceeding to Phase 2..." "Success"
            & $MyInvocation.MyCommand.Path -Phase2 -Distribution $Distribution
            if ($LASTEXITCODE -ne 0) {
                exit $LASTEXITCODE
            }
        }
    }
    else {
        # ====================================================================
        # Phase 2: Post-Reboot
        # ====================================================================
        Write-Host "`n========================================" -ForegroundColor Cyan
        Write-Host "  WSL2 Installation - Phase 2" -ForegroundColor Cyan
        Write-Host "========================================`n" -ForegroundColor Cyan

        Write-StatusMessage "Continuing after reboot..." "Info"

        # Drop a RunOnce value left over from a manual -Phase2 run or an earlier attempt, so Phase 2 does not run twice
        Clear-PostRebootContinuation

        # Wait a moment for services to stabilize
        Write-StatusMessage "Waiting for system to stabilize..." "Info"
        Start-Sleep -Seconds 5

        # Verify features are enabled
        if (-not (Test-WSLInstalled)) {
            Write-StatusMessage "WSL feature is not enabled. Installation may have failed." "Error"
            exit 1
        }

        if (-not (Test-VMPlatformInstalled)) {
            Write-StatusMessage "Virtual Machine Platform is not enabled. Installation may have failed." "Error"
            exit 1
        }

        Write-StatusMessage "All required features are enabled" "Success"

        # Install distribution
        Install-WSLDistribution -Distro $Distribution

        # Show completion message
        Show-CompletionMessage -Distribution $Distribution
    }
}
catch {
    Write-StatusMessage "`nInstallation failed: $_" "Error"
    Write-StatusMessage $_.ScriptStackTrace "Error"
    exit 1
}
