#!/usr/bin/env bash

source ./common.sh


echo "Installing laptop packages..."
install < packages/laptop.txt


echo "Enabling laptop services..."
sudo systemctl enable --now tlp.service


sudo cp -f configs/logind.conf /etc/systemd/logind.conf
