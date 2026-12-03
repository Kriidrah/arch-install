## Mount a removable drive

```Zsh
lsblk -f
mount --mkdir <USB_DEVICE> /mnt/usb
```

## Create a backup directory

```Zsh
mkdir /mnt/usb/backup
chmod 700 /mnt/usb/backup
```

## Backup root LUKS header

```Zsh
cryptsetup luksHeaderBackup /dev/vg0/cryptroot --header-backup-file /mnt/usb/backup/root.header
```

## Backup home LUKS keyfile

```Zsh
install -m 600 /etc/cryptsetup-keys.d/home.key /mnt/usb/backup/home.key
```

## Backup home LUKS header

```Zsh
cryptsetup luksHeaderBackup /dev/vg0/crypthome --header-backup-file /mnt/usb/backup/home.header
```

> [!NOTE]
> Only if you created a shared volume

## Backup shared volume keyfile

```Zsh
install -m 600 /etc/cryptsetup-keys.d/shared.key /mnt/usb/backup/shared.key
```

## Backup shared volume header

```Zsh
veracrypt --backup-headers /dev/nvme0n1p6
```

## Final steps

```Zsh
sync
umount /mnt/usb
```