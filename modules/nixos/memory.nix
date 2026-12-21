# RAM pressure stuff (zram/swap/earlyoom) so the desktop doesn't completely eat shit
{ ... }:

{
  # zram: compressed swap in RAM. zstd is smaller than lz4 and this CPU can handle it.
  # memoryPercent=100 sounds scary but it's "up to" that much uncompressed; actual RAM use is way lower.
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 100;
    priority = 100; # always used before the disk swapfile
  };

  # swapping to zram is cheaper than dropping page cache, so be aggressive about it
  boot.kernel.sysctl = {
    "vm.swappiness" = 180; # prefer zram over dropping page cache
    "vm.page-cluster" = 0; # no readahead, zram has no seek penalty
    "vm.watermark_boost_factor" = 0; # stop the kernel over-reclaiming
    "vm.watermark_scale_factor" = 125; # wake kswapd earlier, less stalls
  };

  # disk swap as last-resort backup behind zram
  swapDevices = [
    {
      device = "/swapfile";
      size = 8192; # 8 GB
    }
  ];

  # earlyoom: kill hogs before the whole desktop turns into a frozen slideshow
  services.earlyoom.enable = true;
}
