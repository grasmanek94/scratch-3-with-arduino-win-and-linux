# !!!!!!!!!!!!!!!!
# this script assumes that python3 and pip are available in Windows already
# !!!!!!!!!!!!!!!!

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

# cd to current script path
Set-Location -Path $PSScriptRoot

$base_dir = "$env:USERPROFILE\.scratch3"
$python_venv_dir = "$base_dir\.venv"

# Define paths to Python and pip inside the venv
$python_exe = Join-Path $python_venv_dir "Scripts\python.exe"
$pip_exe = Join-Path $python_venv_dir "Scripts\pip.exe"
$s3a = Join-Path $python_venv_dir "Scripts\s3a.exe"
$activate = Join-Path $python_venv_dir "Scripts\Activate.ps1"

# setup python venv for scratch3 arduino interface (s3a) and install s3a
if (-Not (Test-Path $s3a)) {
    python3 -m venv "$python_venv_dir"

    & $python_exe -m pip install --upgrade pip
    & $pip_exe install s3-extend
}

. "$activate"

# sometimes python doesn't exit and keeps some ports hogged,
# resulting in the interface not being able to start due to TCP ports already being used
Get-Process python* | Stop-Process -Force

& $s3a
