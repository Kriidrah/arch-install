# Update the system

```Zsh
pacman -Syu
```

# Configure zsh

## Running configuration tool

```Zsh
zsh
```

## Making Zsh your default shell

```Zsh
chsh -s /bin/zsh
```

# Install paru

```Zsh
pacman -S base-devel 
git clone https://aur.archlinux.org/paru.git
cd paru
makepkg -si
cd ..
rm -rf paru
paru -S paru
```

# Install package sets

```Zsh
pacman -S --needed - < pkglist.txt
```

# Enable various services, sockets and daemons

```Zsh
systemctl enable --now bluetooth.service cronie.service cups.socket avahi-daemon.socket power-profiles-daemon seatd.service greetd.service ufw.service reflector.timer dnscrypt-proxy.service
```

# Uncomplicated Firewall

## By default, block packets

```Zsh
ufw default deny
```

## Allow anything from this subnet

```Zsh
ufw allow from 192.168.0.0/24
```

## List available applications

```Zsh
ufw app list | less
```

## Allow an application

```Zsh
ufw allow <Application>
```

## If users are running any of the applications on a non-standard port, create a custom configuration

```Zsh
nvim /etc/ufw/applications.d/custom
```

## Forward policy

```Zsh
# To run a VPN, forward for a specific interface like wg0 and tun0, user can add the following line in the *filter block 
cat << EOF >> /etc/ufw/before.rules
# End required lines 

-A ufw-before-forward -i wg0 -j ACCEPT
-A ufw-before-forward -o wg0 -j ACCEPT

-A ufw-before-forward -i tun0 -j ACCEPT
-A ufw-before-forward -o tun0 -j ACCEPT
EOF
```

## Enable ufw

```Zsh
ufw enable
```

# Enable virtualbox guest modules

> [!NOTE]
> If you are running Arch on a Virtualbox VM. 
> This will enable features such as clipboard sharing, shared folders and screen resolution tweaks.

```Zsh
pacman -S virtualbox-guest-utils
systemctl enable --now vboxservice.service
VBoxClient-all
```

# mpv configuration

```Zsh
mkdir ~/.config/mpv
git clone https://github.com/flowerey/flower-mpv-config.git
cp flower-mpv-config/portable_config/. ~/.config/mpv
rm -rf flower-mpv-config
```

# Neovim configuration

```Zsh
mkdir ~/.config/nvim
git clone https://github.com/Kriidrah/nvim-config.git ~/.config/nvim
```

# Hyprland configuration

```Zsh
cp /etc/greetd/config.toml /etc/greetd/config.toml.old
cp /usr/share/hyprlogin/greetd-config.toml /etc/greetd/config.toml
```