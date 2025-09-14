#!/bin/bash

# This script has been tested on Ubuntu 24.0.3 LTS

USER=$(id -u -n)

# script must be run from a normal account
if [[ $EUID -eq 0 ]]; then
  echo "This script must NOT be run as root" 1>&2
  exit 1
fi

dir="/home/$USER"
#config_path="$dir/.config/Scratch Desktop"
#telemetry_file="$config_path/telemetry.json"

#SCRATCH3_URL="https://github.com/redshaderobotics/scratch3.0-linux/releases/download/3.3.0/scratch-desktop_3.3.0_amd64.deb"
SCRATCH3_GPIO_URL="https://github.com/MrYsLab/s3onegpio/archive/refs/heads/gh-pages.zip"

sudo killall s3a > /dev/null 2>&1

# install scratch 3 if not installed yet
if ! test -f "$dir/scratch3.deb"; then
	# download scratch-desktop for linux
	#wget "$SCRATCH3_URL" -O "$dir/scratch3.deb"

	# install scratch-desktop app
	#sudo apt install -y "$dir/scratch3.deb"
	echo ""
fi

sudo apt update > /dev/null 2>&1
sudo apt install -y python3 python3-venv python3-pip
	
# disable telemetry for scratch for all existing users on the system
#if ! test -f "$telemetry_file"; then
#	mkdir -p "$config_path"
#	echo '{"optIn": false}' > "$telemetry_file"
#	echo "Updated: $telemetry_file"
#fi

# setup python env if not setup yet and install s3-extend to control arduino gpio from scratch 3
if ! test -f "$dir/.venv/bin/s3a"; then
	python3 -m venv "$dir/.venv"
	"$dir/.venv/bin/python" -m pip install --upgrade pip
	"$dir/.venv/bin/python" -m pip install s3-extend
fi	

# install scratch 3 with arduino gpio extensions
if ! test -f "$dir/gh-pages.zip"; then
	wget "$SCRATCH3_GPIO_URL" -O "$dir/gh-pages.zip"
	unzip "$dir/gh-pages.zip" -d "$dir/gh-pages"
fi

# launch another shell which will host the scratch3 <=> arduino communication interface
# make sure the arduino is:
# - connected
# - powered
# - flashed with FirmataExpress
# -- see arduino_firmata.sh
#
# the interface unfortunately must be as root, but fine, we'll work around that
sudo bash -c "source $dir/.venv/bin/activate; watch -n0.1 $dir/.venv/bin/s3a" >/tmp/s3a.log 2>&1 &

# now we will launch the scratch3 with s3 extensions enabled
firefox "$dir/gh-pages/s3onegpio-gh-pages/index.html" > /dev/null 2>&1

sudo killall s3a > /dev/null 2>&1

