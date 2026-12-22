# extra partitions that only exist on Axiom's drive. nofail so a missing one doesn't fuck up the boot.
{ ... }:
{
  #Enable filesystem compression on my main partition
  fileSystems."/".options = [ "compress=zstd" "noatime" ];   

  # data partitions and mounts
  fileSystems."/mnt/nvme0n1p7" = {
    device = "/dev/disk/by-uuid/EBBE-BBC8";
    fsType = "exfat";
    options = [
      "nofail" # dont block boot if it fails to mount
      "x-systemd.device-timeout=5" # dont hang, give up after 5s
      "uid=1000" # owned by me not root
      "gid=100"
      "umask=0022"
    ];
  };

  fileSystems."/mnt/nvme0n1p3" = {
    device = "/dev/disk/by-uuid/E234F38734F35CCB";
    fsType = "ntfs";
    # no fsck for ntfs, linux doesnt have a real fsck.ntfs so the check unit just
    # fails every boot anyway
    options = [
      "nofail" # dont block boot if it fails to mount
      "x-systemd.device-timeout=5" # dont hang, give up after 5s
      "uid=1000" # owned by me not root
      "gid=100"
      "umask=0022"
    ];
  };
}
