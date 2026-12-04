# Update the system clock

## List available timezones

```Zsh
timedatectl list-timezones
```

## Set the timezone

```Zsh
timedatectl set-timezone <Area/Location>
```

## Set up ntp

```Zsh
timedatectl set-ntp true
```

# Create and format the EFI system partition

> [!NOTE]
> If the disk from which you want to boot already has an EFI system partition, do not create another one, but use the existing partition instead.

> [!WARNING]
> When dual booting, make sure that your EFI system partition isn't too small (4 GiB or more).

```Zsh
sgdisk -Z /dev/nvme0n1
sgdisk -o /dev/nvme0n1
sgdisk --new=1:0:4G --typecode=1:EF00 --change-name=1:EFI /dev/nvme0n1
mkfs.fat -F 32 /dev/nvme0n1p1
```

## Load dm-crypt and TrueCrypt kernel modules

```Zsh
modprobe -a dm_crypt algif_skcipher
```

> [!NOTE]
> If you want to create a shared partition.
> Follow these instructions otherwise skip.

# Create the shared partition

```Zsh
sgdisk --new=3:0:40G --typecode=3:E900 --change-name=3:VERACRYPT /dev/nvme0n1
```

# Create the LUKS partition

```Zsh
sgdisk --new=2:0:0 --typecode=2:8E00 --change-name=2:LVM /dev/nvme0n1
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

# Create and format the root partition

```Zsh
cryptsetup luksFormat --pbkdf pbkdf2 /dev/vg0/cryptroot
cryptsetup open /dev/vg0/cryptroot root
mkfs.btrfs /dev/mapper/root
```

# Mount the file systems

```Zsh
mount /dev/mapper/root /mnt
mount --mkdir /dev/nvme0n1p1 /mnt/efi
```

# Install essential packages

## Create a new system installation. Review the following software and install everything that you need especially CPU microcode updates, video drivers

```Zsh
pacstrap -K /mnt base linux linux-firmware intel-ucode networkmanager wpa_supplicant man-db man-pages texinfo grub os-prober efibootmgr sudo reflector cryptsetup lvm2 veracrypt btrfs-progs exfatprogs git libpwquality dnscrypt-proxy mesa vulkan-intel intel-media-driver zsh zsh-completions zsh-autosuggestions neovim terminus-font
```

# Create, format, mount the home partition

```Zsh
dd bs=512 count=4 if=/dev/random iflag=fullblock | install -m 600 /dev/stdin /mnt/etc/cryptsetup-keys.d/home.key
cryptsetup luksFormat /dev/vg0/crypthome /mnt/etc/cryptsetup-keys.d/home.key
cryptsetup -d /mnt/etc/cryptsetup-keys.d/home.key open /dev/vg0/crypthome home
mkfs.btrfs /dev/mapper/home
mount --mkdir /dev/mapper/home /mnt/home
```

> [!NOTE]
> If you want to create a shared partition.
> Follow these instructions otherwise skip.

# Create, format, mount the shared partition

```Zsh
pacman -S veracrypt
veracrypt -t --create-keyfile /mnt/etc/cryptsetup-keys.d/shared.key
chmod 600 /mnt/etc/cryptsetup-keys.d/shared.key
veracrypt -t --non-interactive --encryption=AES --filesystem=none --hash=BLAKE2b-512 --keyfile="/mnt/etc/cryptsetup-keys.d/shared.key" --password="" --size=max --volume-type=normal -c /dev/nvme0n1p6
cryptsetup open --type tcrypt --key-file /dev/null --key-file /mnt/etc/cryptsetup-keys.d/shared.key /dev/nvme0n1p6 shared
mkfs.exfat /dev/mapper/shared
mount --mkdir /dev/mapper/shared /mnt/shared
```

# Crypttab

> [!NOTE]
> Omit the shared line if you didn't create a shared partition

## Create a crypttab file

```Zsh
nvim /mnt/etc/crypttab

