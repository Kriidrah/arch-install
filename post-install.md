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

# DNS over HTTPS

## Edit configuration

```Zsh
sudo nvim /etc/dnscrypt-proxy/dnscrypt-proxy.toml

server_names = ['cloudflare-security', 'cloudflare-security-ipv6']
dnscrypt_servers = false
require_dnssec = true
http3 = true
```

## Unmanaged /etc/resolv.conf

```Zsh
sudo nvim /etc/NetworkManager/conf.d/dns.conf

[main]
dns=none
```

## Modify resolv.conf and coordinate with other local domain name resolvers

```Zsh
sudo nvim /etc/resolv.conf

nameserver ::1
nameserver 127.0.0.1
options edns0
```

## Enable dnscrypt-proxy service

```Zsh
sudo systemctl enable --now dnscrypt-proxy.service
```

## Reflector

```Zsh
nvim sudo /etc/xdg/reflector/reflector.conf

--country <Country1,Country2,...>
--latest 20

sudo systemctl start reflector
```

# Install paru

```Zsh
sudo pacman -S base-devel 
git clone https://aur.archlinux.org/paru.git
cd paru
makepkg -si
cd ..
rm -rf paru
paru -S paru
```

# Install package sets

```Zsh
sudo pacman -S --needed - < pkglist.txt
```

# Enable various services, sockets and daemons

```Zsh
sudo systemctl enable --now bluetooth.service cronie.service cups.socket avahi-daemon.socket power-profiles-daemon seatd.service greetd.service ufw.service reflector.timer
```

# Uncomplicated Firewall

## By default, block packets

```Zsh
sudo ufw default deny
```

## Allow anything from this subnet

```Zsh
sudo ufw allow from 192.168.0.0/24
```

## List available applications

```Zsh
sudo ufw app list | less
```

## Allow an application

```Zsh
sudo ufw allow <Application>
```

## If users are running any of the applications on a non-standard port, create a custom configuration

```Zsh
sudo nvim /etc/ufw/applications.d/custom
```

## Forward policy

```Zsh
# To run a VPN, forward for a specific interface like wg0 and tun0, user can add the following line in the *filter block 
sudo nvim /etc/ufw/before.rules
# End required lines 

-A ufw-before-forward -i wg0 -j ACCEPT
-A ufw-before-forward -o wg0 -j ACCEPT

-A ufw-before-forward -i tun0 -j ACCEPT
-A ufw-before-forward -o tun0 -j ACCEPT
EOF
```

## Enable ufw

```Zsh
sudo ufw enable
```

# Enable virtualbox guest modules

> [!NOTE]
> If you are running Arch on a Virtualbox VM. 
> This will enable features such as clipboard sharing, shared folders and screen resolution tweaks.

```Zsh
sudo pacman -S virtualbox-guest-utils
sudo systemctl enable --now vboxservice.service
VBoxClient-all
```

# mpv

```Zsh
mkdir -R ~/.config/mpv
git clone https://github.com/flowerey/flower-mpv-config.git
cp flower-mpv-config/portable_config/. ~/.config/mpv
rm -rf flower-mpv-config
```

# Neovim

```Zsh
mkdir -R ~/.config/nvim
git clone https://github.com/Kriidrah/nvim-config.git ~/.config/nvim
```

# Desktop environment

## Cloning

```Zsh
sudo git clone https://github.com/Kriidrah/arch-install.git 
```

## Greeter

```Zsh
sudo cp /etc/greetd/config.toml /etc/greetd/config.toml.old
sudo cp arch-install/greetd/* /etc/greetd/
```
## Hyprland

```Zsh
mkdir -R ~/.config/hypr
cp -r arch-install/hypr/* ~/.config/hypr/
```

## Hyprpaper

### Move your wallpaper to /usr/share/backgrounds/greeter.jpg

```Zsh
mv wallpaper.jpg /usr/share/backgrounds/greeter.jpg
```

## Hypridle

## Hyprcursor

```Zsh
wget https://github.com/ful1e5/Bibata_Cursor/releases/download/v2.0.7/Bibata-Original-Classic.tar.xz
mkdir -p ~/.local/share/icons
tar -xJf Bibata-Original-Classic.tar.xz -C ~/.local/share/icons
```

## waybar
