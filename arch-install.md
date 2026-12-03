# Update the system clock

## List available timezones

```Zsh
timedatectl list-timezones
```

## Set the timezone

```Zsh
timedatectl set-timezone <Area/Location>
```

# Prepare the EFI system partition

> [!NOTE]
> If the disk from which you want to boot already has an EFI system partition, do not create another one, but use the existing partition instead.

> [!WARNING]
> When dual booting, make sure that your EFI system partition isn't too small (4 GiB or more).

## Create an EFI system partition

```Zsh
parted /dev/nvme0n1 mklabel gpt
parted /dev/nvme0n1 mkpart '"EFI system partition"' fat32 0% 4GiB
parted /dev/nvme0n1 set 1 esp on
```

## Format the EFI system partition

```Zsh
mkfs.fat -F 32 /dev/nvme0n1p1
```

# Prepare the rest of the partitions

> [!NOTE]
> If you're dual booting and want to create a shared partition.
> Follow these instructions.

## Load dm-crypt and TrueCrypt kernel modules

```Zsh
modprobe -a dm_crypt algif_skcipher
```

## Create the underlying partition

```Zsh
parted /dev/nvme0n1 -s mkpart "LUKS on LVM partition" 0% "100%-40GiB"
```

## Create a shared partition

```Zsh
parted /dev/nvme0n1 mkpart '"Shared partition"' exfat 0% 100%
pacman -S veracrypt exfatprogs
veracrypt -t --create-keyfile /mnt/etc/cryptsetup-keys.d/shared.key
chmod 600 /mnt/etc/cryptsetup-keys.d/shared.key
veracrypt -t --non-interactive --encryption=AES --filesystem=none --hash=BLAKE2b-512 --keyfile="/mnt/etc/cryptsetup-keys.d/shared.key" --password="" --size=max --volume-type=normal -c /dev/nvme0n1p6
cryptsetup open --type tcrypt --key-file /dev/null --key-file /mnt/etc/cryptsetup-keys.d/shared.key /dev/nvme0n1p6 shared
mkfs.exfat /dev/mapper/shared
parted -s set 5 lvm on
```

> [!NOTE]
> If you're not dual booting or don't want a shared partition
> Follow these instructions instead.

## Load dm-crypt module

```Zsh
modprobe -a dm_crypt
```

## Create the underlying partition

```Zsh
parted /dev/nvme0n1 mkpart '"LUKS on LVM partition"' 0% 100%
parted /dev/nvme0n1 set 5 lvm on
```

# Prepare the logical volumes

## Create a physical volume

```Zsh
pvcreate /dev/nvme0n1p5
```

## Create a volume group

```Zsh
vgcreate vg0 /dev/nvme0n1p5
```

## Create the logical volumes

```Zsh
lvcreate -L 4GiB -n cryptswap vg0
lvcreate -L 60GiB -n cryptroot vg0
lvcreate -l 100%FREE -n crypthome vg0
```

# Prepare the LUKS containers

## Create the root LUKS container

```Zsh
cryptsetup luksFormat --pbkdf pbkdf2 /dev/vg0/cryptroot
```

## Open the root LUKS container

```Zsh
cryptsetup open /dev/vg0/cryptroot root
```

## Create a keyfile

```Zsh
dd bs=512 count=4 if=/dev/random iflag=fullblock | install -m 600 /dev/stdin /mnt/etc/cryptsetup-keys.d/home.key
```

## Create the home LUKS container

```Zsh
cryptsetup luksFormat /dev/vg0/crypthome /mnt/etc/cryptsetup-keys.d/home.key
```

## Open the home LUKS container

```Zsh
cryptsetup -d /etc/cryptsetup-keys.d/home.key open /dev/vg0/crypthome home
```

# Format the partitions

```Zsh
mkfs.btrfs /dev/mapper/root
mkfs.btrfs /dev/mapper/home
```

> [!NOTE]
> Mount /mnt/shared only if you created a shared partition

# Mount the file systems

```Zsh
mount /dev/mapper/root /mnt
mount --mkdir /dev/mapper/home /mnt/home
mount --mkdir /dev/nvme0n1p1 /mnt/efi
mount --mkdir /dev/mapper/shared /mnt/shared
```

# Install essential packages

## Create a new system installation. Review the following software and install everything that you need especially CPU microcode updates, video drivers

