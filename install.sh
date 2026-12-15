#!/usr/bin/env bash

source ./common.sh


./install.arch.sh


echo "Installing required packages..."
install < packages/main.txt


echo "Enabling required services..."
sudo systemctl enable greetd.service


if [[ $(hostnamectl chassis) =~ "laptop" ]]; then
    echo "Laptop detected"
    ./install.laptop.sh
fi


if prompt "Copy default background"; then
    cp configs/background ~/.config/background
fi


echo "Creating symlinks for dotfiles..."
link kitty ~/.config/kitty
link alacritty ~/.config/alacritty
link fcitx5 ~/.config/fcitx5
link hypr ~/.config/hypr
link noctalia ~/.config/noctalia

[ ! -d $dotfiles/configs/hypr/hyprland/custom ] && mkdir -p $dotfiles/configs/hypr/hyprland/custom
[ ! -f $dotfiles/configs/hypr/hyprland/custom/custom.lua ] && touch $dotfiles/configs/hypr/hyprland/custom/custom.lua

dconf write /com/github/stunkymonkey/nautilus-open-any-terminal/terminal "'custom'"
dconf write /com/github/stunkymonkey/nautilus-open-any-terminal/custom-local-command "'xdg-terminal-exec'"
dconf write /com/github/stunkymonkey/nautilus-open-any-terminal/custom-remote-command "'xdg-terminal-exec %s'"

sudo cp -f configs/greetd.toml /etc/greetd/config.toml


if prompt "Install toy packages"; then
    echo "Installing toy packages..."
    install < packages/toys.txt
fi


if prompt "Install dev packages"; then
    ./install.dev.sh
fi


if prompt "Install games"; then
    ./install.games.sh
fi


if prompt "Install Waydroid"; then
    ./install.waydroid.sh
fi


if prompt "Update firmware"; then
    fwupdmgr refresh
    fwupdmgr update
fi


echo "Cleaning up..."
yay -Ycc --noconfirm
yay -Scc --noconfirm


if prompt "Reboot now"; then
    reboot
fi