root    /dev/vg0/cryptroot                                      none            x-initrd.attach
swap    /dev/vg0/cryptswap                                      /dev/urandom    swap,cipher=aes-xts-plain64,size=512,sector-size=512
home    /dev/vg0/crypthome                                      none
shared  PARTUUID=$(blkid -s PARTUUID -o value /dev/nvme0n1p6)   /dev/null       noauto,tcrypt-veracrypt,tcrypt-keyfile=/etc/cryptsetup-keys.d/shared.key
```

# Fstab

> [!NOTE]
> Omit the shared line if you didn't create a shared partition

## Create an fstab file

```Zsh
nvim /mnt/etc/fstab

/dev/mapper/root                                        /                           btrfs       defaults                                                                                                                            0   0
PARTUUID=$(blkid -s PARTUUID -o value /dev/nvme0n1p1)   /efi                        vfat        defaults,nodev,nosuid,noexec,umask=0077                                                                                             0   2
/dev/mapper/swap                                        none                        swap        defaults                                                                                                                            0   0
/dev/mapper/home                                        /home                       btrfs       defaults,nofail,nodev,nosuid,x-systemd.device-timeout=0                                                                             0   2
/dev/mapper/shared                                      /mnt/shared                 exfat       defaults,nofail,noauto,x-systemd.automount,x-systemd.device-timeout=0,nodev,nosuid,noexec,uid=1000,gid=1000,umask=0077              0   2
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
nvim /etc/locale.conf

LANG=en_US.UTF-8
LANGUAGE=en_US.UTF-8:de_DE.UTF-8
LC_TIME=de_DE.UTF-8
LC_COLLATE=C.UTF-8
LC_MEASUREMENT=de_DE.UTF-8
```

## Set the console keyboard layout 

```Zsh
nvim /etc/vconsole.conf

KEYMAP=de-latin1
FONT=ter-v24b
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
nvim /etc/mkinitcpio.conf

HOOKS=(base systemd keyboard autodetect microcode modconf kms sd-vconsole block lvm2 sd-encrypt filesystems fsck)
```

## Recreate the initramfs

```Zsh
mkinitcpio -P
```

# Enforcing strong passwords with pam_pwquality

```Zsh
nvim /etc/pam.d/passwd

password required pam_pwquality.so retry=2 minlen=10 difok=6 dcredit=-1 ucredit=-1 ocredit=-1 lcredit=-1 [badwords=myservice mydomain] enforce_for_root
password required pam_unix.so use_authtok yescrypt shadow
```

# Restricting root login

```Zsh
passwd --lock root
```

# Specify acceptable login combinations

```Zsh
# Only allows members of the wheel group to log in
nvim /etc/security/access.conf

+:(wheel):ALL
-:ALL:ALL
```

# Limit amount of processes

```Zsh
# Set resource limits for users logged in via PAM
mkdir -p /etc/security/limits.d
nvim /etc/security/limits.d/99-custom-limits.conf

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
```

# Allow only members of the wheel group to log in using su

## Uncomment the appropriate line in /etc/pam.d/su and /etc/pam.d/su-l

```Zsh
auth required pam_wheel.so use_uid
```

## Making Neovim your default editor

```Zsh
nvim /etc/environment

EDITOR=nvim
VISUAL=nvim
```

# Wheel group

## Edit /etc/sudoers, uncomment # %wheel ALL=(ALL:ALL) ALL to allow members of group wheel to execute any command

```Zsh
EDITOR=nvim visudo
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

# GRUB

## Create drop in configuration directory

```Zsh
mkdir -p /etc/default/grub.d
```

## Create a drop in configuration file, edit it to your needs

