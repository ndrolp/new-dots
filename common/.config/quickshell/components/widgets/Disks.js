.pragma library

// The Disks desktop widget's disks, pure logic, no Quickshell.

// The command whose output disksFrom reads: every mount's device, filesystem
// type, size and used bytes, and where it's mounted (last, so a mount point
// may have spaces).
const command = ["df", "-B1", "--output=source,fstype,size,used,target"];

// The mounts in df's output, as { device, type, total, used, mount }.
function mountsFrom(output) {
    return String(output || "").split("\n").slice(1)
        .map(line => line.trim().match(/^(\S+)\s+(\S+)\s+(\d+)\s+(\d+)\s+(.+)$/))
        .filter(match => match !== null)
        .map(match => ({
            device: match[1], type: match[2],
            total: Number(match[3]), used: Number(match[4]), mount: match[5]
        }));
}

// Whether a mount is of a real block device: tmpfs, overlay, fuse and the
// kernel's filesystems have no /dev device, and loop devices are images
// (snaps, squashfs), not disks.
function onRealDevice(mount) {
    return mount.device.indexOf("/dev/") === 0 && mount.device.indexOf("/dev/loop") !== 0
        && mount.type !== "squashfs";
}

// Whether a mount is a boot or EFI partition: what the firmware and the boot
// loader read, not where anything is kept.
function isBootPartition(mount) {
    return /^\/(boot|efi)(\/|$)/.test(mount.mount);
}

const units = ["B", "kB", "MB", "GB", "TB", "PB"];

// A size in bytes in its decimal unit, as drives are sold: one decimal below
// 10, whole above.
function sizeText(bytes) {
    let size = bytes;
    let unit = 0;

    while (size >= 1000 && unit < units.length - 1) {
        size /= 1000;
        unit++;
    }

    return (unit > 0 && size < 10 ? size.toFixed(1) : Math.round(size)) + " " + units[unit];
}

// What a disk shows of its usage: "247 GB / 1.0 TB".
function usageText(disk) {
    return sizeText(disk.used) + " / " + sizeText(disk.total);
}

// How much of its bar a disk fills.
function usedFraction(disk) {
    return disk.total > 0 ? Math.min(1, disk.used / disk.total) : 0;
}

// The disks in df's output, as { mount, used, total }, by mount point: one per
// real device, at its topmost mount (btrfs subvolumes mount one device at
// several places, all with its whole size and usage).
function disksFrom(output) {
    const byDevice = {};

    mountsFrom(output).filter(mount => onRealDevice(mount) && !isBootPartition(mount)).forEach(mount => {
        const known = byDevice[mount.device];
        if (!known || mount.mount.length < known.mount.length)
            byDevice[mount.device] = mount;
    });

    return Object.keys(byDevice).map(device => byDevice[device])
        .sort((first, second) => first.mount < second.mount ? -1 : first.mount > second.mount ? 1 : 0)
        .map(mount => ({ mount: mount.mount, used: mount.used, total: mount.total }));
}
