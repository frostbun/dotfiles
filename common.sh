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
