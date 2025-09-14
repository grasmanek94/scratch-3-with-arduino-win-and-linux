# elevate this script if needed
if($false) {
    if (!
        #current role
        (New-Object Security.Principal.WindowsPrincipal(
            [Security.Principal.WindowsIdentity]::GetCurrent()
        #is admin?
        )).IsInRole(
            [Security.Principal.WindowsBuiltInRole]::Administrator
        )
    ) {
        #elevate script and exit current non-elevated runtime
        Start-Process `
            -FilePath 'powershell' `
            -ArgumentList (
                #flatten to single array
                '-File', $MyInvocation.MyCommand.Source, $args `
                | %{ $_ }
            ) `
            -Verb RunAs
        exit
    }
}

Add-Type @"
    using System;
    using System.Runtime.InteropServices;
    using System.Text;

    public class Win32 {
        [DllImport("user32.dll")]
        public static extern bool EnumWindows(EnumWindowsProc lpEnumFunc, IntPtr lParam);

        public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);
        
        [DllImport("user32.dll")]
        public static extern int GetWindowText(IntPtr hWnd, StringBuilder lpString, int nMaxCount);

        [DllImport("user32.dll")]
        public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out int lpdwProcessId);

        [DllImport("user32.dll")]
        public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

        [DllImport("user32.dll")]
        public static extern bool IsWindowVisible(IntPtr hWnd);
    }
"@

function Maximize-WindowByPID {
    param (
        [int]$ProcessID
    )

    $SW_MAXIMIZE = 3
    $targetPID = $ProcessID

    $foundWindows = @()

    $callback = [Win32+EnumWindowsProc]{
        param($hWnd, $lParam)

        $procId = 0
        $null = [Win32]::GetWindowThreadProcessId($hWnd, [ref]$procId)
        if ($procId -eq $targetPID -and [Win32]::IsWindowVisible($hWnd)) {
            $foundWindows += $hWnd
        }
        return $true
    }

    [Win32]::EnumWindows($callback, [IntPtr]::Zero)

    if ($foundWindows.Count -gt 0) {
        foreach ($hWnd in $foundWindows) {
            [Win32]::ShowWindow($hWnd, $SW_MAXIMIZE)
        }
        Write-Host "Maximized $($foundWindows.Count) window(s) for PID $targetPID."
    } else {
        Write-Host "No visible windows found for PID $targetPID."
    }
}

function Maximize-WindowByTitle {
    param (
        [string]$TitleSubstring
    )

    $SW_MAXIMIZE = 3
    $found = $false

    $callback = [Win32+EnumWindowsProc]{
        param($hWnd, $lParam)

        if ([Win32]::IsWindowVisible($hWnd)) {
            $title = New-Object System.Text.StringBuilder 256
            [Win32]::GetWindowText($hWnd, $title, $title.Capacity) | Out-Null
            if ($title.ToString() -like "*$TitleSubstring*") {
                [Win32]::ShowWindow($hWnd, $SW_MAXIMIZE)
                Write-Host "Maximized window: $($title.ToString())"
                $found = $true
            }
        }
        return $true
    }

    [Win32]::EnumWindows($callback, [IntPtr]::Zero)

    if (-not $found) {
        Write-Host "No window found with title containing '$TitleSubstring'"
    }
}

# cd to current script path
Set-Location -Path $PSScriptRoot

$base_dir = "$env:USERPROFILE\.scratch3"

$SCRATCH3_GPIO_URL="https://github.com/MrYsLab/s3onegpio/archive/refs/heads/gh-pages.zip"
$SCRATCH3_GPIO_ZIP = "$base_dir\gh-pages.zip"
$SCRATCH3_GPIO_PATH = "$base_dir\s3onegpio-gh-pages\index.html"

# create .scratch3 dir in user home and download scratch3
if (-Not (Test-Path $SCRATCH3_GPIO_PATH)) {
    New-Item -ItemType Directory -Path "$base_dir\" -Force

    # Download the ZIP file
    Invoke-WebRequest -Uri $SCRATCH3_GPIO_URL -OutFile $SCRATCH3_GPIO_ZIP

    # Extract the ZIP file
    Expand-Archive -Path $SCRATCH3_GPIO_ZIP -DestinationPath $base_dir -Force
}

# this assumes that .html files are associated with a modern browser on the windows PC
# launch scratch3
$proc = Start-Process "$SCRATCH3_GPIO_PATH" -PassThru

Start-Sleep 5

Maximize-WindowByPID -ProcessID $proc.Id
Maximize-WindowByTitle -TitleSubstring "Scratch 3.0 GUI"
