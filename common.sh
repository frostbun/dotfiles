export dotfiles=$(pwd)


install() {
    if [[ ! -t 0 ]]; then
        pkgs=$(cat)
    else
        pkgs=$@
    fi
    yay -Syu --needed --noconfirm $(echo $pkgs)
    yay -D --asexplicit --noconfirm $(comm -12 <(yay -Qdq | sort) <(echo $pkgs | sort))
}


pkg_installed() {
    pacman -Q "$1" &>/dev/null
}


link() {
    rm -rf $2
    ln -s $dotfiles/configs/$1 $2
}


copy() {
    sudo rm -rf $2
    sudo cp $dotfiles/configs/$1 $2
}
