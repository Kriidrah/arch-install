# An overly complicated tutorial on how to install arch linux

# Features

- Advanced installation to desktops, laptops and Virtualbox guests
- Supports UEFI
- Single and dual boot
- LUKS on LVM encrypted system
- Hyprland Installation
- Installation of additional software

# Additional Software

- cf. [pkglist.txt](pkglist.txt)

> [!NOTE]
> Disable fast startup and hibernation on Windows if you're creating a shared partition.

> [!NOTE]
> Consider setting a UEFI password.

> [!NOTE]
> Search the wiki if you don't understand specific actions.

# Pre-installation

## Delete unwanted partitions

```Zsh
parted
```
> [!NOTE]
> Wiping takes a couple hours.

> [!WARNING]
> You will lose all data on the drive.

## Securely wipes the specified NVMe drive

```Zsh
nvme format /dev/nvme0n1 -s 2
```

## Boot the live environment

## List available layouts

```Zsh
localectl list-keymaps
```

## Set the keyboard layout

```Zsh
loadkeys de-latin1
```

## Set the console font

```Zsh
setfont ter-v24b
```

## Verify the boot mode

### If the command returns 64, the system is booted in UEFI mode and has a 64-bit x64 UEFI.

```Zsh
cat /sys/firmware/efi/fw_platform_size
```

## Connect to the internet

- Ethernet—plug in the cable
- Wi-Fi—authenticate to the wireless network using `iwctl`

### Verify the internet connection

```Zsh
ping -c 5 ping.archlinux.org
```

# Installation

## [Follow the installation steps](arch-install.md)

## Reboot your machine

# Post-installation

## Log in as your main user

## [Follow the post-installation steps](post-install.md)

# Backup

## [Follow the backup steps](backup.md)

> [!NOTE] 
> Don't forget to back up your root LUKS passphrase securely.