```Zsh
pacstrap -K /mnt base linux linux-firmware intel-ucode NetworkManager wpa_supplicant man-db man-pages texinfo grub os-prober efibootmgr sudo reflector cryptsetup lvm2 veracrypt btrfs-progs exfatprogs git libpwquality dnscrypt-proxy mesa vulkan-intel intel-media-driver zsh zsh-completions zsh-autosuggestions neovim
```

# Crypttab

> [!NOTE]
> Omit the shared line if you didn't create a shared partition

## Create a crypttab file

```Zsh
cat << EOF >> /mnt/etc/crypttab
root    /dev/vg0/cryptroot                                      none            x-initrd.attach
swap    /dev/vg0/cryptswap                                      /dev/urandom    swap,cipher=aes-xts-plain64,size=512,sector-size=512
home    /dev/vg0/crypthome                                      none
shared  PARTUUID=$(blkid -s PARTUUID -o value /dev/nvme0n1p6)   /dev/null       noauto,tcrypt-veracrypt,tcrypt-keyfile=/etc/cryptsetup-keys.d/shared.key
EOF
```

# Fstab

> [!NOTE]
> Omit the shared line if you didn't create a shared partition

## Create an fstab file

```Zsh
cat << EOF > /mnt/etc/fstab
/dev/mapper/root                                        /                           btrfs       defaults                                                                                                                            0   0
PARTUUID=$(blkid -s PARTUUID -o value /dev/nvme0n1p1)   /efi                        vfat        defaults,nodev,nosuid,noexec,umask=0077                                                                                             0   2
/dev/mapper/swap                                        none                        swap        defaults                                                                                                                            0   0
/dev/mapper/home                                        /home                       btrfs       defaults,nofail,nodev,nosuid,x-systemd.device-timeout=0                                                                             0   2
/dev/mapper/shared                                      /mnt/shared                 exfat       defaults,nofail,noauto,x-systemd.automount,x-systemd.device-timeout=0,nodev,nosuid,noexec,uid=1000,gid=1000,umask=0077              0   2
EOF
```

# Chroot

## Change root into the new system

```Zsh
arch-chroot -S /mnt
```

# Reflector

## Edit configuration file

```Zsh
nvim /etc/xdg/reflector/reflector.conf

# To limit the amount of mirrors
--latest 20

# To setup a country's whitelist
--country <COUNTRY_LIST>
```

## Start the reflector service

```Zsh
systemctl start reflector.service
```

# Time

## Set the time zone

```Zsh
ln -sf /usr/share/zoneinfo/<Area/Location> /etc/localtime
```

## Generate /etc/adjtime

```Zsh
hwclock --systohc
```

## Set up ntp

```Zsh
timedatectl set-ntp true
```

# Localization

## Edit /etc/locale.gen and uncomment the UTF-8 locales you will be using

```Zsh
nvim /etc/locale.gen
```

## Generate the locales

```Zsh
locale-gen
```

## Create the locale.conf file, and set the LANG variable

```Zsh
cat << EOF > /etc/locale.conf
LANG=en_US.UTF-8
LANGUAGE=en_US.UTF-8:de_DE.UTF-8
LC_TIME=de_DE.UTF-8
LC_COLLATE=C.UTF-8
LC_MEASUREMENT=de_DE.UTF-8
EOF
```

## Set the console keyboard layout 

```Zsh
cat << EOF > /etc/vconsole.conf
KEYMAP=de-latin1
FONT=ter-v24b
EOF
```

# Network configuration

## Create the hostname file, and assign an identifiable name to your system

```Zsh
echo arch > /etc/hostname
```

## Associate your hostname with its local IP address.

```Zsh
echo "127.0.1.1   arch.localdomain arch" >> /etc/hosts
```

## Enable NetworkManager service

```Zsh
systemctl enable NetworkManager
```

# Initramfs

## Edit configuration file and add algif_skcipher to MODULES

```Zsh
nvim /etc/mkinitcpio.conf

algif_skcipher
```

## Comment the HOOKS line

## Change build hooks 

```Zsh
cat << EOF >> /etc/mkinitcpio.conf
HOOKS=(base systemd keyboard autodetect microcode modconf kms sd-vconsole block sd-encrypt lvm2 filesystems fsck)
EOF
```

## Recreate the initramfs

```Zsh
mkinitcpio -P
```

# Enforcing strong passwords with pam_pwquality

