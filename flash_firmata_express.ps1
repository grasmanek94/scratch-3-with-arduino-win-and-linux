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

$arduino_cli_url = "https://github.com/arduino/arduino-cli/releases/download/v1.3.1/arduino-cli_1.3.1_Windows_64bit.zip"


$arduino_cli_zip = "$base_dir\arduino-cli.zip"
$arduino_cli_path = "$base_dir\arduino-cli"
$arduino_cli = "$base_dir\arduino-cli\arduino-cli.exe"

# create .scratch3 dir in user home and download arduino-cli etc..
if (-Not (Test-Path $arduino_cli)) {
    New-Item -ItemType Directory -Path "$base_dir\" -Force

    # Download the ZIP file
    Invoke-WebRequest -Uri $arduino_cli_url -OutFile $arduino_cli_zip

    # Extract the ZIP file
    Expand-Archive -Path $arduino_cli_zip -DestinationPath $arduino_cli_path -Force

    # Initialize CLI
    & $arduino_cli config init

    # Install FirmataExpress and Ultrasonic libraries
    & $arduino_cli lib install "FirmataExpress"
    & $arduino_cli lib install "Ultrasonic"
    & $arduino_cli core install arduino:avr
    & $arduino_cli lib install "Servo"
    & $arduino_cli lib install "Stepper"
}

$ports = & $arduino_cli board list
$first_port_line = $ports | Where-Object { $_ -match '^COM\d+' } | Select-Object -First 1
$first_port = ($first_port_line -split '\s+')[0]

Write-Output "First port: $first_port"

$documents_path = [Environment]::GetFolderPath("MyDocuments")

$arduino_local = "$env:LOCALAPPDATA\Arduino15\"
$arduino_firmata_express_example = "$documents_path\Arduino\libraries\FirmataExpress\examples"

Set-Location -Path "$arduino_firmata_express_example"

& $arduino_cli compile --fqbn arduino:avr:nano:cpu=atmega328old FirmataExpress
& $arduino_cli upload -p $first_port --fqbn arduino:avr:nano:cpu=atmega328old FirmataExpress