```Zsh
nvim /etc/default/grub.d/grub.cfg

GRUB_CMDLINE_LINUX_DEFAULT="rw quiet splash"
GRUB_PRELOAD_MODULES="part_gpt cryptodisk luks lvm btrfs"
GRUB_ENABLE_CRYPTODISK=y
GRUB_TIMEOUT_STYLE=hidden
GRUB_DISABLE_OS_PROBER=false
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
# Update the system clock

## List available timezones

```Zsh
timedatectl list-timezones
```

## Set the timezone

```Zsh
timedatectl set-timezone <Area/Location>
```

# Create and format the EFI system partition

> [!NOTE]
> If the disk from which you want to boot already has an EFI system partition, do not create another one, but use the existing partition instead.

> [!WARNING]
> When dual booting, make sure that your EFI system partition isn't too small (4 GiB or more).

```Zsh
sgdisk -Z /dev/nvme0n1
sgdisk -o /dev/nvme0n1
sgdisk --new=1:0:4G --typecode=1:EF00 --change-name=1:EFI /dev/nvme0n1
mkfs.fat -F 32 /dev/nvme0n1p1
```

## Load dm-crypt and TrueCrypt kernel modules

```Zsh
modprobe -a dm_crypt algif_skcipher
```

> [!NOTE]
> If you want to create a shared partition.
> Follow these instructions otherwise skip.

# Create the shared partition

```Zsh
sgdisk --new=3:0:40G --typecode=3:E900 --change-name=3:VERACRYPT /dev/nvme0n1
```

# Create the LUKS partition

```Zsh
sgdisk --new=2:0:0 --typecode=2:8309 --change-name=2:LUKS /dev/nvme0n1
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

# Create and format the root partition

```Zsh
cryptsetup luksFormat --pbkdf pbkdf2 /dev/vg0/cryptroot
cryptsetup open /dev/vg0/cryptroot root
mkfs.btrfs /dev/mapper/root
```

# Mount the file systems

```Zsh
mount /dev/mapper/root /mnt
mount --mkdir /dev/nvme0n1p1 /mnt/efi
```

# Install essential packages

## Create a new system installation. Review the following software and install everything that you need especially CPU microcode updates, video drivers

```Zsh
pacstrap -K /mnt base linux linux-firmware intel-ucode networkmanager wpa_supplicant man-db man-pages texinfo grub os-prober efibootmgr sudo reflector cryptsetup lvm2 veracrypt btrfs-progs exfatprogs git libpwquality dnscrypt-proxy mesa vulkan-intel intel-media-driver zsh zsh-completions zsh-autosuggestions neovim terminus-font
```

# Create, format, mount the home partition

```Zsh
dd bs=512 count=4 if=/dev/random iflag=fullblock | install -m 600 /dev/stdin /mnt/etc/cryptsetup-keys.d/home.key
cryptsetup luksFormat /dev/vg0/crypthome /mnt/etc/cryptsetup-keys.d/home.key
cryptsetup -d /mnt/etc/cryptsetup-keys.d/home.key open /dev/vg0/crypthome home
mkfs.btrfs /dev/mapper/home
mount --mkdir /dev/mapper/home /mnt/home
```

> [!NOTE]
> If you want to create a shared partition.
> Follow these instructions otherwise skip.

# Create, format, mount the shared partition

```Zsh
pacman -S veracrypt
veracrypt -t --create-keyfile /mnt/etc/cryptsetup-keys.d/shared.key
chmod 600 /mnt/etc/cryptsetup-keys.d/shared.key
veracrypt -t --non-interactive --encryption=AES --filesystem=none --hash=BLAKE2b-512 --keyfile="/mnt/etc/cryptsetup-keys.d/shared.key" --password="" --size=max --volume-type=normal -c /dev/nvme0n1p6
cryptsetup open --type tcrypt --key-file /dev/null --key-file /mnt/etc/cryptsetup-keys.d/shared.key /dev/nvme0n1p6 shared
mkfs.exfat /dev/mapper/shared
mount --mkdir /dev/mapper/shared /mnt/shared
```

# Crypttab

> [!NOTE]
> Omit the shared line if you didn't create a shared partition

## Create a crypttab file