```Zsh
cat << EOF >> /etc/pam.d/passwd
password required pam_pwquality.so retry=2 minlen=10 difok=6 dcredit=-1 ucredit=-1 ocredit=-1 lcredit=-1 [badwords=myservice mydomain] enforce_for_root
password required pam_unix.so use_authtok yescrypt shadow
EOF
```

# Restricting root login

```Zsh
passwd --lock root
```

# Specify acceptable login combinations

```Zsh
# Only allows members of the wheel group to log in
cat << EOF >> /etc/security/access.conf
+:(wheel):ALL
-:ALL:ALL
EOF
```

# Limit amount of processes

```Zsh
# Set resource limits for users logged in via PAM
mkdir -p /etc/security/limits.d
cat << EOF > /etc/security/limits.d/99-custom-limits.conf
# Corefiles
*           soft    core       0           # Prevent corefiles from being generated by default.
*           hard    core       unlimited   # Allow corefiles to be temporarily enabled.

# Process niceness
*           hard    nice       -19         # Prevent non-root users from running a process at minimal niceness.
root        hard    nice       -20         # Allows root to run a process at minimal niceness to fix the system when unresponsive.

# Open file descriptors
*           soft    nofile     65536
*           hard    nofile     131072      # Required for certain games to run.

# Maximum number of processes
*           soft    nproc      65536
root        soft    nproc      unlimited
*           hard    nproc      65536       # Prevent fork-bombs from taking out the system.
root        hard    nproc      unlimited   # Prevent root from not being able to launch enough processes

# Default process priority
*           soft    priority   0           # Set the default priority to neutral niceness.
EOF
```

# Allow only members of the wheel group to log in using su

## Uncomment the appropriate line in /etc/pam.d/su and /etc/pam.d/su-l

```Zsh
auth required pam_wheel.so use_uid
```

# DNS over HTTPS

## Edit server sources

```Zsh
nvim /etc/dnscrypt-proxy/dnscrypt-proxy.toml

server_names = ['cloudflare']
```

## Enable HTTP3

```Zsh
echo "http3 = true" >> /etc/dnscrypt-proxy/dnscrypt-proxy.toml
```

## Unmanaged /etc/resolv.conf

```Zsh
cat << EOF > /etc/NetworkManager/conf.d/dns.conf
[main]
dns=none
EOF
```

## Modify resolv.conf and coordinate with other local domain name resolvers

```Zsh
#
cat << EOF > /etc/resolv.conf
nameserver ::1
nameserver 127.0.0.1
options edns0
EOF
```

## Making Neovim your default editor

```Zsh
cat << EOF >> /etc/environment
EDITOR=nvim
VISUAL=nvim
EOF
```

# User creation

## Create a new user

```Zsh
useradd -mG wheel <USERNAME>
```

## Set a password for the new user

```Zsh
passwd <USERNAME>
```

# Wheel group

## Edit /etc/sudoers, uncomment # %wheel ALL=(ALL:ALL) ALL to allow members of group wheel to execute any command

```Zsh
visudo
```

# GRUB

## Create drop in configuration directory

```Zsh
mkdir -p /etc/default/grub.d
```

## Create a drop in configuration file, edit it to your needs

```Zsh
cat << EOF >> /etc/default/grub.d/grub.cfg
GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"
GRUB_PRELOAD_MODULES="part_gpt cryptodisk luks2 lvm btrfs exfat"
GRUB_ENABLE_CRYPTODISK=y
GRUB_TIMEOUT_STYLE=hidden
GRUB_DISABLE_OS_PROBER=false
EOF
```

## Add a theme to GRUB

```Zsh
git clone https://github.com/vinceliuice/grub2-themes.git
chmod +x grub2-themes/install.sh && ./grub2-themes/install.sh -b -t stylish
rm -rf grub2-themes
```

## Install the GRUB bootloader

```Zsh
grub-install --target=x86_64-efi --efi-directory=/efi --bootloader-id=GRUB
```

## Generated GRUB configuration file

```Zsh
grub-mkconfig -o /boot/grub/grub.cfg
```

# Final steps

## Exit the chroot

```Zsh
exit
```

## Unmount all partitions

```Zsh
umount -R /mnt
```

## Close LUKS containers

```Zsh
cryptsetup close root
cryptsetup close swap
cryptsetup close home
cryptsetup close shared     # Only if created and opened
```

## Deactivate the volume group

```Zsh
vgchange -an vg0
```

## Reboot

```Zsh
reboot
```
