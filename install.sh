#!/usr/bin/env bash

source ./common.sh


echo "Configuring system..."
copy pacman.conf /etc/pacman.conf
copy makepkg.conf /etc/makepkg.conf
copy logind.conf /etc/systemd/logind.conf
copy zram-generator.conf /etc/systemd/zram-generator.conf
copy loader.conf /boot/loader/loader.conf

for arg in "quiet" "loglevel=3"; do
    grep -qw "$arg" /etc/kernel/cmdline || sudo sed -i "s/\$/ $arg/" /etc/kernel/cmdline
done


echo "Adding CachyOS Repositories..."
curl https://mirror.cachyos.org/cachyos-repo.tar.xz -o cachyos-repo.tar.xz
tar xvf cachyos-repo.tar.xz
cd cachyos-repo
sudo ./cachyos-repo.sh
cd ..
rm -rf cachyos-repo cachyos-repo.tar.xz

sudo pacman -S --needed --noconfirm linux-cachyos
sudo pacman -R --noconfirm linux
copy linux-cachyos.preset /etc/mkinitcpio.d/linux-cachyos.preset
sudo mkinitcpio -P


if ! pkg_installed yay; then
    echo "Installing yay..."
    sudo pacman -S --needed --noconfirm git base-devel go
    git clone --depth 1 https://aur.archlinux.org/yay.git
    cd yay
    makepkg -si
    cd ..
    rm -rf yay
    link yay ~/.config/yay
fi


echo "Installing required packages..."
install < packages/required.txt

bun install -g @oh-my-pi/pi-coding-agent


if ! pkg_installed zsh; then
    echo "Installing Oh My Zsh..."
    install zsh
    bash -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
    git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions"
    git clone --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting"

    touch configs/.zshrc.local
    link .zshrc ~/.zshrc
    link .zshrc.local ~/.zshrc.local
    link .p10k.zsh ~/.p10k.zsh
fi


if ! pkg_installed neovim; then
    echo "Installing LazyVim..."
    install neovim
    git clone https://github.com/LazyVim/starter ~/.config/nvim
fi


echo "Enabling required services..."
sudo systemctl enable systemd-resolved.service
sudo systemctl enable sshd.service
sudo systemctl enable greetd.service
sudo systemctl enable tailscaled.service
sudo systemctl enable rustdesk.service
sudo systemctl enable fcitx5-lotus-server@$(whoami).service
systemctl --user enable podman-restart.service


echo "Copying required settings..."
link .gitconfig ~/.gitconfig
link fastfetch ~/.config/fastfetch
link kitty ~/.config/kitty
link alacritty ~/.config/alacritty
link fcitx5 ~/.config/fcitx5
link hypr ~/.config/hypr
link noctalia ~/.config/noctalia

dconf write /com/github/stunkymonkey/nautilus-open-any-terminal/terminal "'custom'"
dconf write /com/github/stunkymonkey/nautilus-open-any-terminal/custom-local-command "'xdg-terminal-exec'"
dconf write /com/github/stunkymonkey/nautilus-open-any-terminal/custom-remote-command "'xdg-terminal-exec %s'"

[ ! -d $dotfiles/configs/hypr/hyprland/custom ] && mkdir -p $dotfiles/configs/hypr/hyprland/custom
[ ! -f $dotfiles/configs/hypr/hyprland/custom/custom.lua ] && touch $dotfiles/configs/hypr/hyprland/custom/custom.lua

copy greetd.toml /etc/greetd/config.toml

sudo ln -sf /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf

sudo touch /etc/containers/nodocker
echo -e "[engine]\ncompose_warning_logs = false" | sudo tee /etc/containers/containers.conf


if [[ $(hostnamectl chassis) =~ "laptop" ]]; then
    echo "Laptop detected"
    echo "Installing laptop packages..."
    install < packages/laptop.txt


    echo "Enabling laptop services..."
    sudo systemctl enable tlp.service
fi


echo "Cleaning up..."
yay -Ycc --noconfirm
yay -Scc --noconfirm