```Zsh
nvim /mnt/etc/crypttab

root    /dev/vg0/cryptroot                                      none            x-initrd.attach
swap    /dev/vg0/cryptswap                                      /dev/urandom    swap,cipher=aes-xts-plain64,size=512,sector-size=512
home    /dev/vg0/crypthome                                      none
shared  PARTUUID=$(blkid -s PARTUUID -o value /dev/nvme0n1p6)   /dev/null       noauto,tcrypt-veracrypt,tcrypt-keyfile=/etc/cryptsetup-keys.d/shared.key
```

# Fstab

> [!NOTE]
> Omit the shared line if you didn't create a shared partition

## Create an fstab file

```Zsh
nvim /mnt/etc/fstab

/dev/mapper/root                                        /                           btrfs       defaults                                                                                                                            0   0
PARTUUID=$(blkid -s PARTUUID -o value /dev/nvme0n1p1)   /efi                        vfat        defaults,nodev,nosuid,noexec,umask=0077                                                                                             0   2
/dev/mapper/swap                                        none                        swap        defaults                                                                                                                            0   0
/dev/mapper/home                                        /home                       btrfs       defaults,nofail,nodev,nosuid,x-systemd.device-timeout=0                                                                             0   2
/dev/mapper/shared                                      /mnt/shared                 exfat       defaults,nofail,noauto,x-systemd.automount,x-systemd.device-timeout=0,nodev,nosuid,noexec,uid=1000,gid=1000,umask=0077              0   2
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
nvim /etc/locale.conf

LANG=en_US.UTF-8
LANGUAGE=en_US.UTF-8:de_DE.UTF-8
LC_TIME=de_DE.UTF-8
LC_COLLATE=C.UTF-8
LC_MEASUREMENT=de_DE.UTF-8
```

## Set the console keyboard layout 

```Zsh
nvim /etc/vconsole.conf

KEYMAP=de-latin1
FONT=ter-v24b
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
nvim /etc/mkinitcpio.conf

HOOKS=(base systemd keyboard autodetect microcode modconf kms sd-vconsole block sd-encrypt lvm2 filesystems fsck)
```

## Recreate the initramfs

```Zsh
mkinitcpio -P
```

# Enforcing strong passwords with pam_pwquality

```Zsh
nvim /etc/pam.d/passwd

password required pam_pwquality.so retry=2 minlen=10 difok=6 dcredit=-1 ucredit=-1 ocredit=-1 lcredit=-1 [badwords=myservice mydomain] enforce_for_root
password required pam_unix.so use_authtok yescrypt shadow
```

# Restricting root login

```Zsh
passwd --lock root
```

# Specify acceptable login combinations

```Zsh
# Only allows members of the wheel group to log in
nvim /etc/security/access.conf

+:(wheel):ALL
-:ALL:ALL
```

# Limit amount of processes

```Zsh
# Set resource limits for users logged in via PAM
mkdir -p /etc/security/limits.d
nvim /etc/security/limits.d/99-custom-limits.conf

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
```

# Allow only members of the wheel group to log in using su

## Uncomment the appropriate line in /etc/pam.d/su and /etc/pam.d/su-l

```Zsh
auth required pam_wheel.so use_uid
```

## Making Neovim your default editor

```Zsh
nvim /etc/environment

EDITOR=nvim
VISUAL=nvim
```

# Wheel group

## Edit /etc/sudoers, uncomment # %wheel ALL=(ALL:ALL) ALL to allow members of group wheel to execute any command

```Zsh
EDITOR=nvim visudo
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

# GRUB

## Create drop in configuration directory

```Zsh
mkdir -p /etc/default/grub.d
```

## Create a drop in configuration file, edit it to your needs

```Zsh
nvim /etc/default/grub.d/grub.cfg

GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"
GRUB_PRELOAD_MODULES="part_gpt cryptodisk luks2 lvm btrfs exfat"
GRUB_ENABLE_CRYPTODISK=y
GRUB_TIMEOUT_STYLE=hidden
GRUB_DISABLE_OS_PROBER=false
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
