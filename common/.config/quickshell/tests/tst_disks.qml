import QtQuick
import QtTest
import "../components/widgets/Disks.js" as Disks

// The Disks desktop widget's disks, from the output of
// `df -B1 --output=source,fstype,size,used,target`: one per real device, with
// where it's mounted and how much of it is used.
TestCase {
    name: "Disks"

    readonly property string header: "Filesystem     Type                1B-blocks         Used Mounted on\n"

    function test_aRealDeviceIsADiskWithItsMountAndUsage() {
        const disks = Disks.disksFrom(header
            + "/dev/nvme0n1p2 btrfs           1023133351936 246860111872 /\n");

        compare(disks.length, 1);
        compare(disks[0].mount, "/");
        compare(disks[0].used, 246860111872);
        compare(disks[0].total, 1023133351936);
    }

    function test_pseudoFilesystemsAreNoDisks() {
        const disks = Disks.disksFrom(header
            + "dev            devtmpfs          16501706752            0 /dev\n"
            + "run            tmpfs             16581464064      2445312 /run\n"
            + "efivarfs       efivarfs               274332       182155 /sys/firmware/efi/efivars\n"
            + "overlay        overlay            1023133351936 246860111872 /var/lib/docker/overlay2/x/merged\n"
            + "/dev/nvme0n1p2 btrfs           1023133351936 246860111872 /\n"
            + "tmpfs          tmpfs             16581468160    378630144 /tmp\n"
            + "gvfsd-fuse     fuse.gvfsd-fuse             0            0 /run/user/1000/gvfs\n"
            + "/dev/loop0     squashfs             58195968     58195968 /var/lib/snapd/snap/core/1\n");

        compare(disks.map(disk => disk.mount), ["/"]);
    }

    function test_bootAndEfiPartitionsAreNoDisks() {
        const disks = Disks.disksFrom(header
            + "/dev/nvme0n1p2 btrfs           1023133351936 246860111872 /\n"
            + "/dev/nvme0n1p1 vfat               1071628288    101613568 /boot\n"
            + "/dev/sda1      vfat                536870912     10000000 /boot/efi\n"
            + "/dev/sda2      vfat                536870912     10000000 /efi\n"
            + "/dev/sdb1      ext4              2000000000000 1000000000000 /mnt/backup\n");

        compare(disks.map(disk => disk.mount), ["/", "/mnt/backup"]);
    }

    function test_severalMountsOfOneDeviceAreOneDiskAtItsTopmostMount() {
        const disks = Disks.disksFrom(header
            + "/dev/nvme0n1p2 btrfs           1023133351936 246860111872 /var/cache/pacman/pkg\n"
            + "/dev/nvme0n1p2 btrfs           1023133351936 246860111872 /home\n"
            + "/dev/sdb1      ext4              2000000000000 1000000000000 /mnt/backup\n"
            + "/dev/nvme0n1p2 btrfs           1023133351936 246860111872 /\n"
            + "/dev/nvme0n1p2 btrfs           1023133351936 246860111872 /var/log\n");

        compare(disks.map(disk => disk.mount), ["/", "/mnt/backup"]);
    }

    function test_aMountPointMayHaveSpaces() {
        const disks = Disks.disksFrom(header
            + "/dev/sdb1      ext4              2000000000000 1000000000000 /run/media/me/My Disk\n");

        compare(disks.map(disk => disk.mount), ["/run/media/me/My Disk"]);
    }

    function test_theUsageReadsUsedOverTotalInTheirUnits() {
        compare(Disks.usageText({ used: 246860111872, total: 1023133351936 }), "247 GB / 1.0 TB");
        compare(Disks.usageText({ used: 101613568, total: 1071628288 }), "102 MB / 1.1 GB");
        compare(Disks.usageText({ used: 0, total: 2000000000000 }), "0 B / 2.0 TB");
        compare(Disks.usageText({ used: 5500000000, total: 64000000000 }), "5.5 GB / 64 GB");
    }

    function test_theBarFillsTheUsedFraction() {
        compare(Disks.usedFraction({ used: 250, total: 1000 }), 0.25);
        compare(Disks.usedFraction({ used: 0, total: 0 }), 0);
    }
}
