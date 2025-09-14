#!/bin/bash

USER=$(id -u -n)

CLI_URL="https://github.com/arduino/arduino-cli/releases/download/v1.3.1/arduino-cli_1.3.1-1_amd64.deb"
HOME=/home/$USER
FIRMATA_EXPRESS=$HOME/Arduino/libraries/FirmataExpress/examples

if ! test -f $HOME/arduino-cli.deb; then
	wget "$CLI_URL" -O $HOME/arduino-cli.deb
	sudo apt install -y $HOME/arduino-cli.deb
	
	# Initialize CLI
	arduino-cli config init

	# Install FirmataExpress and Ultrasonic libraries
	arduino-cli lib install "FirmataExpress"
	arduino-cli lib install "Ultrasonic"
	arduino-cli core install arduino:avr
	arduino-cli lib install "Servo"
	arduino-cli lib install "Stepper"
	
fi

# get list of boards | skip empty lines | get last entry | get first column
LAST_BOARD=$(arduino-cli board list 2>&1 | awk NF | tail -n 1 | awk '{print $1}')

cd "$FIRMATA_EXPRESS/"

arduino-cli compile --fqbn arduino:avr:nano:cpu=atmega328old FirmataExpress
sudo -E arduino-cli upload -p $LAST_BOARD --fqbn arduino:avr:nano:cpu=atmega328old FirmataExpress

